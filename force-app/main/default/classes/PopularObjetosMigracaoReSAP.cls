public class PopularObjetosMigracaoReSAP {
    
    SBQQ__Subscription__c assinatura;
    List<String> productItemIds;
    List<String> discountIds;
    List<String> itensTaxa;
    List<String> itensMulta;
    Map<String, Object> mapIdVindiBO; // Product Id | BigObj
    String assinaturaVindiId;
    Id contaId;

    Log log;
    ProdutoAssinaturaVindiCallout produtoAssinaturaVindiCallout;
    DescontoAssinaturaVindiCallout descontoVindiCallout;
    FaturaVindiCallout faturaVindiCallout;

    ProdutoAssinaturaVindiCallout.ItemDeMigracao itemDeMigracao;

    Map<String, String> nomeDeProdutoMap = new Map<String, String> {
        'Básico Duplo'      =>   'Tranquilidade Duplo',
        'Básico Triplo'     =>   'Tranquilidade Família',
        'Black Triplo'      =>   'Black Família',
        'Completo Duplo'    =>   'Tranquilidade Duplo',
        'Completo Triplo'   =>   'Tranquilidade Família',
        'Conforto Tripo'    =>   'Conforto Família',
        'Exclusivo Duplo'   =>   'Conforto Duplo',
        'Exclusivo Triplo'  =>   'Conforto Família',
        'Ideal Duplo'       =>   'Conforto Duplo',
        'Ideal Triplo'      =>   'Conforto Família',
        'Plus Duplo'        =>   'Premium Duplo',
        'Plus Triplo'       =>   'Premium Família',
        'Requinte Duplo'    =>   'Premium Duplo',
        'Requinte Triplo'   =>   'Premium Família'
    };
    

    public PopularObjetosMigracaoReSAP(ManipulacaoMassivaAuxiliarBO__b auxiliar, ProdutoAssinaturaVindiCallout.ItemDeMigracao itemDeMigracao) {
        this.mapIdVindiBO = new Map<String, Object>();
        this.productItemIds = new List<String>();
        this.discountIds = new List<String>();
        this.itensTaxa = new List<String>();
        this.itensMulta = new List<String>();
        this.log = new Log();
        this.produtoAssinaturaVindiCallout = new ProdutoAssinaturaVindiCallout(this.log);
        this.descontoVindiCallout = new DescontoAssinaturaVindiCallout(this.log);
        this.faturaVindiCallout = new FaturaVindiCallout(this.log);
        this.assinaturaVindiId = Test.isRunningTest() ? '904089' : auxiliar.Cliente__r.Id_Assinatura_Vindi__c;
        this.contaId = auxiliar.Cliente__r.Id;
        this.itemDeMigracao = itemDeMigracao;
    }

    public Boolean executar() {

        Boolean retorno = true;
        try {
            if (String.isNotEmpty(this.assinaturaVindiId)) {
                consultarProductItensNaVindi();
                consultarFaturasPorProductItem();
                preencherDataDeCriacaoNosDescontos();
                vincularAssinaturasAosBOs();
                vincularAssinaturasAosBOsMULTA();
                vincularAssinaturasAosBOsTAXA();
                inserirRegistrosBO();
            }
        } catch (Exception ex) {
            System.debug('ex.getMessage() --> ' + ex.getMessage());
            System.debug('ex.getStackTraceString() --> ' + ex.getStackTraceString());
            retorno = false;
            this.log.excecaoSemSalvar(ex);
        } finally {
            this.log.salvar();
        }

        return retorno;
    }

    private void consultarProductItensNaVindi() {

        List<ProdutoAssinaturaVindiCallout.ProductItem> itens = itemDeMigracao.obterItensDeProduto();

        if(itens != null && itens.size() > 0){

            for (ProdutoAssinaturaVindiCallout.ProductItem item : itens) {
                if(item.status == 'active'){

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
                    System.debug('Item Product Name::: ' + item.product?.name);
                    produtoBO.ProductName__c = obterNomeDoProduto(item.product?.name);

                    String nomeProduto = item.product?.name != null ? item.product.name.toLowerCase() : null;

                    if(nomeProduto != null && nomeProduto.contains('taxa')){
                        produtoBO.ItemDeManutencao__c = 'TAXA';
                        this.itensTaxa.add(item.id);
                    }
                    if(nomeProduto != null && nomeProduto.contains('multa')){
                        produtoBO.ItemDeManutencao__c = 'MULTA';
                        this.itensMulta.add(item.id);
                    }

                    this.mapIdVindiBO.put(item.id, produtoBO);

                    if(item.discounts != null){
                        for (ProdutoAssinaturaVindiCallout.Discount desconto : item.discounts) {
                            if (!this.mapIdVindiBO.containsKey(desconto.id)) {
        
                                this.discountIds.add(desconto.id);
        
                                DescontoProdutoAssinaturaVindiBO__b descontoBO = new DescontoProdutoAssinaturaVindiBO__b();
                                descontoBO.DiscountId__c = desconto.id;
                                descontoBO.ProductItemId__c = item.id;
                                descontoBO.ValorMonetario__c = desconto.amount;
                                descontoBO.ValorPercentual__c = desconto.percentage;
                                descontoBO.CiclosTotais__c = desconto.cycles;
                                descontoBO.ProcessadoNoSF__c = 'FALSE';
                                descontoBO.ClienteId__c = this.contaId;
                                descontoBO.CiclosUtilizados__c = 0;
                                System.debug('Item Product Name Desconto::: ' + item.product?.name);
                                descontoBO.ProductName__c = obterNomeDoProduto(item.product?.name);
        
                                this.mapIdVindiBO.put(desconto.id, descontoBO);
                            }
                        }
                    }
                }
                
            }
        }
    }

    private void consultarFaturasPorProductItem() {
        
        for (FaturaVindiCallout.BillExtension bill : itemDeMigracao.bills) {

            String status = bill.status == 'pending' ? 'open' : bill.status;

            if(status == 'open'|| status == 'paid'){
                for (FaturaVindiCallout.BillItem billItem : bill.bill_items) {

                    if (this.mapIdVindiBO.containsKey(billItem.product_item.id)) {
    
                        ProdutoAssinaturaVindiBO__b produtoBO = (ProdutoAssinaturaVindiBO__b) this.mapIdVindiBO.get(billItem.product_item.id);
    
                        if (produtoBO != null) {
    
                            if (billItem.discount != null) {
                                
                                if (!this.mapIdVindiBO.containsKey(billItem.discount.id)) {
            
                                    this.discountIds.add(billItem.discount.id);
            
                                    DescontoProdutoAssinaturaVindiBO__b descontoBO = new DescontoProdutoAssinaturaVindiBO__b();
                                    descontoBO.DiscountId__c = billItem.discount.id;
                                    descontoBO.ProductItemId__c = billItem.product_item.id;
                                    descontoBO.ValorMonetario__c = billItem.discount.amount != null ? Decimal.valueOf(billItem.discount.amount) : null;
                                    descontoBO.ValorPercentual__c = billItem.discount.percentage;
                                    descontoBO.CiclosTotais__c = billItem.discount.cycles;
                                    descontoBO.ProcessadoNoSF__c = 'FALSE';
                                    descontoBO.ClienteId__c = this.contaId;
                                    descontoBO.CiclosUtilizados__c = 0;
                                    descontoBO.ProductName__c = obterNomeDoProduto(billItem.product?.name);
            
                                    this.mapIdVindiBO.put(billItem.discount.id, descontoBO);
                                }
    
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
    }

    private void preencherDataDeCriacaoNosDescontos(){

        Map<String, DescontoAssinaturaVindiCallout.Discount> descontosPorIdMap = itemDeMigracao.obterMapaDeDescontosPorId();

        if(this.discountIds.size() > 0){

            for (String discountId : this.discountIds) {

                DescontoAssinaturaVindiCallout.Discount desconto = descontosPorIdMap.get(discountId);
                if (this.mapIdVindiBO.containsKey(discountId) && desconto != null && desconto.created_at != null) {

                    DescontoProdutoAssinaturaVindiBO__b descontoBO = (DescontoProdutoAssinaturaVindiBO__b) this.mapIdVindiBO.get(discountId);
                                                        descontoBO.DataCriacao__c = DateTime.ValueOf(desconto.created_at.replace('T',' '));

                    this.mapIdVindiBO.put(discountId, descontoBO);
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

    private void vincularAssinaturasAosBOsTAXA(){
        if(this.itensTaxa.size() > 0){
            List<Item_de_manutencao__c> itensDeManutencaoList = [SELECT Id, ProductItemId__c, Assinatura__c FROM Item_de_manutencao__c WHERE RecordTypeId = :ItemDeManutencaoTipoDeRegistro.TAXA_DE_PRORROGACAO AND ProductItemId__c IN :this.itensTaxa];

            for (Item_de_manutencao__c item : itensDeManutencaoList) {

                ProdutoAssinaturaVindiBO__b produtoBO = (ProdutoAssinaturaVindiBO__b) this.mapIdVindiBO.get(item.ProductItemId__c);

                if (produtoBO != null){
                    produtoBO.AssinaturaId__c = item.Assinatura__c;
                    this.mapIdVindiBO.put(item.ProductItemId__c, produtoBO);
                }
            }
        }
    }

    private void vincularAssinaturasAosBOsMULTA(){
        if(this.itensMulta.size() > 0){

            Map<String, String> mapQuoteItemId = new Map<String, String>();
            List<SBQQ__QuoteLine__c> linhas = [SELECT SBQQ__Number__c, IdVindiItemAssinatura__c, SBQQ__Quote__c FROM SBQQ__QuoteLine__c WHERE SBQQ__Number__c = 2 AND IdVindiItemAssinatura__c IN: this.itensMulta];

            if(linhas.size() > 0){
                for (SBQQ__QuoteLine__c linha : linhas) {
                    mapQuoteItemId.put(linha.SBQQ__Quote__c, linha.IdVindiItemAssinatura__c);
                }

                List<SBQQ__Subscription__c> assinaturas = [SELECT Id, SBQQ__QuoteLine__r.SBQQ__Quote__c FROM SBQQ__Subscription__c 
                                                            WHERE SBQQ__QuoteLine__r.SBQQ__Quote__c IN : mapQuoteItemId.keySet()];

                if(assinaturas.size() > 0){

                    for (SBQQ__Subscription__c assinatura : assinaturas) {

                        String vindiItemId = mapQuoteItemId.get(assinatura.SBQQ__QuoteLine__r.SBQQ__Quote__c);
                        ProdutoAssinaturaVindiBO__b produtoBO = (ProdutoAssinaturaVindiBO__b) this.mapIdVindiBO.get(vindiItemId);

                        if (produtoBO != null){
                            produtoBO.AssinaturaId__c = assinatura.Id;
                            this.mapIdVindiBO.put(vindiItemId, produtoBO);
                        }
                    }
                }                                            
            }
        }
    }

    private Map<String, SBQQ__Subscription__c> obterMapAssinaturas(){

        Map<String, SBQQ__Subscription__c> mapItemIdAssinatura = new Map<String, SBQQ__Subscription__c>();

        List<SBQQ__Subscription__c> assinaturas = [SELECT Id, SBQQ__OriginalQuoteLine__r.IdVindiItemAssinatura__c 
                                                    FROM SBQQ__Subscription__c 
                                                    WHERE SBQQ__OriginalQuoteLine__r.IdVindiItemAssinatura__c IN : this.productItemIds];

        for (SBQQ__Subscription__c assinatura : assinaturas) {
            mapItemIdAssinatura.put(assinatura.SBQQ__OriginalQuoteLine__r.IdVindiItemAssinatura__c, assinatura);
        }

        return mapItemIdAssinatura;
    }

    private String obterNomeDoProduto(String productNameVindi) {
        if (nomeDeProdutoMap.containsKey(productNameVindi)) {
            return nomeDeProdutoMap.get(productNameVindi);
        } else {
            return productNameVindi;
        }
    }
}