@isTest
public class DeletaClienteVindiUseCaseTest {
    
    @TestSetup 
    static void criarDados() {
        TriggerFlow__c checkBoxTrigger = new TriggerFlow__c();
        checkBoxTrigger.Oportunidade_Trigger__c = true;
        insert checkBoxTrigger;
        
        Account conta = TestUtils.criarConta(true);
        
        Contact contato = TestUtils.criarContato(conta, true);
        Opportunity oportunidade = TestUtils.criarOportunidade(conta, contato,OpportunityPickListsValues.DEBITO_CONTA, true);

        Request_Parameters__c request = new Request_Parameters__c();
        request.Name = 'DeletarClienteVindi';
        request.Endpoint__c = '/customers';
        request.Content_Type__c = 'application/json';
        request.Method__c = 'DELETE';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'Vindi';
        insert request;
    }
    
    @isTest 
    public static void deveDeletarClienteVindi() {
        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('PutCustomerResource');
        Test.setMock(HttpCalloutMock.class, mock);

        Opportunity op = TestUtils.obterPrimeiraOportunidadeEncontrada();
        
        Test.startTest();
        op.Bypass_Validacao__c = true;
        op.Motivo_do_Insucesso__c = 'Achou caro';
        op.StageName = OpportunityPickListsValues.FECHADOPERDIDO;
        update op;
        Test.stopTest();

        List<Log__c> logs = [SELECT Id FROM Log__c];
        Assert.isFalse(logs.isEmpty());
    }
}