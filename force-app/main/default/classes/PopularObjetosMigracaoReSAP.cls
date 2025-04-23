public class PopularObjetosMigracaoReSAP {
    
    SBQQ__Subscription__c assinatura;
    List<String> productItemIds;
    List<String> discountIds;
    Map<String, Object> mapIdVindiBO; // Product Id | BigObj
    String assinaturaVindiId;
    Id contaId;

    Log log;
    ProdutoAssinaturaVindiCallout produtoAssinaturaVindiCallout;
    FaturaVindiCallout faturaVindiCallout;

    public PopularObjetosMigracaoReSAP(Account conta) {
        this.mapIdVindiBO = new Map<String, Object>();
        this.productItemIds = new List<String>();
        this.discountIds = new List<String>();
        this.log = new Log();
        this.produtoAssinaturaVindiCallout = new ProdutoAssinaturaVindiCallout(this.log);
        this.faturaVindiCallout = new FaturaVindiCallout(this.log);
        this.assinaturaVindiId = conta.Id_Assinatura_Vindi__c;
        this.contaId = conta.Id;
    }

    public void executar() {
        try {
            if (String.isNotEmpty(this.assinaturaVindiId)) {
                consultarProductItensNaVindi();
                consultarFaturasPorProductItem();
                vincularAssinaturasAosBOs();
                inserirRegistrosBO();
            }
        } catch (Exception ex) {
            this.log.excecaoSemSalvar(ex);
        } finally {
            this.log.salvar();
        }
    }

    private void consultarProductItensNaVindi() {

        ProdutoAssinaturaVindiCallout.ProductItemsResponse itemResp = this.produtoAssinaturaVindiCallout.obterPorAssinatura(this.assinaturaVindiId);

        List<ProdutoAssinaturaVindiCallout.ProductItem> itens = itemResp.obterItensDeProduto();

        if(itens != null && itens.size() > 0){

            for (ProdutoAssinaturaVindiCallout.ProductItem item : itens) {

                this.productItemIds.add(item.Id);

                ProdutoAssinaturaVindiBO__b produtoBO = new ProdutoAssinaturaVindiBO__b();
                produtoBO.DataCriacao__c = Datetime.valueOf(item.created_at?.replace('T',' '));
                produtoBO.ProcessadoNoSAP__c = 'FALSE';
                produtoBO.ProcessadoNoSF__c = 'FALSE';
                produtoBO.ProductItemId__c = item.Id;
                produtoBO.Quantidade__c = item.quantity;
                produtoBO.ValorUnitario__c = item.pricing_schema.price;
                produtoBO.ClienteId__c = this.contaId;
                produtoBO.ValorEmAberto__c = 0;
                produtoBO.ValorPago__c = 0;
                produtoBO.CiclosTotais__c = item.cycles;
                produtoBO.CiclosPagos__c = 0;
                produtoBO.CiclosUtilizados__c = item.uses;

                if(item.product?.name?.contains('taxa')){
                    produtoBO.ItemDeManutencao__c = 'TAXA';
                }
                if(item.product?.name?.contains('multa')){
                    produtoBO.ItemDeManutencao__c = 'MULTA';
                }

                this.mapIdVindiBO.put(item.id, produtoBO);

                if(!item.discounts.isEmpty()){
                    for (ProdutoAssinaturaVindiCallout.Discount desconto : item.discounts) {

                        this.discountIds.add(desconto.id);

                        DescontoProdutoAssinaturaVindiBO__b descontoBO = new DescontoProdutoAssinaturaVindiBO__b();
                        descontoBO.DiscountId__c = desconto.id;
                        descontoBO.ProductItemId__c = item.id;
                        descontoBO.DataCriacao__c = Datetime.valueOf(item.created_at?.replace('T',' ')); // Na documentacao da Vindi nao aparece data de criacao no payload de discount
                        descontoBO.ValorMonetario__c = desconto.amount;
                        descontoBO.ValorPercentual__c = desconto.percentage;
                        descontoBO.CiclosTotais__c = desconto.cycles;
                        descontoBO.ProcessadoNoSF__c = 'FALSE';
                        descontoBO.ClienteId__c = this.contaId;
                        descontoBO.CiclosUtilizados__c = 0;

                        this.mapIdVindiBO.put(desconto.id, desconto);
                    }
                }
            }
        }
    }

    private void consultarFaturasPorProductItem() {

        FaturaVindiCallout.BillResponse billResponse = this.faturaVindiCallout.consultarPor(this.assinaturaVindiId);
        
        for (FaturaVindiCallout.BillExtension bill : billResponse.bills) {

            String status = bill.status;

            for (FaturaVindiCallout.BillItem billItem : bill.bill_items) {

                if (this.mapIdVindiBO.containsKey(billItem.product_item.id)) {

                    ProdutoAssinaturaVindiBO__b produtoBO = (ProdutoAssinaturaVindiBO__b) this.mapIdVindiBO.get(billItem.product_item.id);

                    if (produtoBO != null) {

                        if (billItem.discount != null) {

                            if (this.mapIdVindiBO.containsKey(billItem.discount.id)) {

                                DescontoProdutoAssinaturaVindiBO__b descontoBO = (DescontoProdutoAssinaturaVindiBO__b) this.mapIdVindiBO.get(billItem.discount.id);
                                                                    descontoBO.CiclosUtilizados__c = descontoBO.CiclosUtilizados__c + 1;
    
                                this.mapIdVindiBO.put(billItem.discount.id, descontoBO);
                            }

                        } else {
                            produtoBO.CiclosPagos__c = status == 'paid' ? produtoBO.CiclosPagos__c + 1 : produtoBO.CiclosPagos__c;
                            produtoBO.ValorPago__c = status == 'paid' ? produtoBO.ValorPago__c + Decimal.valueOf(billItem.amount) : produtoBO.ValorPago__c;
                            produtoBO.ValorEmAberto__c = status == 'open' ? produtoBO.ValorEmAberto__c + Decimal.valueOf(billItem.amount) : produtoBO.ValorEmAberto__c;

                            this.mapIdVindiBO.put(billItem.product_item.id, produtoBO);
                        }
                    }
                }
            }
        }
    }

    private void inserirRegistrosBO() {

        if (!this.mapIdVindiBO.isEmpty()){
            List<ProdutoAssinaturaVindiBO__b> produtoBOList = new List<ProdutoAssinaturaVindiBO__b>();
            List<DescontoProdutoAssinaturaVindiBO__b> descontoBOList = new List<DescontoProdutoAssinaturaVindiBO__b>();

            for (Object obj : this.mapIdVindiBO.values()) {

                if (obj instanceof ProdutoAssinaturaVindiBO__b) {
                    produtoBOList.add((ProdutoAssinaturaVindiBO__b) obj);
                } 
                
                if (obj instanceof DescontoProdutoAssinaturaVindiBO__b) {
                    descontoBOList.add((DescontoProdutoAssinaturaVindiBO__b) obj);
                } 
            }
            if (!produtoBOList.isEmpty() && !Test.isRunningTest()) { Database.insertImmediate(produtoBOList); }
            if (!descontoBOList.isEmpty() && !Test.isRunningTest()) { Database.insertImmediate(descontoBOList); }
        }
    }

    private void vincularAssinaturasAosBOs(){

        Map<String, SBQQ__Subscription__c> mapItemIdAssinatura = obterMapAssinaturas();

        if(!mapItemIdAssinatura.isEmpty()){

            for (String itemId : mapItemIdAssinatura.keySet()) {

                ProdutoAssinaturaVindiBO__b produtoBO = (ProdutoAssinaturaVindiBO__b) this.mapIdVindiBO.get(itemId);

                if (produtoBO != null){
                    produtoBO.AssinaturaId__c = mapItemIdAssinatura.get(itemId).Id;
                    this.mapIdVindiBO.put(itemId, produtoBO);
                }

            }

            for (String discountId : this.discountIds) {

                DescontoProdutoAssinaturaVindiBO__b descontoBO = (DescontoProdutoAssinaturaVindiBO__b)  this.mapIdVindiBO.get(discountId);

                if (descontoBO != null && descontoBO.ProductItemId__c != null && mapItemIdAssinatura.containsKey(descontoBO.ProductItemId__c)){
                    descontoBO.AssinaturaId__c = mapItemIdAssinatura.get(descontoBO.ProductItemId__c).Id;
                    this.mapIdVindiBO.put(discountId, descontoBO);
                }
            }
        }
        
    }

    private Map<String, SBQQ__Subscription__c> obterMapAssinaturas(){

        Map<String, SBQQ__Subscription__c> mapItemIdAssinatura = new Map<String, SBQQ__Subscription__c>();

        List<SBQQ__Subscription__c> assinaturas = [SELECT Id, SBQQ__OriginalQuoteLine__r.IdVindiItemAssinatura__c FROM SBQQ__Subscription__c 
                                                    WHERE SBQQ__OriginalQuoteLine__r.IdVindiItemAssinatura__c IN : this.productItemIds];

        for (SBQQ__Subscription__c assinatura : assinaturas) {
            mapItemIdAssinatura.put(assinatura.SBQQ__OriginalQuoteLine__r.IdVindiItemAssinatura__c, assinatura);
        }

        return mapItemIdAssinatura;
    }
}