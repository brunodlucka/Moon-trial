@isTest
public class EmailDeVoucherDeReservaTest {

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

        Resgate__c reserva = TestUtils.criarReserva(false, conta, caso, admHotelariaHotel);
        reserva.Status__c = ResgatePickListsValues.CONFIRMADO;
        insert reserva;
    }

    @isTest
    public static void deveEnviarEmailTest() {
        Resgate__c reserva = TestUtils.obterPrimeiraReservaEncontrada();

        EmailDeVoucherDeReserva emailVoucherReserva = new EmailDeVoucherDeReserva(new ResgateWrapper(reserva));

        String corpo = emailVoucherReserva.montarCorpo();
        System.debug('corpo >>> ' + corpo);

        Boolean contemPrimeiroNomeDaConta = corpo.contains(reserva.Conta__r.Name.substringBefore(' '));

        Boolean contemTexto = corpo.contains('A reserva <b>RES051103-1059</b> no <b>Hotel Cert 1054</b> em Sao Paulo/Sao Paulo está <b>confirmada</b> no período de');

        Boolean contemDatas = corpo.contains('<b>20/08/2022 a 23/08/2022</b>');

        Boolean enviadoComSucesso = emailVoucherReserva.enviar();

        System.assert(contemPrimeiroNomeDaConta, 'Deveria conter o primeiro nome da conta');
        System.assert(contemTexto, 'Deveria conter o texto descrito');
        System.assert(contemDatas, 'Deveria conter as datas de checkin e checkout');
        System.assert(enviadoComSucesso, 'Deveria ter enviado o email com sucesso');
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

        EmailDeVoucherDeReserva emailVoucherReserva = new EmailDeVoucherDeReserva(new ResgateWrapper(reserva));
        Boolean enviadoComSucesso = emailVoucherReserva.enviar();

        Log__c log = [SELECT Id, Name, Tipo__c, Excecao__c FROM Log__c WHERE Tipo__c =: LogTipo.EXCECAO LIMIT 1];

        System.assert(!enviadoComSucesso, 'NÃO deveria ter enviado o email com sucesso');
        System.assert(log != null, 'Deveria existir um log de exceção');
    }
}