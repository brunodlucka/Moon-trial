/**
 * UseCase chamada no upgrade de assinatura (ConversaoOportunidadeTipoUpgradeUseCase) para atualizar o contrato guarda-chuva e criar o parcelão no SAP. 
 * Essa UseCase NÃO tem responsabilidade de persistir dados nos objetos do SF. 
 * Autor: Leonardo Barão
 * Data: 27/03/2024
 */
public class UpgradeAssinaturaSAPUseCase {
    SBQQ__Subscription__c assinaturaAntiga;
    SBQQ__QuoteLine__c linhaUpgrade;
    Contract contratoFilho;

    Log log;
    TokenSAP tokenSAP;

    AssinaturaSAPCallout assinaturaSAPCallout;

    public UpgradeAssinaturaSAPUseCase(SBQQ__Subscription__c assinaturaAntiga, SBQQ__QuoteLine__c linhaUpgrade, Contract contratoFilho, Log log) {
        this.assinaturaAntiga = assinaturaAntiga;
        this.linhaUpgrade = linhaUpgrade;
        this.contratoFilho = contratoFilho;
        this.log = log;
        this.tokenSAP = new TokenSAP(this.log);
        this.assinaturaSAPCallout = new AssinaturaSAPCallout(this.log, this.tokenSAP);
    }

    public void executar() {
        try {
            atualizarContratoGuardaChuva();
            criarParcelao();
        } catch (Exception ex) {
            System.debug('Exception UpgradeAssinaturaSAPUseCase: ' + 'Message: ' + ex.getMessage() + ' -> Stack:' + ex.getStackTraceString());
            this.log.excecaoSemSalvar(ex);
        }
    }

    private void atualizarContratoGuardaChuva() {
        AssinaturaSAPCallout.SubscriptionResponse subscriptionResponse = this.assinaturaSAPCallout.consultar(this.contratoFilho.Id_Assinatura_SAP__c);

        AssinaturaSAPCallout.Subscription subscriptionStatus = new AssinaturaSAPCallout.Subscription();
        subscriptionStatus.Status = 'asOnHold';
        this.assinaturaSAPCallout.atualizar(this.contratoFilho.Id_Assinatura_SAP__c, subscriptionStatus);

        AssinaturaSAPCallout.Subscription subscriptionDados = new AssinaturaSAPCallout.Subscription();
        List<AssinaturaSAPCallout.BlanketAgreementsItemsLine> listaItemsLine = new List<AssinaturaSAPCallout.BlanketAgreementsItemsLine>();
        for (AssinaturaSAPCallout.BlanketAgreementsItemsLine item : subscriptionResponse.BlanketAgreements_ItemsLines) {
            if (item.ItemNo == this.assinaturaAntiga.SBQQ__Product__r.IdSAP__c) {
                Decimal PlannedQuantity = this.assinaturaAntiga.SBQQ__Quantity__c - this.linhaUpgrade.SBQQ__Quantity__c == 0 ?
                                            1 : this.assinaturaAntiga.SBQQ__Quantity__c - this.linhaUpgrade.SBQQ__Quantity__c;
                listaItemsLine.add(new AssinaturaSAPCallout.BlanketAgreementsItemsLine().criar(PlannedQuantity, item.UnitPrice, item.U_PriceBefDi, item));
            }
            if (item.ItemNo == this.linhaUpgrade.SBQQ__Product__r.IdSAP__c) {
                listaItemsLine.add(new AssinaturaSAPCallout.BlanketAgreementsItemsLine().criar(this.linhaUpgrade.SBQQ__Quantity__c, 
                                                                                                this.linhaUpgrade.SBQQ__NetPrice__c, 
                                                                                                this.linhaUpgrade.SBQQ__ListPrice__c, 
                                                                                                item));
            }
        }
        subscriptionDados.BlanketAgreements_ItemsLines = listaItemsLine;
        this.assinaturaSAPCallout.atualizar(this.contratoFilho.Id_Assinatura_SAP__c, subscriptionDados);

        subscriptionStatus.Status = 'asApproved';
        this.assinaturaSAPCallout.atualizar(this.contratoFilho.Id_Assinatura_SAP__c, subscriptionStatus);
    }

    private void criarParcelao() {
        Account conta = this.linhaUpgrade.SBQQ__Quote__r.SBQQ__Account__r;
        new GerarParcelaSAPUseCase(conta, new List<SBQQ__QuoteLine__c> { this.linhaUpgrade }, this.contratoFilho, this.log, this.tokenSAP).iniciar(); 
    }
}