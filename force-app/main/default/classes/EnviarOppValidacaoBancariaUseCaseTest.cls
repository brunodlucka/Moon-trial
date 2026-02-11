@isTest
public class EnviarOppValidacaoBancariaUseCaseTest {
    
    @TestSetup
    static void makeData() {
        TriggerFlow__c checkBoxTrigger = new TriggerFlow__c();
		checkBoxTrigger.Oportunidade_Trigger__c = true;
        insert checkBoxTrigger;

        Account conta = TestUtils.criarConta(false);
        conta.Id_Assinatura_Vindi__c = null;
        insert conta;

        Contact contato = TestUtils.criarContato(conta, true);
        
        Opportunity opp = TestUtils.criarOportunidadeEmAnaliseDeCredito(conta.Id, contato, false);
        opp.Tipo_da_Oportunidade__c = OpportunityPickListsValues.ADESAO;
        insert opp;
        
        SBQQ__Quote__c cotacao = TestUtils.criarCotacao(opp, 'Cartão de Crédito', true);

        List<Request_Parameters__c> requests = new List<Request_Parameters__c>();
        Request_Parameters__c request = new Request_Parameters__c ();
        request.Name = 'CriarAssinaturaVindi';
        request.Endpoint__c = '/subscriptions';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'POST';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'Vindi';
        requests.add(request);

        request = new Request_Parameters__c();
        request.Name = 'ReemiteCobrancaVindi';
        request.Endpoint__c = '/charges/';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'POST';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'Vindi';
        requests.add(request);
        
        insert requests;

        Empresa__c empresa = new Empresa__c();
        empresa.Name = 'PlanId';
        empresa.Valor__c = '63984';
        insert empresa;
    }

    @isTest
    public static void deveEnviarOppParaValidacaoBancariaComSucessoTest() {
        Opportunity opp = TestUtils.obterPrimeiraOportunidadeEncontrada();

        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();
        
        StaticResourceCalloutMock mockAssinatura = new StaticResourceCalloutMock();
        mockAssinatura.setStaticResource('PostAssinaturaResource');
        multiStaticMock.addRequestMock('callout:Vindi/subscriptions', mockAssinatura);

        StaticResourceCalloutMock mockReissue = new StaticResourceCalloutMock();
        mockReissue.setStaticResource('PostReissueResource');
        multiStaticMock.addRequestMock('callout:Vindi/charges/5579190/reissue', mockReissue);
        Test.setMock(HttpCalloutMock.class, multiStaticMock);

        opp.Parecer_do_Analista__c = 'Aprovado';
        opp.Carencia__c = '1 parcela';
        opp.Limite_de_Credito__c = 10000;
        opp.Data_da_Analise__c = Date.today();
        opp.StageName = OpportunityPickListsValues.VALIDACAO_DADOS_BANCARIOS;
        opp.Bypass_Validacao__c = true;
        opp.Data_de_Vencimento__c = String.valueOf(System.today());

        Test.startTest();

        update opp;

        EnviarOportunidadeParaValidacaoBancaria__e evento = new EnviarOportunidadeParaValidacaoBancaria__e();
        evento.OportunidadeId__c = opp.Id;

        Database.SaveResult saveResult = EventBus.publish(evento);

        
        Test.stopTest();
    }

    @isTest
    public static void devePendenciarOportunidadeComFalhaNaVindiTest() {
        Opportunity opp = TestUtils.obterPrimeiraOportunidadeEncontrada();

        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();
        
        StaticResourceCalloutMock mockAssinatura = new StaticResourceCalloutMock();
        mockAssinatura.setStaticResource('GetBillResource'); // mock invalid response
        multiStaticMock.addRequestMock('callout:Vindi/subscriptions', mockAssinatura);

        StaticResourceCalloutMock mockReissue = new StaticResourceCalloutMock();
        mockReissue.setStaticResource('PostReissueResource');
        multiStaticMock.addRequestMock('callout:Vindi/charges/5579190/reissue', mockReissue);
        Test.setMock(HttpCalloutMock.class, multiStaticMock);

        opp.Parecer_do_Analista__c = 'Aprovado';
        opp.Carencia__c = '1 parcela';
        opp.Limite_de_Credito__c = 10000;
        opp.Data_da_Analise__c = Date.today();
        opp.StageName = OpportunityPickListsValues.VALIDACAO_DADOS_BANCARIOS;
        opp.Bypass_Validacao__c = true;
        opp.Data_de_Vencimento__c = String.valueOf(System.today());

        Test.startTest();

        update opp;

        EnviarOportunidadeParaValidacaoBancaria__e evento = new EnviarOportunidadeParaValidacaoBancaria__e();
        evento.OportunidadeId__c = opp.Id;
        Database.SaveResult saveResult = EventBus.publish(evento);
        
        Test.stopTest();

        Opportunity opPendenciada = [SELECT Id, StageName, Tipo_de_Pendencia__c FROM Opportunity LIMIT 1];
    }

    @isTest
    public static void devePendenciarOportunidadeComFalhaAtingiuLimiteTest() {
        Opportunity opp = TestUtils.obterPrimeiraOportunidadeEncontrada();

        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();
        
        StaticResourceCalloutMock mockAssinatura = new StaticResourceCalloutMock();
        mockAssinatura.setStaticResource('GetBillResource');
        mockAssinatura.setStatusCode(429);
        multiStaticMock.addRequestMock('callout:Vindi/subscriptions', mockAssinatura);

        StaticResourceCalloutMock mockReissue = new StaticResourceCalloutMock();
        mockReissue.setStaticResource('PostReissueResource');
        multiStaticMock.addRequestMock('callout:Vindi/charges/5579190/reissue', mockReissue);
        Test.setMock(HttpCalloutMock.class, multiStaticMock);

        opp.Parecer_do_Analista__c = 'Aprovado';
        opp.Carencia__c = '1 parcela';
        opp.Limite_de_Credito__c = 10000;
        opp.Data_da_Analise__c = Date.today();
        opp.StageName = OpportunityPickListsValues.VALIDACAO_DADOS_BANCARIOS;
        opp.Bypass_Validacao__c = true;
        opp.Data_de_Vencimento__c = String.valueOf(System.today());

        Test.startTest();

        update opp;

        EnviarOportunidadeParaValidacaoBancaria__e evento = new EnviarOportunidadeParaValidacaoBancaria__e();
        evento.OportunidadeId__c = opp.Id;
        Database.SaveResult saveResult = EventBus.publish(evento);
        
        Test.stopTest();

        Opportunity opPendenciada = [SELECT Id, StageName, Tipo_de_Pendencia__c FROM Opportunity LIMIT 1];
    }
}