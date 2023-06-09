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

        String caseJSON = '{"LastModifiedDate":"2023-06-01T17:54:26.000+0000"}'; 
        
        Case caso = (Case) JSON.deserialize(caseJSON, Case.class );
        caso.AccountId = conta.Id;
        caso.ContactId = contato.Id;
        caso.Status = 'Novo';
        caso.Assunto__c = assunto.Id;
        caso.Tipo_de_atendimento__c = 'Ativo';
        caso.Protocolo__c = protocol.Id;
        insert caso;

        Test.startTest();
        Database.executeBatch(new FinalizacaoAutomaticaCaseScheduler(), 5000);
        Test.stopTest();

        Case casoAtualizado = [SELECT Status, CreatedDate, LastModifiedDate FROM Case where Id =: caso.Id];
        System.assertEquals(CasePickListsValues.NOVO, casoAtualizado.Status, 'O caso teve seu status alterado erroneamente pelo job de finalização de casos por inatividade: FinalizacaoAutomaticaCaseScheduler');

    }

    
    @isTest static void deveFinalizarCasoInativo() {

        Account conta = TestUtils.criarConta(true);
        Contact contato = TestUtils.criarContato(conta, true);
        Entitlement direito = TestUtils.criarDireito(true, conta);

        Administracao_de_Assuntos__c assunto = TestUtils.criarAssunto(true, direito, CasePickListsValues.ASSUNTO_ADICAO_DIARIAS, CasePickListsValues.PRIMEIRO_NIVEL);
        

        Protocolo__c protocol = new Protocolo__c();
        protocol.Conta__c = conta.Id;
        insert protocol;

        String caseJSON = '{"LastModifiedDate":"2023-06-01T17:54:26.000+0000"}'; 
        
        Case caso = (Case) JSON.deserialize(caseJSON, Case.class );
        caso.AccountId = conta.Id;
        caso.ContactId = contato.Id;
        caso.Status = 'Novo';
        caso.Assunto__c = assunto.Id;
        caso.Categoria__c = 'Automático';
        caso.Categoria__c = 'Elogio';
        caso.Origin = 'Email';
        caso.Tipo_de_atendimento__c = 'Ativo';
        caso.Protocolo__c = protocol.Id;
        insert caso;
        
        Test.startTest();
        Database.executeBatch(new FinalizacaoAutomaticaCaseScheduler(), 5000);
        Test.stopTest();

        Case casoAtualizado = [SELECT Status FROM Case where Id =: caso.Id];
        System.assertEquals(CasePickListsValues.FINALIZADO, casoAtualizado.Status, 'O caso teve seu status alterado erroneamente pelo job de finalização de casos por inatividade: FinalizacaoAutomaticaCaseScheduler');

    }

}