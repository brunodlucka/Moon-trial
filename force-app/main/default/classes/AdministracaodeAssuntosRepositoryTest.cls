@isTest
public class AdministracaodeAssuntosRepositoryTest {
    public static final String TIPO_WEBHOOK = 'charge_rejected';
    public static final String TIPO_WEBHOOK_INEXISTENTE = 'inexistente';
    public static final String ID_EXTERNO = 'AS-0084';
	
    @TestSetup
    static void criarDados() {
        Account conta = TestUtils.criarConta(true);
        Entitlement direito = TestUtils.criarDireito(true, conta);
        Administracao_de_Assuntos__c assunto = new Administracao_de_Assuntos__c();
        assunto.Ativo__c = true;
        assunto.Direito__c = direito.Id;
        assunto.Name = 'Cobrança Manual';
        assunto.Tipo_do_Webhook__c = 'charge_rejected';
        assunto.Segmentacao_URA__c = 'Cobrança';
        assunto.Status_inicial__c = 'Novo';
        assunto.Id_externo__c = 'AS-0084';
        insert assunto;
    }
    
    @isTest
    static void obterPorTipoDoWebhook() {
        
        Administracao_de_Assuntos__c assuntoID = [SELECT ID FROM Administracao_de_Assuntos__c];
        Test.startTest();
        Administracao_de_Assuntos__c assunto = new AdministracaodeAssuntosRepository().obterPor(TIPO_WEBHOOK);
        Test.stopTest();
        
        System.assert(assunto != null);
    }
    
    @isTest
    static void obterPorTipoDoWebhook_FAIL() {

        Test.startTest();
        Administracao_de_Assuntos__c assunto = new AdministracaodeAssuntosRepository().obterPor(TIPO_WEBHOOK_INEXISTENTE);
        Test.stopTest();

        System.assert(assunto == null);
    }
    
    @isTest
    static void obterPorIdExterno(){
        Administracao_de_Assuntos__c assuntoID = [SELECT ID FROM Administracao_de_Assuntos__c];
        Test.startTest();
        Administracao_de_Assuntos__c assunto = new AdministracaodeAssuntosRepository().obterPorIdExterno(ID_EXTERNO);
        Test.stopTest();
        
        System.assert(assunto != null);
    }
}