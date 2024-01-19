@isTest
public class ReprovarOppUpgradeComunidadeUseCaseTest {
    @TestSetup
    static void makeData() {
        TriggerFlow__c tf = new TriggerFlow__c();
        tf.Oportunidade_Trigger__c = true;
        insert tf;

        Account conta = TestUtils.criarConta(false);
        conta.Id_Assinatura_Vindi__c = '1234';
        conta.Type = AccountPickListsValues.CLIENTE;
        insert conta;

        Contact contato = TestUtils.criarContato(conta, true);

        Entitlement direito = testUtils.criarDireito(true, conta);
        Administracao_de_Assuntos__c assunto = TestUtils.criarAssunto(true, direito);
        Case caso = TestUtils.criarCaso(true, conta, contato, assunto);

        Opportunity oportunidadeUpgrade = TestUtils.criarOportunidade(conta, 'Cartão de Crédito', false);
        oportunidadeUpgrade.Tipo_da_Oportunidade__c = OpportunityPickListsValues.UPGRADE_PLANO;
        oportunidadeUpgrade.Origem_da_Oportunidade__c = OpportunityPickListsValues.COMUNIDADE;
        oportunidadeUpgrade.StageName = OpportunityPickListsValues.ANALISE_CREDITO;
        oportunidadeUpgrade.Caso_de_Upgrade__c = caso.Id;
        insert oportunidadeUpgrade;

        SBQQ__Quote__c cotacao = TestUtils.criarCotacao(oportunidadeUpgrade, 'Cartão de Crédito', true);

        Product2 produto = TestUtils.criarProdutoCompletoDuplo();
        insert produto;

        PricebookEntry pbe = TestUtils.criarPricebookEntry(Test.getStandardPricebookId(), produto, 361.68);
        insert pbe;

        SBQQ__QuoteLine__c quoteLine = TestUtils.criarLinhaDeCotacao(cotacao, produto, pbe, 7);
        insert quoteLine;

        Contrato_Pai__c contratoPai = TestUtils.criarContratoPai(conta, true);
        Contract contratoFilho = TestUtils.criarContratoFilho(false, conta, contratoPai, Test.getStandardPricebookId());
        contratoFilho.Id_Assinatura_SAP__c =  '999999';
        insert contratoFilho;

        SBQQ__Subscription__c assinaturaAtual = TestUtils.criarAssinatura(false, conta, produto, contratoFilho);
        assinaturaAtual.SBQQ__QuoteLine__c = quoteLine.Id;
        assinaturaAtual.SBQQ__OriginalQuoteLine__c = quoteLine.Id;
        assinaturaAtual.DiariasUtilizadas__c = 0;
        assinaturaAtual.Status__c = SubscriptionPickListsValues.CANCELADO_POR_UPGRADE;
        insert assinaturaAtual;

        oportunidadeUpgrade.Assinatura_para_Upgrade__c = assinaturaAtual.Id;
        update oportunidadeUpgrade;
    }

    @isTest
    public static void deveRealizarRollbackDeReprovacaoDeAnaliseDeCreditoOportunidadeUpgradeComunidadeTest() {
        Opportunity op = TestUtils.obterPrimeiraOportunidadeEncontrada();

        Test.startTest();
        op.StageName = OpportunityPickListsValues.FECHADOPERDIDO;
        op.Motivo_do_Insucesso__c = 'Recusado pelo Analista de Crédito';
        op.Motivo_da_Recusa__c = 'Dívida na Montreal Viagens';
        update op;
        Test.stopTest();

        SBQQ__Subscription__c sub = [SELECT Id, Status__c FROM SBQQ__Subscription__c LIMIT 1];
        Case caso = [SELECT Id, Status FROM Case LIMIT 1];

        Assert.areEqual(SubscriptionPickListsValues.ATIVO, sub.Status__c);
        Assert.areEqual(CasePickListsValues.FINALIZADO, caso.Status);
    }
}