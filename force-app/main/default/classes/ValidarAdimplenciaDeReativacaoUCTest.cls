@isTest
public class ValidarAdimplenciaDeReativacaoUCTest {

    @TestSetup
    static void makeData() {

        FaturaVindiCalloutBuilderTest.setupMockInitializer();

        Account conta = TestUtils.criarConta(false);
        conta.Id_Vindi__c = '1283328';
        conta.Name = 'Cliente Teste';
        insert conta;

        Opportunity oportunidade = TestUtils.criarOportunidade(conta, 'Cartão de Crédito', false);
        oportunidade.CPF__c = '40048847054';
        oportunidade.Tipo_da_Oportunidade__c = OpportunityPickListsValues.REATIVACAO;
        insert oportunidade;

        TriggerFlow__c tf = new TriggerFlow__c();
        tf.Oportunidade_Trigger__c = true;
        insert tf;

        Request_Parameters__c request = new Request_Parameters__c ();
        request.Name = 'ConsultaClienteVindi';
        request.Endpoint__c = '/customers';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'GET';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'Vindi';
        insert request;
    }

    @isTest
    static void perderOportunidadesPorInadimplenciaTest() {

        Test.startTest();

        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('GetCustomerResourceInadimplente');
        Test.setMock(HttpCalloutMock.class, mock);

        FaturaVindiCalloutBuilderTest.declare()
        .addBill(
            FaturaVindiCalloutBuilderTest.declareBillDataBuilder() 
            .hasStatus('pending')
            )
        .hasCustomerForAllBills(
            FaturaVindiCalloutBuilderTest.declareCustomerDataBuilder()
            .hasName('Cliente Teste')
            .hasId(1283328)
        )
        .configureHttpResouceMultiMock(mock);

        List<Opportunity> oportunidadeInadimplente = [SELECT Id, StageName, CPF__c, Bypass_Validacao__c FROM Opportunity LIMIT 1];
        List<Opportunity> oportunidadeParaAnaliseDeCredito = new List<Opportunity>();

        System.enqueueJob(new ValidarAdimplenciaDeReativacaoUseCase(oportunidadeInadimplente, oportunidadeParaAnaliseDeCredito));        

        Test.stopTest();

        Opportunity oportunidade = [SELECT Id, StageName FROM Opportunity WHERE Id =: oportunidadeInadimplente[0].Id];

        Assert.areEqual(OpportunityPickListsValues.FECHADOPERDIDO, oportunidade.StageName);
    }
}