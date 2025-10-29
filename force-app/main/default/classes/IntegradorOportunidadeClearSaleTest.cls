@isTest
public class IntegradorOportunidadeClearSaleTest {

    @TestSetup
    static void makeData() {

        TriggerFlow__c checkBoxTrigger = new TriggerFlow__c();
        checkBoxTrigger.Oportunidade_Trigger__c = true;
        insert checkBoxTrigger;
        
        Account conta = TestUtils.criarConta(true);
        Contact contato = TestUtils.criarContato(conta, true);
        Opportunity opp = TestUtils.criarOportunidade(conta, contato, OpportunityPickListsValues.CARTAO_CREDITO, true);
        
        		
		Request_Parameters__c request1 = new Request_Parameters__c ();
        request1.Name = 'PostAuthenticationClearSaleAPI';
        request1.Endpoint__c = '/fake';
        request1.Content_Type__c = 'Application/json';
        request1.Method__c = 'POST';
        request1.TimeOut__c = 20000;
        request1.Client_ID__c = 'id';
        request1.Client_Secret__c = 'secret';
        request1.Username__c = 'username';
        request1.Password__c = 'password';
        insert request1;

        Request_Parameters__c request2 = new Request_Parameters__c ();
        request2.Name = 'PostConsultaClearSaleAPI';
        request2.Endpoint__c = '/fake';
        request2.Content_Type__c = 'Application/json';
        request2.Method__c = 'POST';
        request2.TimeOut__c = 20000;
        request2.Client_ID__c = 'id';
        request2.Client_Secret__c = 'secret';
        request2.Username__c = 'username';
        request2.Password__c = 'password';
        insert request2;
    }

    @isTest
    static void atualizaOportunidadeDadosClearSaleSucesso() {

        Test.startTest();
        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('PostClearSale');
        Test.setMock(HttpCalloutMock.class, mock);
                
        Opportunity op = [SELECT 
                        Id, 
                        StageName,
                        ClearSale_Score_Geral__c,
                        ClearSale_DataDaConsulta__c,
                        CPF__c
                        FROM Opportunity LIMIT 1];

        System.enqueueJob(new IntegradorOportunidadeClearSale(op.Id));
        Test.stopTest();

        Opportunity opUpdated = [SELECT 
            Id, 
            StageName,
            ClearSale_Score_Geral__c,
            ClearSale_Engajamento_Digital__c,
            ClearSale_Potencial_de_Consumo__c,
            ClearSale_Compra__c,
            ClearSale_Pagamento__c,
            ClearSale_Relacionados__c,
            ClearSale_Dispositivo__c,
            ClearSale_Demografia__c,
            ClearSale_Localidade__c
            FROM Opportunity WHERE Id =: op.Id];

        Assert.isNotNull(opUpdated.ClearSale_Score_Geral__c);
        Assert.isNotNull(opUpdated.ClearSale_Engajamento_Digital__c);
        Assert.isNotNull(opUpdated.ClearSale_Potencial_de_Consumo__c);
        Assert.isNotNull(opUpdated.ClearSale_Compra__c);
        Assert.isNotNull(opUpdated.ClearSale_Pagamento__c);
        Assert.isNotNull(opUpdated.ClearSale_Relacionados__c);
        Assert.isNotNull(opUpdated.ClearSale_Dispositivo__c);
        Assert.isNotNull(opUpdated.ClearSale_Demografia__c);
        Assert.isNotNull(opUpdated.ClearSale_Localidade__c);
    }
}