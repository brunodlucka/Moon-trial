@isTest
public class ContadorDeCasosCobrancaUseCaseTest {
	@testSetup
    public static void consultarAdimplenciaVindi() {
        Account conta = TestUtils.criarConta(true);
        Contrato_Pai__c contratoPai = TestUtils.criarContratoPai(conta, true);
        Contact contato = TestUtils.criarContato(conta, true);

    }
    @isTest
    public static void contadorIncrementaEDecrementaComCasoTest() {
        TriggerFlow__c checkBoxTrigger = new TriggerFlow__c();
        checkBoxTrigger.Caso_Trigger__c = true;
        insert checkBoxTrigger;
        
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        Contact contato = TestUtils.obterPrimeiroContatoEncontrado();
        Entitlement direito = TestUtils.criarDireito(true, conta);
        Contrato_Pai__c contrato = TestUtils.obterPrimeiroContratoPaiEncontrado();
        contrato.Contador_de_casos_de_inadimplencia__c = 1;
        update contrato;
        Administracao_de_Assuntos__c assunto = TestUtils.criarAssunto(false, direito);
        assunto.Id_externo__c = 'AS-0083';
        insert assunto;        
        
        Test.startTest();
        Case caso = TestUtils.criarCaso(true, conta, contato, assunto);
        caso.Status = CasePickListsValues.FINALIZADO;
        update caso;
        Test.stopTest();
        
        Contrato_Pai__c contratoAtualizado = [Select Id, Contador_de_casos_de_inadimplencia__c FROM Contrato_Pai__c];
        
        System.assertEquals(1, contratoAtualizado.Contador_de_casos_de_inadimplencia__c);
    }
    
    @isTest
    public static void contadorIncrementaEDecrementaComCasoNuloTest() {
        TriggerFlow__c checkBoxTrigger = new TriggerFlow__c();
        checkBoxTrigger.Caso_Trigger__c = true;
        insert checkBoxTrigger;
        
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        Contact contato = TestUtils.obterPrimeiroContatoEncontrado();
        Entitlement direito = TestUtils.criarDireito(true, conta);
        Contrato_Pai__c contrato = TestUtils.obterPrimeiroContratoPaiEncontrado();
        contrato.Contador_de_casos_de_inadimplencia__c = null;
        update contrato;
        Administracao_de_Assuntos__c assunto = TestUtils.criarAssunto(false, direito);
        assunto.Id_externo__c = 'AS-0083';
        insert assunto;
		Case caso = TestUtils.criarCaso(true, conta, contato, assunto);        
        Test.startTest();  
        caso.Status = CasePickListsValues.FINALIZADO;
        update caso;
        Test.stopTest();
        
        Contrato_Pai__c contratoAtualizado = [Select Id, Contador_de_casos_de_inadimplencia__c FROM Contrato_Pai__c];
        
        System.assertEquals(0, contratoAtualizado.Contador_de_casos_de_inadimplencia__c);
    }
}