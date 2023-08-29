/**
 * @Author: Gabriel Oliveira
 * @Descrição: Classe UseCase para downgrade de Assinatura na Vindi
 * @Data: 20/12/2021
 */

public class DowngradeAssinaturaVindiUseCase {

    public static final String ATIVO = 'active';
    public static final String POR_UNIDADE = 'per_unit';
    public static final String VALOR = 'amount';
    public static final String PRODUTO_MULTA = 'MULTA';

    Log log;
    ProdutoAssinaturaVindiCallout produtoAssinaturaVindiCallOut;
    DescontoAssinaturaVindiCallout descontoAssinaturaVindiCallOut;
    AssinaturaSAPCallout assinaturaSAPCallout;
    SubscriptionRepository subscriptionRepo;
    QuoteLineRepository quoteLineRepo;
    ContractRepository contractRepo;
    ProductRepository productRepo;
    AccountRepository contaRepo;
    ParametrosProcesso parametros;
    QuoteRepository quoteRepository;
    TokenSAP token;

    public DowngradeAssinaturaVindiUseCase(ParametrosProcesso parametros) {
        this.log = new Log();
        this.produtoAssinaturaVindiCallOut = new ProdutoAssinaturaVindiCallout(this.log);
        this.descontoAssinaturaVindiCallOut = new DescontoAssinaturaVindiCallout(this.log);
        this.token =  new TokenSAP(this.log);
        this.assinaturaSAPCallout = new AssinaturaSAPCallout(this.log);
        this.subscriptionRepo = new SubscriptionRepository();
        this.quoteLineRepo = new QuoteLineRepository();
        this.contractRepo = new ContractRepository();
        this.productRepo = new ProductRepository();
        this.quoteRepository = new QuoteRepository();
        this.contaRepo = new AccountRepository();
        this.parametros = parametros;
    }

    public void iniciar() {
        /*13/01 - Gabriel Oliveira - ponto a ser refinado com o PO, não deletar pois será utilizado em US futura
        if (assinaturaAtual.SBQQ__QuoteLine__r?.SBQQ__TotalDiscountAmount__c != null && assinaturaAtual.SBQQ__QuoteLine__r?.IdVindiItemAssinaturaDesconto__c != null) {
            removerDescontoDoProdutoAtualCallOut(assinaturaAtual.SBQQ__QuoteLine__r?.IdVindiItemAssinaturaDesconto__c);
        }*/

        SBQQ__Subscription__c assinaturaAtual = subscriptionRepo.obterPorId(this.parametros.assinaturaId);
        SBQQ__Subscription__c novaAssinaturaDowngrade = subscriptionRepo.obterPorId(this.parametros.idNovaAssinaturaDowngrade);
        SBQQ__QuoteLine__c linhaCotacaoProdutoMulta = quoteLineRepo.obterPorId(this.parametros.idLinhaCotacaoProdutoMulta);
        SBQQ__QuoteLine__c linhaCotacaoNovaAssinaturaDowngrade = quoteLineRepo.obterPorId(novaAssinaturaDowngrade.SBQQ__QuoteLine__r.Id);
        SBQQ__Quote__c cotacao = this.quoteRepository.obterPorId(assinaturaAtual.SBQQ__QuoteLine__r.SBQQ__Quote__c);
        SBQQ__QuoteLine__c linhaCotacaoAssinaturaAtualProdutoMulta = quoteLineRepo.obterPor(cotacao.Id, PRODUTO_MULTA);

        RespostasVindi respostasVindi = realizarOperacoesVindi(assinaturaAtual, novaAssinaturaDowngrade, linhaCotacaoProdutoMulta, this.parametros);
        realizarOperacoesSAP(assinaturaAtual, novaAssinaturaDowngrade, linhaCotacaoNovaAssinaturaDowngrade, linhaCotacaoProdutoMulta);
        realizarOperacoesSalesforce(respostasVindi.itemResponse, respostasVindi.itemMultaResponse, novaAssinaturaDowngrade, 
        linhaCotacaoProdutoMulta, assinaturaAtual, linhaCotacaoNovaAssinaturaDowngrade, linhaCotacaoAssinaturaAtualProdutoMulta);
    }

