@isTest
public class DeletaClienteVindiUseCaseTest {
    
    @TestSetup static void criarDados() {
        TriggerFlow__c checkBoxTrigger = new TriggerFlow__c();
        checkBoxTrigger.Oportunidade_Trigger__c = true;
        insert checkBoxTrigger;
        
        Account conta = TestUtils.criarConta(true);
        
        Contact contato = TestUtils.criarContato(conta, true);
        Opportunity oportunidade = TestUtils.criarOportunidade(conta, contato,OpportunityPickListsValues.DEBITO_CONTA, true);
        
		
		Request_Parameters__c request2 = new Request_Parameters__c ();
        request2.Name = 'AtualizaClienteVindi';
        request2.Endpoint__c = '/customers';
        request2.Content_Type__c = 'Application/json';
        request2.Method__c = 'PUT';
        request2.TimeOut__c = 20000;
        request2.Named_Credential__c = 'Vindi';
        insert request2;

        Request_Parameters__c request3 = new Request_Parameters__c ();
        request3.Name = 'DeletarClienteVindi';
        request3.Endpoint__c = '/customers';
        request3.Content_Type__c = 'Application/json';
        request3.Method__c = 'DELETE';
        request3.TimeOut__c = 20000;
        request3.Named_Credential__c = 'Vindi';
        insert request3;
    }
    
    @isTest static void deletaClienteSucesso() {
        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('PutCustomerResource');
        Test.setMock(HttpCalloutMock.class, mock);
        
        Account conta = [SELECT ID FROM Account LIMIT 1];
        conta = new AccountRepository().obterPorId(conta.Id);
		conta.Id_Vindi__c = '12345';
        conta.Type = 'Prospect';
        update conta;
        
        Opportunity op = [SELECT 
                        Id, 
                        StageName,
                        AccountId,
                        Forma_de_Pagamento__c,
                        Em_Analise_de_Credito__c,
                        Bypass_Validacao__c,
                        Motivo_do_Insucesso__c,
                        Data_de_Vencimento__c,
                        IdVindiPerfilPagamento__c,
                        SBQQ__PrimaryQuote__c,
                        Parecer_do_Analista__c,
                        Limite_de_Credito__c,
                        Data_da_Analise__c,
                        IdVindiFatura__c
                        FROM Opportunity LIMIT 1];
        Test.startTest();
        op.Bypass_Validacao__c = true;
        op.AccountId = conta.Id;
        op.Motivo_do_Insucesso__c = 'Achou caro';
        op.StageName = 'Fechado Perdido';
        update op;
        Test.stopTest();
        
        List<Account> listaConta = [SELECT ID FROM Account WHERE Type = 'Prospect'];
        System.assertEquals(1,listaConta.size());
    }
    
    @isTest static void deletaClienteSucesso_FAIL() {
        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('PutCustomerResource');
        Test.setMock(HttpCalloutMock.class, mock);
        
        Account conta = [SELECT ID FROM Account LIMIT 1];
        conta = new AccountRepository().obterPorId(conta.Id);
		conta.Id_Vindi__c = '12345';
        conta.Type = 'Cliente';
        update conta;
        
        Opportunity op = [SELECT 
                        Id, 
                        StageName,
                        AccountId,
                        Forma_de_Pagamento__c,
                        Em_Analise_de_Credito__c,
                        Bypass_Validacao__c,
                        Motivo_do_Insucesso__c,
                        Data_de_Vencimento__c,
                        IdVindiPerfilPagamento__c,
                        SBQQ__PrimaryQuote__c,
                        Parecer_do_Analista__c,
                        Limite_de_Credito__c,
                        Data_da_Analise__c,
                        IdVindiFatura__c
                        FROM Opportunity LIMIT 1];
        Test.startTest();
        op.Bypass_Validacao__c = true;
        op.AccountId = conta.Id;
        op.Motivo_do_Insucesso__c = 'Achou caro';
        op.StageName = 'Fechado Perdido';
        update op;
        Test.stopTest();
        
        List<Account> listaConta = [SELECT ID FROM Account WHERE Type = 'Cliente'];
        System.assertEquals(1,listaConta.size());
    }

    @isTest static void exClienteDeletadoNaVindiNaoPodeTerTipoDaContaAlteradoParaProspect(){
        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('DeleteCustomerResource');
        Test.setMock(HttpCalloutMock.class, mock);
        
        Account conta = [SELECT ID, Type, Id_Vindi__c FROM Account LIMIT 1];
		conta.Id_Vindi__c = '12345';
        conta.Type = 'Ex-Cliente';
        update conta;
        
        Opportunity op = [SELECT 
                        Id, 
                        StageName,
                        AccountId,
                        Bypass_Validacao__c,
                        Motivo_do_Insucesso__c
                        FROM Opportunity LIMIT 1];

        conta = [SELECT ID, Type, Id_Vindi__c FROM Account LIMIT 1];

        Test.startTest();
        op.Bypass_Validacao__c = true;
        op.AccountId = conta.Id;
        op.Motivo_do_Insucesso__c = 'Achou caro';
        op.StageName = 'Fechado Perdido';
        update op;
        Test.stopTest();
        
        List<Account> listaConta = [SELECT ID, Type, Id_Vindi__c FROM Account];
        System.assertEquals('Ex-Cliente', listaConta[0].Type);
    }
    
   @isTest static void deletaClienteCatch() {
        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('CustomerResourceBadRequest');
        Test.setMock(HttpCalloutMock.class, mock);
       	Request_Parameters__c reqPar = [SELECT ID, Name FROM Request_Parameters__c WHERE Name = 'DeletarClienteVindi']; 
        delete reqPar;
        Account conta = [SELECT ID FROM Account LIMIT 1];
        Opportunity op = [SELECT 
                        Id, 
                        StageName,
                        AccountId,
                        Forma_de_Pagamento__c,
                        Em_Analise_de_Credito__c,
                        Bypass_Validacao__c,
                        Motivo_do_Insucesso__c,
                        Data_de_Vencimento__c 
                        FROM Opportunity LIMIT 1];
        
        op.Motivo_do_Insucesso__c = 'Achou caro';
        op.StageName = 'Fechado Perdido';
       
        Test.startTest();
        update op;
        Test.stopTest();
    }

}