@IsTest
public class BatchDisparoEmailCancelamentGratuitoTest {

    @TestSetup
    static void setup() {

        Account conta = TestUtils.criarConta(true);
        Contact contato = TestUtils.criarContato(conta, true);
        Entitlement direito = TestUtils.criarDireito(true, conta);
        Administracao_de_Assuntos__c admAssunto = TestUtils.criarAssunto(true, direito);
        Case caso = TestUtils.criarCaso(true, conta, contato, admAssunto);

        Resgate__c resgate = TestUtils.criarResgate(false, conta, caso);
        resgate.recordTypeId = ResgateTipoDeRegistro.RESERVA;
        resgate.Status__c = ResgatePickListsValues.CONFIRMADO;
        resgate.Data_Cancelamento_Gratis__c = Date.today().addDays(2);
        insert resgate;

    }

    @IsTest
    static void testBatchDisparoEmail() {

        Test.startTest();
            BatchDisparoEmailCancelamentoGratuito batch = new BatchDisparoEmailCancelamentoGratuito();
            Database.executeBatch(batch, 1);
        Test.stopTest();
        Resgate__c resgate = [  SELECT Id, EmailCancelamentoGratisEnviado__c
                                FROM Resgate__c
                                LIMIT 1];

        System.assert(resgate.EmailCancelamentoGratisEnviado__c);
    }
}
