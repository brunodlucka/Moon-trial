@isTest
public class EmailDeVoucherDeReservaBotControllerTest {

    @TestSetup
    public static void criarDados() {
        Account conta = TestUtils.criarConta(true);
        Contact contato = TestUtils.criarContato(conta, true);

        Entitlement direito = TestUtils.criarDireito(true, conta);
        Administracao_de_Assuntos__c assunto = TestUtils.criarAssunto(true, direito);
        Case caso = TestUtils.criarCaso(true, conta, contato, assunto);

        Administracao_Hotelaria__c admHotelariaCidade = TestUtils.criarAdministracaoDeHotelaria(false);
        admHotelariaCidade.RecordTypeId = AdministracaoHotelariaTipoDeRegistro.CIDADES;
        insert admHotelariaCidade;

        Administracao_Hotelaria__c admHotelariaHotel = TestUtils.criarHotel(true, admHotelariaCidade);

        Resgate__c reserva = TestUtils.criarReserva(true, conta, caso, admHotelariaHotel);
    }

    @isTest
    public static void deveEnviarEmailTest() {
        Resgate__c reserva = TestUtils.obterPrimeiraReservaEncontrada();

        Test.startTest();
        List<Boolean> enviadoComSucesso = EmailDeVoucherDeReservaBotController.executar(new List<Resgate__c>{reserva});
        Integer quantidadeDeEmailsEnviados = Limits.getEmailInvocations();
        Test.stopTest();

        System.assert(enviadoComSucesso.get(0), 'Deveria ter enviado o email com sucesso');
        System.assertEquals(1, quantidadeDeEmailsEnviados, 'Deveria ter enviado somente um email');
    }

    @isTest
    public static void contaInexistenteNaoDeveEnviarEmailTest() {
        Resgate__c reserva = TestUtils.obterPrimeiraReservaEncontrada();
        delete reserva;

        Case caso = TestUtils.obterPrimeiroCasoEncontrado();
        delete caso;

        Protocolo__c protocolo = [SELECT Id FROM Protocolo__c];
        delete protocolo;

        Entitlement direito = [SELECT Id FROM Entitlement];
        delete direito;

        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        delete conta;

        Test.startTest();
        List<Boolean> enviadoComSucesso = EmailDeVoucherDeReservaBotController.executar(new List<Resgate__c>{reserva});
        Integer quantidadeDeEmailsEnviados = Limits.getEmailInvocations();
        Test.stopTest();

        Log__c log = [SELECT Id, Name, Tipo__c, Excecao__c FROM Log__c WHERE Tipo__c =: LogTipo.EXCECAO LIMIT 1];

        System.assert(!enviadoComSucesso.get(0), 'NÃO deveria ter enviado o email com sucesso');
        System.assertEquals(0, quantidadeDeEmailsEnviados, 'NÃO Deveria ter enviado nenhum email');
        System.assert(log != null, 'Deveria existir um log de exceção');
    }
}