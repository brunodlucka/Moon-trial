@isTest
public class FinalizacaoAutomaticaCaseSchedulerTest {
    
    @isTest static void naoDeveFinalizarCasoDeCobrancaManual() {

        Account conta = TestUtils.criarConta(true);
        Contact contato = TestUtils.criarContato(conta, true);
        Entitlement direito = TestUtils.criarDireito(true, conta);

        Administracao_de_Assuntos__c assunto = TestUtils.criarAssunto(true, direito, CasePickListsValues.ASSUNTO_COBRANCA_MANUAL, CasePickListsValues.PRIMEIRO_NIVEL);
        
        Protocolo__c protocol = new Protocolo__c();
        protocol.Conta__c = conta.Id;
        insert protocol;
        
        Case caso = new Case();
        caso.AccountId = conta.Id;
        caso.ContactId = contato.Id;
        caso.Status = 'Novo';
        caso.Assunto__c = assunto.Id;
        caso.Tipo_de_atendimento__c = 'Ativo';
        caso.Protocolo__c = protocol.Id;
        insert caso;

        Test.startTest();
        Database.executeBatch(new FinalizacaoAutomaticaCaseScheduler(), 1);
        Test.stopTest();

        Case casoAtualizado = [SELECT Status FROM Case LIMIT 1];

        System.assertEquals(CasePickListsValues.NOVO, casoAtualizado.Status, 'O caso não pode ser atualizado pelo job');
    }

    
    @isTest static void deveFinalizarCasoInativo() {
        Test.loadData(Administracao_de_Assuntos__c.getSObjectType(), 'CSVAdmAssuntoMock');
        Test.loadData(Case.getSObjectType(), 'CSVCaseMock');
        
        Test.startTest();
        Database.executeBatch(new FinalizacaoAutomaticaCaseScheduler(), 1);
        Test.stopTest();

        Case casoAtualizado = [SELECT Status FROM Case LIMIT 1];
        System.assertEquals(CasePickListsValues.FINALIZADO, casoAtualizado.Status, 'O caso deve ser finalizado pelo job');
    }
}