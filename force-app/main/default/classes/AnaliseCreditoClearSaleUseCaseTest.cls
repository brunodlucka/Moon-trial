@isTest
public class AnaliseCreditoClearSaleUseCaseTest {
    
    @TestSetup static void criarDados() {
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

    @isTest static void atualizaOportunidadeDadosClearSaleSucesso() {

        Test.startTest();
        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('PostClearSale');
        Test.setMock(HttpCalloutMock.class, mock);
                
        Opportunity op = [SELECT 
                        Id, 
                        StageName
                        FROM Opportunity LIMIT 1];

        AnaliseCreditoClearSaleUseCase.IntegradorOportunidadeClearSale integrador = new AnaliseCreditoClearSaleUseCase.IntegradorOportunidadeClearSale(op.Id);
        integrador.iniciar();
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

    @isTest 
    static void atualizarOportunidadeAtualComConsultaExistenteTest(){
        Opportunity op = [SELECT Id,Tipo_da_Oportunidade__c, Origem_da_Oportunidade__c, StageName FROM Opportunity LIMIT 1];
        Account conta = [SELECT Id FROM Account LIMIT 1];
        Contact contato = [SELECT Id FROM Contact LIMIT 1];
        Opportunity opp = TestUtils.criarOportunidade(conta, contato, OpportunityPickListsValues.CARTAO_CREDITO, false);

        opp.ClearSale_Potencial_de_Consumo__c = 'g';
        opp.ClearSale_Engajamento_Digital__c  = true;
        opp.ClearSale_DataDaConsulta__c       = System.today();
        opp.ClearSale_Relacionados__c         = 1;
        opp.ClearSale_Score_Geral__c          = 2;
        opp.ClearSale_Dispositivo__c          = 3;
        opp.ClearSale_Demografia__c           = 4;
        opp.ClearSale_Localidade__c           = 5;
        opp.ClearSale_Pagamento__c            = 6;
        opp.ClearSale_Compra__c               = 7;

        test.startTest();
            AnaliseCreditoClearSaleUseCase useCase = new AnaliseCreditoClearSaleUseCase(null);
            useCase.atualizarOportunidadeAtualComConsultaExistente(op,opp);
        test.stopTest();

        Opportunity oportunidadeAtualizada = [SELECT 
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
                                                FROM Opportunity 
                                                WHERE Id =: op.Id];

        Assert.isNotNull(oportunidadeAtualizada.ClearSale_Score_Geral__c);
        Assert.isNotNull(oportunidadeAtualizada.ClearSale_Engajamento_Digital__c);
        Assert.isNotNull(oportunidadeAtualizada.ClearSale_Potencial_de_Consumo__c);
        Assert.isNotNull(oportunidadeAtualizada.ClearSale_Compra__c);
        Assert.isNotNull(oportunidadeAtualizada.ClearSale_Pagamento__c);
        Assert.isNotNull(oportunidadeAtualizada.ClearSale_Relacionados__c);
        Assert.isNotNull(oportunidadeAtualizada.ClearSale_Dispositivo__c);
        Assert.isNotNull(oportunidadeAtualizada.ClearSale_Demografia__c);
        Assert.isNotNull(oportunidadeAtualizada.ClearSale_Localidade__c);
    }

}