    private void realizarOperacoesSalesforce(ProdutoAssinaturaVindiCallout.ProductItemResponse itemResponse, ProdutoAssinaturaVindiCallout.ProductItemResponse itemMultaResponse, SBQQ__Subscription__c novaAssinaturaDowngrade, SBQQ__QuoteLine__c linhaCotacaoProdutoMulta, SBQQ__Subscription__c assinaturaAtual, SBQQ__QuoteLine__c linhaCotacaoNovaAssinaturaDowngrade, SBQQ__QuoteLine__c linhaCotacaoAssinaturaAtualProdutoMulta){
        this.descontoAssinaturaVindiCallOut.salvarLogs(novaAssinaturaDowngrade.SBQQ__Account__c);
        linhaCotacaoNovaAssinaturaDowngrade.IdVindiItemAssinatura__c = assinaturaAtual.Id_Multa_Vindi__c;

        linhaCotacaoNovaAssinaturaDowngrade.IdVindiItemAssinatura__c = itemMultaResponse.product_item.id;
        quoteLineRepo.atualizar(linhaCotacaoNovaAssinaturaDowngrade);
        
        linhaCotacaoProdutoMulta.IdVindiItemAssinatura__c = itemMultaResponse.product_item.id;
        quoteLineRepo.atualizar(linhaCotacaoProdutoMulta);

        linhaCotacaoAssinaturaAtualProdutoMulta.IdVindiItemAssinatura__c = assinaturaAtual.Id_Multa_Vindi__c;
        quoteLineRepo.atualizar(linhaCotacaoAssinaturaAtualProdutoMulta);
        
        this.subscriptionRepo.atualizar(assinaturaAtual);
    }

    private RespostasVindi realizarOperacoesVindi(SBQQ__Subscription__c assinaturaAtual, SBQQ__Subscription__c novaAssinaturaDowngrade, SBQQ__QuoteLine__c linhaCotacaoProdutoMulta, ParametrosProcesso parametros){
        RespostasVindi respostas = new RespostasVindi();
        atualizarQuantidadeDoProdutoAtualCallOut(assinaturaAtual);
        respostas.itemResponse = inserirProdutoDowngradeCallOut(novaAssinaturaDowngrade, this.parametros.mensalidadePlanoDowngrade);
        respostas.itemMultaResponse = inserirProdutoMultaCallOut(linhaCotacaoProdutoMulta, novaAssinaturaDowngrade.SBQQ__Account__r.Id_Assinatura_Vindi__c);
        inserirDescontoDeCreditoCallOut(novaAssinaturaDowngrade, respostas.itemResponse.product_item, parametros);
        return respostas;
    }

    private void realizarOperacoesSAP(SBQQ__Subscription__c assinaturaAtual, SBQQ__Subscription__c novaAssinaturaDowngrade, SBQQ__QuoteLine__c linhaCotacaoNovaAssinaturaDowngrade, SBQQ__QuoteLine__c linhaCotacaoProdutoMulta){
        Contract contrato = contractRepo.obterPor(assinaturaAtual.SBQQ__Contract__c);
        atualizarItensAssinaturaSAP(contrato, assinaturaAtual, novaAssinaturaDowngrade);
        Account conta = this.contaRepo.obterPorId(contrato.AccountId);

        new GerarParcelaSAPUseCase(conta, new List<SBQQ__QuoteLine__c>{linhaCotacaoNovaAssinaturaDowngrade}, contrato, this.log, this.token).iniciar();

        if(temValorDeMulta()){
            GerarParcelaMultaSAPUseCase.ParametrosEntrada parametrosParcelaSAP = montarParametrosParcelaMultaSAP(conta, linhaCotacaoProdutoMulta, contrato, assinaturaAtual, linhaCotacaoNovaAssinaturaDowngrade.SBQQ__Product__r.Categoria_SAP__c);
            new GerarParcelaMultaSAPUseCase(parametrosParcelaSAP).iniciar();
        }
    }

