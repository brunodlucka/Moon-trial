@isTest
public class PreAnaliseDeCreditoUseCaseTest {
    
    @TestSetup
    static void makeData() {
        
        FaturaVindiCalloutBuilderTest.setupMockInitializer();

        TriggerFlow__c triggerFlow = new TriggerFlow__c();
        triggerFlow.Oportunidade_Trigger__c = true;
        insert triggerFlow;        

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
    static void devePassarPorValidacaoDeAdimplenciaTest() {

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

        Account conta = TestUtils.criarConta(true);
        Contact contato = TestUtils.criarContato(conta, true);

        Opportunity oportunidade = TestUtils.criarOportunidade(conta, contato, OpportunityPickListsValues.CARTAO_CREDITO, false);
        oportunidade.Tipo_da_Oportunidade__c = OpportunityPickListsValues.REATIVACAO;
        oportunidade.CPF__c = '40048847054';
        insert oportunidade;       
        
        Test.stopTest();

        oportunidade = [SELECT Id, StageName FROM Opportunity WHERE Id =: oportunidade.Id];

        Assert.areEqual(OpportunityPickListsValues.FECHADOPERDIDO, oportunidade.StageName);
    }
}