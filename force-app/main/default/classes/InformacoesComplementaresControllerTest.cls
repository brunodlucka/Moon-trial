@isTest 
public class InformacoesComplementaresControllerTest {
    
    
    @testSetup static void setup(){
       
        Account acc = TestUtils.criarConta(false);
        acc.Limite_de_Credito__c = 300;
        insert acc;
        
        Product2 prod = TestUtils.criarProdutoBasicoDuplo();
        insert prod;
        
        Contrato_Pai__c pai = TestUtils.criarContratoPai(acc, true);
        Contract filho = TestUtils.criarContratoFilho(true, acc, pai, Test.getStandardPricebookId());
        
        SBQQ__Subscription__c assinatura = TestUtils.criarAssinatura(true, acc, prod, filho);
        
        Asset asset = TestUtils.criarAtivo(false, acc, prod, assinatura);
        asset.Data_Validade_Fim__c = Date.today();
        insert asset;
        
        Contact c = TestUtils.criarContato(acc, true);
        
        User u = new User(
            FirstName = 'TestFN',
            LastName = 'TestLN',
            Email = 'testsf@invalid.com',
            ProfileId = [SELECT id FROM Profile WHERE UserLicense.Name LIKE '%Community%' LIMIT 1].Id,
            Username = 'testsf@invalid.com',
            Title = 'TestTitle',
            Alias = 'TestA',
            TimeZoneSidKey = 'America/Sao_Paulo',
            LanguageLocaleKey = 'pt_BR',
            LocaleSidKey = 'pt_BR',
            EmailEncodingKey = 'UTF-8',
            ContactId = c.Id,
            isActive = true
        );
        insert u;
        
    }
    
    @isTest 
    static void informacoesComplementaresDesatualizadasTest(){
        User usuario = [SELECT id, Username FROM User WHERE Username = 'testsf@invalid.com'];
        Boolean desatualizado;
        Test.startTest();
        System.runAs(usuario){
            desatualizado = InformacoesComplementaresController.informacoesComplementaresDesatualizadas();
        }
        Test.stopTest();
        System.assert(!desatualizado);
    }
}