    private void atualizarItensAssinaturaSAP(Contract contrato, SBQQ__Subscription__c assinaturaAtual, SBQQ__Subscription__c novaAssinaturaDowngrade){
        AssinaturaSAPCallout.SubscriptionResponse subscriptionResponse = this.assinaturaSAPCallout.consultar(contrato.Id_Assinatura_SAP__c);

        AssinaturaSAPCallout.Subscription subscriptionStatus = new AssinaturaSAPCallout.Subscription();
        subscriptionStatus.Status = 'asOnHold';
        this.assinaturaSAPCallout.atualizar(contrato.Id_Assinatura_SAP__c, subscriptionStatus);

        Product2 produtoTaxaAdm = this.productRepo.obterPorProductCode(ConfiguracaoEmpresaUtils.PRODUTO_TAXA_ADMINITRATIVO);

        AssinaturaSAPCallout.Subscription subscriptionDados = new AssinaturaSAPCallout.Subscription();
        List<AssinaturaSAPCallout.BlanketAgreementsItemsLine> listaItemsLine = new List<AssinaturaSAPCallout.BlanketAgreementsItemsLine>();
        for(AssinaturaSAPCallout.BlanketAgreementsItemsLine item : subscriptionResponse.getItensAssinatura()){
            if(item.ItemNo == assinaturaAtual.SBQQ__Product__r.IdSAP__c){
                Decimal PlannedQuantity = assinaturaAtual.SBQQ__Quantity__c == 0 ? 1 : assinaturaAtual.SBQQ__Quantity__c;
                listaItemsLine.add(new AssinaturaSAPCallout.BlanketAgreementsItemsLine().criar(PlannedQuantity, item.UnitPrice, item.U_PriceBefDi, item));
            }
            else if(item.ItemNo == novaAssinaturaDowngrade.SBQQ__Product__r.IdSAP__c){
                listaItemsLine.add(new AssinaturaSAPCallout.BlanketAgreementsItemsLine().criar(novaAssinaturaDowngrade.SBQQ__Quantity__c, 
                                                                   novaAssinaturaDowngrade.SBQQ__NetPrice__c,
                                                                   novaAssinaturaDowngrade.SBQQ__ListPrice__c,
                                                                   item));
            }
            else if(item.ItemNo == produtoTaxaAdm.IdSAP__c){
                listaItemsLine.add(new AssinaturaSAPCallout.BlanketAgreementsItemsLine().criar(item.PlannedQuantity, 
                                                                                               parametros.totalMulta().setScale(2), 
                                                                                               parametros.totalMulta().setScale(2), 
                                                                                               item));
            }
        }
        subscriptionDados.BlanketAgreements_ItemsLines = listaItemsLine;

        this.assinaturaSAPCallout.atualizar(contrato.Id_Assinatura_SAP__c, subscriptionDados);

        subscriptionStatus.Status = 'asApproved';
        this.assinaturaSAPCallout.atualizar(contrato.Id_Assinatura_SAP__c, subscriptionStatus);
    }

    private void atualizarQuantidadeDoProdutoAtualCallOut(SBQQ__Subscription__c assinaturaAtual) {
        ProdutoAssinaturaVindiCallout.ProductItemBase productItem = new ProdutoAssinaturaVindiCallout.ProductItemBase();
        productItem.id = assinaturaAtual.SBQQ__QuoteLine__r.IdVindiItemAssinatura__c;
        productItem.status = ATIVO;
        if (assinaturaAtual.SBQQ__Quantity__c > 0) {
            productItem.quantity = Integer.valueof(assinaturaAtual.SBQQ__Quantity__c);
        } else {
            ProdutoAssinaturaVindiCallout.PricingSchema pricingSchema = new ProdutoAssinaturaVindiCallout.PricingSchema();
            productItem.quantity = 1;
            pricingSchema.price = 0;
            productItem.pricing_schema = pricingSchema;
        }

        this.produtoAssinaturaVindiCallOut.atualizarQuantidadeProduto(productItem);
    }

    // 13/01 - Gabriel Oliveira - ponto a ser refinado com o PO, não deletar pois será utilizado em US futura
    // private void removerDescontoDoProdutoAtualCallOut(String idDesconto) {
    //     this.descontoAssinaturaVindiCallOut.removerDescontoNaAssinatura(idDesconto);
    // }

    private ProdutoAssinaturaVindiCallout.ProductItemResponse inserirProdutoDowngradeCallOut(SBQQ__Subscription__c novaAssinaturaDowngrade, Decimal mensalidadePlanoDowngrade) {
        ProdutoAssinaturaVindiCallout.ProductItem productItem = new ProdutoAssinaturaVindiCallout.ProductItem();
        ProdutoAssinaturaVindiCallout.PricingSchema pricingSchema = new ProdutoAssinaturaVindiCallout.PricingSchema();
        pricingSchema.price = (mensalidadePlanoDowngrade/novaAssinaturaDowngrade.SBQQ__Quantity__c);
        pricingSchema.schema_type = POR_UNIDADE;
        productItem.product_id = Integer.valueof(novaAssinaturaDowngrade.SBQQ__Product__r.IdVindi__c);
        productItem.subscription_id = Integer.valueof(novaAssinaturaDowngrade.SBQQ__Account__r.Id_Assinatura_Vindi__c);
        productItem.cycles = Integer.valueof(novaAssinaturaDowngrade.SBQQ__QuoteLine__r.SBQQ__DefaultSubscriptionTerm__c);
        productItem.quantity = Integer.valueof(novaAssinaturaDowngrade.SBQQ__Quantity__c);
        productItem.pricing_schema = pricingSchema;
        productItem.status = ATIVO;

        return this.produtoAssinaturaVindiCallOut.adicionarProdutoNaAssinatura(productItem);
    }

