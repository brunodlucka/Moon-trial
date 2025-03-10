@isTest
public class ReconciliacaoSAPCallOutTest {
    @TestSetup
    public static void setUp () {
        Request_Parameters__c parametroLoginSAP = ReconciliacaoSAPCallOutFixtures.criarParametroLoginSAP();

        insert parametroLoginSAP;

        Request_Parameters__c parametroReconciliacaoSAP = ReconciliacaoSAPCallOutFixtures.criarParametroReconciliacaoSAP();

        insert parametroReconciliacaoSAP;
    }

    @isTest
    public static void montarCorpoDaReconciliacaoTest() {
        ReconciliacaoSAPCallOut.Reconciliation reconciliacao = new ReconciliacaoSAPCallOut(new Log()).montarCorpo(new ReconciliacaoSAPCallOutFixtures.ComandoStub());

        System.assertEquals(String.valueOf(Date.today()), reconciliacao.ReconDate);
        System.assertEquals('coaCard', reconciliacao.CardOrAccount);

        System.assertEquals('SFdev-000732', reconciliacao.InternalReconciliationOpenTransRows[0].ShortName);
        System.assertEquals('13', reconciliacao.InternalReconciliationOpenTransRows[0].SrcObjTyp);
        System.assertEquals('tYES', reconciliacao.InternalReconciliationOpenTransRows[0].Selected);
        System.assertEquals(5015767, reconciliacao.InternalReconciliationOpenTransRows[0].SrcObjAbs);
        System.assertEquals(7245513, reconciliacao.InternalReconciliationOpenTransRows[0].TransId);
        System.assertEquals('codCredit', reconciliacao.InternalReconciliationOpenTransRows[0].CreditOrDebit);
        System.assertEquals(100.0, reconciliacao.InternalReconciliationOpenTransRows[0].ReconcileAmount);

        System.assertEquals('SFdev-000732', reconciliacao.InternalReconciliationOpenTransRows[1].ShortName);
        System.assertEquals('14', reconciliacao.InternalReconciliationOpenTransRows[1].SrcObjTyp);
        System.assertEquals('tYES', reconciliacao.InternalReconciliationOpenTransRows[1].Selected);
        System.assertEquals(602367, reconciliacao.InternalReconciliationOpenTransRows[1].SrcObjAbs);
        System.assertEquals(7245510, reconciliacao.InternalReconciliationOpenTransRows[1].TransId);
        System.assertEquals('codDebit', reconciliacao.InternalReconciliationOpenTransRows[1].CreditOrDebit);
        System.assertEquals(100.0, reconciliacao.InternalReconciliationOpenTransRows[1].ReconcileAmount);
    }

    @isTest
    public static void criarReconciliacaoTest() {
        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();

        StaticResourceCalloutMock mockLogin = new StaticResourceCalloutMock();
        mockLogin.setStaticResource('LoginSapSucesso');
        multiStaticMock.addRequestMock('callout:SAP/Login', mockLogin);

        StaticResourceCalloutMock mockReconciliacao = new StaticResourceCalloutMock();
        mockReconciliacao.setStaticResource('PostReconciliacaoSAPResource');
        multiStaticMock.addRequestMock('callout:SAP/InternalReconciliations', mockReconciliacao);

        Test.setMock(HttpCalloutMock.class, multiStaticMock);

        Test.startTest();
        new ReconciliacaoSAPCallOut(new Log()).criar(new ReconciliacaoSAPCallOutFixtures.ComandoStub());
        Integer quantidadeDeCalloutsEnviados = Limits.getCallouts();
        Test.stopTest();

        System.assertEquals(2, quantidadeDeCalloutsEnviados, 'Deveria ter enviado 2 callouts');
    }

    @isTest
    public static void criarReconciliacaoComRespostaTest() {
        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();

        StaticResourceCalloutMock mockLogin = new StaticResourceCalloutMock();
        mockLogin.setStaticResource('LoginSapSucesso');
        multiStaticMock.addRequestMock('callout:SAP/Login', mockLogin);

        StaticResourceCalloutMock mockReconciliacao = new StaticResourceCalloutMock();
        mockReconciliacao.setStaticResource('PostReconciliacaoSAPResource');
        multiStaticMock.addRequestMock('callout:SAP/InternalReconciliations', mockReconciliacao);

        Test.setMock(HttpCalloutMock.class, multiStaticMock);

        Test.startTest();
        new ReconciliacaoSAPCallOut(new Log()).criarComResposta(new ReconciliacaoSAPCallOutFixtures.ComandoStub());
        Integer quantidadeDeCalloutsEnviados = Limits.getCallouts();
        Test.stopTest();

        System.assertEquals(2, quantidadeDeCalloutsEnviados, 'Deveria ter enviado 2 callouts');
    }

    @isTest
    public static void criarReconciliacaoPorParcelinhaTest() {
        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();

        StaticResourceCalloutMock mockLogin = new StaticResourceCalloutMock();
        mockLogin.setStaticResource('LoginSapSucesso');
        multiStaticMock.addRequestMock('callout:SAP/Login', mockLogin);

        StaticResourceCalloutMock mockReconciliacao = new StaticResourceCalloutMock();
        mockReconciliacao.setStaticResource('PostReconciliacaoSAPResource');
        multiStaticMock.addRequestMock('callout:SAP/InternalReconciliations', mockReconciliacao);

        Map<Integer,ParcelaSAPCallout.Parcelinha> parcelinhasParaDescontar = new Map<Integer,ParcelaSAPCallout.Parcelinha>();
        parcelinhasParaDescontar.put(1, null);
        parcelinhasParaDescontar.put(2, null);

        Test.setMock(HttpCalloutMock.class, multiStaticMock);

        Test.startTest();
        new ReconciliacaoSAPCallOut(new Log()).criarReconciliacaoPorParcelinha(new ReconciliacaoSAPCallOutFixtures.ComandoStub(), parcelinhasParaDescontar);
        Integer quantidadeDeCalloutsEnviados = Limits.getCallouts();
        Test.stopTest();

        System.assertEquals(2, quantidadeDeCalloutsEnviados, 'Deveria ter enviado 2 callouts');
    }
}