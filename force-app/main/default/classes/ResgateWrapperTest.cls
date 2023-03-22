@isTest
public class ResgateWrapperTest {
    
    @TestSetup
    public static void criarDados(){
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
        reserva.Legado__c = true;
        insert reserva;
    }

    @isTest
    public static void encapsularReserva() {
        Resgate__c reserva = TestUtils.obterPrimeiraReservaEncontrada();

        ResgateWrapper reservaEncapsulada = new ResgateWrapper(reserva);

        System.assertEquals(reserva.Id, reservaEncapsulada.obterIdDoResgate(), 'O id do resgate deveria ser esse');
        System.assertEquals('RES051103-1059', reservaEncapsulada.obterNumeroDaReserva(), 'O numero da reserva deveria ser RES051103-1059');
        System.assertEquals('Hotel Cert 1054', reservaEncapsulada.obterNomeDoHotel(), 'O nome do hotel deveria ser Hotel Cert 1054');
        System.assertEquals('Rua 1', reservaEncapsulada.obterEnderecoDoHotel(), 'O endereço do hotel deveria ser Rua 1');
        System.assertEquals('Sao Paulo', reservaEncapsulada.obterCidadeDoHotel(), 'A cidade do hotel deveria ser Sao Paulo');
        System.assertEquals('Sao Paulo', reservaEncapsulada.obterEstadoDoHotel(), 'O estado do hotel deveria ser Sao Paulo');
        System.assertEquals(Datetime.newInstance(2022, 08, 20, 14, 0, 0), reservaEncapsulada.obterDataHoraDeCheckIn(), 'A data de checkin deveria ser 20/08/2022');
        System.assertEquals('20/08/2022', reservaEncapsulada.obterDataDeCheckIn(), 'A data de checkin deveria ser 20/08/2022');
        System.assertEquals('23/08/2022', reservaEncapsulada.obterDataDeCheckOut(), 'A data de checkout deveria ser 23/08/2022');
        System.assertEquals(Datetime.newInstance(2022, 08, 23, 12, 0, 0), reservaEncapsulada.obterDataHoraDeCheckOut(), 'A data de checkin deveria ser 20/08/2022');
        System.assertEquals('14:00', reservaEncapsulada.obterHoraDeCheckIn(), 'A hora de checkin deveria ser 14:00');
        System.assertEquals('12:00', reservaEncapsulada.obterHoraDeCheckOut(), 'A hora de checkout deveria ser 12:00');
        System.assertEquals(reserva.Conta__c, reservaEncapsulada.obterIdDaConta(), 'O id da conta deveria ser esse');
        System.assertEquals('Test Account', reservaEncapsulada.obterNomeDaConta(), 'O nome da conta deveria ser Test Account');
        System.assertEquals('Test', reservaEncapsulada.obterPrimeiroNomeDaConta(), 'O primeiro nome da conta deveria ser Test');
        System.assertEquals('email@test.com', reservaEncapsulada.obterEmailDaConta(), 'O email da conta deveria ser email@test.com');
        System.assertEquals(Date.newInstance(2022, 08, 19), reservaEncapsulada.obterDataDeCancelamentoGratis(), 'A data de cancelamento grátis deveria ser 19/08/2022');
        System.assertEquals(1054, reservaEncapsulada.obterCodigoDoHotel(), 'O código do hotel deveria ser 1054');
        System.assertEquals(true, reservaEncapsulada.obterLegado(), 'Deveria ser uma reserva do legado');
        System.assertEquals(true, reservaEncapsulada.verificarDataAtualDataCancelamento(), 'A data atual deveria ser maior que a data de cancelamento grátis');
        System.assertEquals(ResgatePickListsValues.CONFIRMADO, reservaEncapsulada.obterStatusDaReserva(),'O status deveria ser Confirmado');
        System.assertEquals('confirmada', reservaEncapsulada.obterStatusDaReservaParaEnvioDeEmail(), 'O status para envio de email deveria ser confirmada');
    }
}