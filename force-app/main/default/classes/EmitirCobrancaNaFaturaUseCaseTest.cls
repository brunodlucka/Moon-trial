@isTest
public class EmitirCobrancaNaFaturaUseCaseTest {
    @TestSetup
    static void makeData(){

        Account conta = TestUtils.criarConta(true);

        Request_Parameters__c request = new Request_Parameters__c();
        request.Name = 'EmitirCobrancaNaFatura';
        request.Endpoint__c = '/bills/{id}/charge';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'POST';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'Vindi';
        insert request;
    }

    @isTest
    public static void emitirCobrancaTest() {
        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('PostBillsResource');
        Test.setMock(HttpCalloutMock.class, mock);
        
        List<String> billIdsList = new List<String>{'12345'};
        Account conta = TestUtils.obterPrimeiraContaEncontrada();

        Test.startTest();
            Id jobId = System.enqueueJob(new EmitirCobrancaNaFaturaUseCase.EmitirCobrancaNaFaturaQueueable(billIdsList, conta.Id));
            new EmitirCobrancaNaFaturaUseCase().enfileirarIntegracao(billIdsList, conta.Id);
        Test.stopTest();
    }
}