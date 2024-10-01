@isTest
public class ResgateTriggerHandlerTest {
    @TestSetup
    static void makeData(){
        Account conta = TestUtils.criarConta(true);
        Contact contato = TestUtils.criarContato(conta, true);
        Entitlement direito = TestUtils.criarDireito(true, conta);
        Administracao_de_Assuntos__c assunto = TestUtils.criarAssunto(true, direito);
        Case caso = TestUtils.criarCaso(true, conta, contato, assunto);

        TriggerFlow__c resgateTrigger = new TriggerFlow__c();
        resgateTrigger.Resgate_Trigger__c = true;
        insert resgateTrigger;
    }

    @isTest 
    static void handlerTest(){

        Account conta = [SELECT Id FROM Account LIMIT 1];
        Case caso = [SELECT Id FROM Case LIMIT 1];

        Account novaConta = TestUtils.criarConta(false, 'emailnovo@test.com');
        novaConta.Numero_do_Documento_1__c = '00000000000';
        insert novaConta;

        Test.startTest();
            Resgate__c resgate = TestUtils.criarResgate(true, conta, caso);
            resgate.Conta__c = novaConta.Id;
            update resgate;
        Test.stopTest();
    }
}