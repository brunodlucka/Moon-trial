@isTest
public class PerderOportunidadePendenteUseCaseTest {
    @TestSetup
    static void makeData() {
        Account conta = TestUtils.criarConta(true);
        Opportunity opp = TestUtils.criarOportunidade(conta, 'Cartão de Crédito', true);

        Request_Parameters__c request4 = new Request_Parameters__c ();
        request4.Name = 'DeletarClienteVindi';
        request4.Endpoint__c = '/customers';
        request4.Content_Type__c = 'Application/json';
        request4.Method__c = 'DELETE';
        request4.TimeOut__c = 20000;
        request4.Named_Credential__c = 'Vindi';
        insert request4;

        Empresa__c param = new Empresa__c();
        param.Name = 'DiasOportunidadePendente';
        param.Valor__c = '0';
        insert param;
    }

    @isTest
    public static void devePerderOportunidadeComSucessoTest() {
        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('PutCustomerResource');
        Test.setMock(HttpCalloutMock.class, mock);
        
        Opportunity opp = TestUtils.obterPrimeiraOportunidadeEncontrada();

        Test.startTest();
        System.enqueueJob(new PerderOportunidadePendenteUseCase(opp));
        Test.stopTest();

        Opportunity oppInativada = [SELECT Id, StageName FROM Opportunity LIMIT 1];

        Assert.isTrue(oppInativada.StageName == OpportunityPickListsValues.FECHADOPERDIDO);
    }
}