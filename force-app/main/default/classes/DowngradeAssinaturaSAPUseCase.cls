/**
 * UseCase chamada no downgrade de assinatura (AprovarCotacaoDowngradeUseCase) para atualizar o contrato guarda-chuva e criar os parcelões no SAP. 
 * Essa UseCase NÃO tem responsabilidade de persistir dados nos objetos do SF. 
 * Autor: Leonardo Barão
 * Data: 28/03/2024
 */
public class DowngradeAssinaturaSAPUseCase {
    Log log;
    TokenSAP token;

    SBQQ__Subscription__c assinaturaAtual;
    SBQQ__QuoteLine__c quoteLineDowngrade;
    SBQQ__QuoteLine__c quoteLineMulta;
    Case casoDowngrade;

    AssinaturaSAPCallout assinaturaSAPCallout;

    ProductRepository productRepo;

    public DowngradeAssinaturaSAPUseCase(SBQQ__Subscription__c assinaturaAtual, SBQQ__QuoteLine__c quoteLineDowngrade, 
                                        SBQQ__QuoteLine__c quoteLineMulta, Case casoDowngrade, Log log) {
        this.assinaturaAtual = assinaturaAtual;
        this.quoteLineDowngrade = quoteLineDowngrade;
        this.quoteLineMulta = quoteLineMulta;
        this.casoDowngrade = casoDowngrade;
        this.log = log;
        this.token =  new TokenSAP(this.log);
        this.assinaturaSAPCallout = new AssinaturaSAPCallout(this.log);
        this.productRepo = new ProductRepository();
    }

    public void executar() {
        try {
            atualizarContratoGuardaChuva();
            criarParceloes();
        } catch (Exception ex) {
            System.debug('Exception DowngradeAssinaturaSAPUseCase >>> ' + 'Message: ' + ex.getMessage() + ' -> Stack:' + ex.getStackTraceString());
            this.log.excecaoSemSalvar(ex);
        }
    }

    private void atualizarContratoGuardaChuva(){
        AssinaturaSAPCallout.SubscriptionResponse subscriptionResponse = this.assinaturaSAPCallout.consultar(this.assinaturaAtual.SBQQ__Contract__r.Id_Assinatura_SAP__c);

        AssinaturaSAPCallout.Subscription subscriptionStatus = new AssinaturaSAPCallout.Subscription();
        subscriptionStatus.Status = 'asOnHold';
        this.assinaturaSAPCallout.atualizar(this.assinaturaAtual.SBQQ__Contract__r.Id_Assinatura_SAP__c, subscriptionStatus);

        Product2 produtoTaxaAdm = this.productRepo.obterPorProductCode(ConfiguracaoEmpresaUtils.PRODUTO_TAXA_ADMINITRATIVO);

        AssinaturaSAPCallout.Subscription subscriptionDados = new AssinaturaSAPCallout.Subscription();
        List<AssinaturaSAPCallout.BlanketAgreementsItemsLine> listaItemsLine = new List<AssinaturaSAPCallout.BlanketAgreementsItemsLine>();
        for (AssinaturaSAPCallout.BlanketAgreementsItemsLine item : subscriptionResponse.getItensAssinatura()) {
            if (item.ItemNo == this.assinaturaAtual.SBQQ__Product__r.IdSAP__c) {
                Decimal PlannedQuantity = this.assinaturaAtual.SBQQ__Quantity__c == 0 ? 1 : this.assinaturaAtual.SBQQ__Quantity__c;
                listaItemsLine.add(new AssinaturaSAPCallout.BlanketAgreementsItemsLine().criar(PlannedQuantity, item.UnitPrice, item.U_PriceBefDi, item));
            } else if (item.ItemNo == this.quoteLineDowngrade.SBQQ__Product__r.IdSAP__c) {
                listaItemsLine.add(new AssinaturaSAPCallout.BlanketAgreementsItemsLine().criar(this.quoteLineDowngrade.SBQQ__Quantity__c, 
                                                                                                this.quoteLineDowngrade.SBQQ__NetPrice__c,
                                                                                                this.quoteLineDowngrade.SBQQ__ListPrice__c,
                                                                                                item));
            } else if (item.ItemNo == produtoTaxaAdm.IdSAP__c) {
                listaItemsLine.add(new AssinaturaSAPCallout.BlanketAgreementsItemsLine().criar(item.PlannedQuantity, 
                                                                                               obterTotalMulta().setScale(2), 
                                                                                               obterTotalMulta().setScale(2), 
                                                                                               item));
            }
        }
        subscriptionDados.BlanketAgreements_ItemsLines = listaItemsLine;

        this.assinaturaSAPCallout.atualizar(this.assinaturaAtual.SBQQ__Contract__r.Id_Assinatura_SAP__c, subscriptionDados);

        subscriptionStatus.Status = 'asApproved';
        this.assinaturaSAPCallout.atualizar(this.assinaturaAtual.SBQQ__Contract__r.Id_Assinatura_SAP__c, subscriptionStatus);
    }

    private void criarParceloes() {
        Account conta = this.quoteLineDowngrade.SBQQ__Quote__r.SBQQ__Account__r;
        Contract contratoFilho = this.assinaturaAtual.SBQQ__Contract__r;
        
        new GerarParcelaSAPUseCase(conta, new List<SBQQ__QuoteLine__c> { this.quoteLineDowngrade }, contratoFilho, this.log, this.token).iniciar();
    
        if (temValorDeMulta()) {
            GerarParcelaMultaSAPUseCase.ParametrosEntrada parametrosParcelaSAP = montarParametrosParcelaMultaSAP(conta, contratoFilho);
            new GerarParcelaMultaSAPUseCase(parametrosParcelaSAP).iniciar();
        }
    }

    private GerarParcelaMultaSAPUseCase.ParametrosEntrada montarParametrosParcelaMultaSAP(Account conta, Contract contrato) {
        Product2 produtoMulta = this.productRepo.obterPorProductCode(ConfiguracaoEmpresaUtils.PRODUTO_MULTA);

        GerarParcelaMultaSAPUseCase.ParametrosEntrada parametrosParcelaSAP = new GerarParcelaMultaSAPUseCase.ParametrosEntrada();
        // parametrosParcelaSAP.conta = conta;
        // parametrosParcelaSAP.linha = this.quoteLineMulta;
        // parametrosParcelaSAP.contrato = contrato;
        // parametrosParcelaSAP.log = this.log;
        // parametrosParcelaSAP.token = this.token;
        // parametrosParcelaSAP.totalMultas = obterTotalMulta().setScale(2);
        // parametrosParcelaSAP.assinatura = this.assinaturaAtual;
        // parametrosParcelaSAP.controlAccount = produtoMulta?.Control_Account__c?.toPlainString();
        // parametrosParcelaSAP.categoriaSAP = this.quoteLineDowngrade.SBQQ__Product__r.Categoria_SAP__c;
        return parametrosParcelaSAP;
    }

    private Decimal obterTotalMulta() {
        Decimal multaPermanenciaMinima = this.casoDowngrade.Multa_por_permanencia_minima__c ?? 0;
        Decimal multaNaoCompensatoria = this.casoDowngrade.Multa_nao_compensatoria__c ?? 0;
        return multaNaoCompensatoria + multaPermanenciaMinima;
    }

    private Boolean temValorDeMulta() {
        return this.quoteLineMulta != null;
    }
}