    private ProdutoAssinaturaVindiCallout.ProductItemResponse inserirProdutoMultaCallOut(SBQQ__QuoteLine__c linhaCotacaoProdutoMulta, String idAssinaturaVindi) {
        ProdutoAssinaturaVindiCallout.ProductItem productItem = new ProdutoAssinaturaVindiCallout.ProductItem();
        ProdutoAssinaturaVindiCallout.PricingSchema pricingSchema = new ProdutoAssinaturaVindiCallout.PricingSchema();
        pricingSchema.price = this.parametros.parcelaMulta();
        pricingSchema.schema_type = POR_UNIDADE;
        productItem.id = null;
        productItem.subscription_id = Integer.valueof(idAssinaturaVindi);
        productItem.cycles = Integer.valueof(linhaCotacaoProdutoMulta.SBQQ__DefaultSubscriptionTerm__c);
        productItem.quantity = 1;
        productItem.product_id = Integer.valueof(linhaCotacaoProdutoMulta.SBQQ__Product__r.IdVindi__c);
        productItem.status = ATIVO;
        productItem.pricing_schema = pricingSchema;

        return this.produtoAssinaturaVindiCallOut.adicionarProdutoNaAssinatura(productItem);
    }

    private void inserirDescontoDeCreditoCallOut(SBQQ__Subscription__c novaAssinaturaDowngrade, ProdutoAssinaturaVindiCallout.ProductItem productItemDowngrade, ParametrosProcesso parametros) {
        DescontoAssinaturaVindiCallout.Discount desconto = new DescontoAssinaturaVindiCallout.Discount();
        desconto.product_item_id = Integer.valueof(productItemDowngrade.id);
        desconto.discount_type = VALOR;
        desconto.amount = parametros.calcularValorDesconto(novaAssinaturaDowngrade);
        desconto.cycles = Integer.valueof(novaAssinaturaDowngrade.SBQQ__QuoteLine__r.SBQQ__DefaultSubscriptionTerm__c);
        desconto.quantity = 1;

        this.descontoAssinaturaVindiCallOut.adicionarDescontoNaAssinatura(desconto);
    }

    private GerarParcelaMultaSAPUseCase.ParametrosEntrada montarParametrosParcelaMultaSAP(Account conta, SBQQ__QuoteLine__c linha, Contract contrato,SBQQ__Subscription__c assinatura, String categoriaSAP) {
        Product2 produtoMulta = this.productRepo.obterPorProductCode(ConfiguracaoEmpresaUtils.PRODUTO_MULTA);
        GerarParcelaMultaSAPUseCase.ParametrosEntrada parametrosParcelaSAP = new GerarParcelaMultaSAPUseCase.ParametrosEntrada();
        parametrosParcelaSAP.conta = conta;
        parametrosParcelaSAP.linha = linha;
        parametrosParcelaSAP.contrato = contrato;
        parametrosParcelaSAP.log = this.log;
        parametrosParcelaSAP.token = this.token;
        parametrosParcelaSAP.totalMultas = this.parametros.totalMulta().setScale(2);
        parametrosParcelaSAP.assinatura = assinatura;
        parametrosParcelaSAP.controlAccount = produtoMulta?.Control_Account__c?.toPlainString();
        parametrosParcelaSAP.categoriaSAP = assinatura.SBQQ__Product__r.Categoria_SAP__c;
        return parametrosParcelaSAP;
    }

    private Boolean temValorDeMulta() {
        return this.parametros.totalMulta() > 0;
    }

    private class RespostasVindi{
        private ProdutoAssinaturaVindiCallout.ProductItemResponse itemResponse;
        private ProdutoAssinaturaVindiCallout.ProductItemResponse itemMultaResponse;
    }

    public class ParametrosProcesso {
        public String assinaturaId;
        public String idNovaAssinaturaDowngrade;
        public Decimal mensalidadePlanoDowngrade;
        public String idLinhaCotacaoProdutoMulta;
        public Decimal multaNaoCompensatoria;
        public Decimal multaPermanenciaMinima;
        public Integer cicloAtual;
        public Integer totalCiclos;
        public Decimal credito;
        public Integer diariasAlteradas;
        public Decimal valorListaProduto;

        private Decimal totalMulta(){
            return multaNaoCompensatoria + multaPermanenciaMinima;
        }

        private Decimal parcelaMulta() {
            return ((totalMulta()) / (totalCiclos - cicloAtual));
        }

        private Decimal parcelaCredito() {
            return (credito / (totalCiclos - cicloAtual));
        }

        private Integer ciclosRestantes() {
            return totalCiclos - cicloAtual;
        }

        private Decimal calcularValorDesconto(SBQQ__Subscription__c assinatura) {
            if((valorListaProduto/ciclosRestantes()) * (assinatura.SBQQ__QuoteLine__r.SBQQ__Quantity__c) > (credito/ciclosRestantes())) {
                return credito/ciclosRestantes();
            }else{
                return (valorListaProduto * assinatura.SBQQ__QuoteLine__r.SBQQ__Quantity__c) / ciclosRestantes();
            }
        }
    }
}