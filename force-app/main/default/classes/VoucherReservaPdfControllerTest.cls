@isTest
public class VoucherReservaPdfControllerTest {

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

        Item_de_resgate__c quarto = TestUtils.criarQuartoDaReserva(true, reserva);

        List<Hospede__c> hospedes = new List<Hospede__c>();
        hospedes.add(TestUtils.criarHospedeDaReserva(false, reserva, quarto, 'José da Silva', HospedePickListsValues.ADULTO, null));
        hospedes.add(TestUtils.criarHospedeDaReserva(false, reserva, quarto, 'Maria da Silva', HospedePickListsValues.ADULTO, null));
        hospedes.add(TestUtils.criarHospedeDaReserva(false, reserva, quarto, 'Joãozinho da Silva', HospedePickListsValues.CRIANCA, 5));
        insert hospedes;
    }

    @isTest
    public static void gerarPdfDoVoucherTest() {
        PageReference pageRef = Page.VoucherReservaPdf;
        pageRef.setRedirect(true);
        pageRef.getParameters().put('reservaId', TestUtils.obterPrimeiraReservaEncontrada().Id);
        Test.setCurrentPage(pageRef);

        VoucherReservaPdfController controller = new VoucherReservaPdfController();

        System.assertEquals(true, controller.renderizar, 'Deveria renderizar');

        System.assertEquals('2 adulto(s) - 1 criança(s) - 1 quarto(s)', controller.txtQtdAdultosECriancasEQuartos, 'O texto deveria ser 1 adulto(s) - 1 criança(s) - 1 quarto(s)');

        System.assertEquals('RES051103-1059', controller.reserva.numero, 'O numero da reserva deveria ser RES051103-1059');
        System.assertEquals('Hotel Cert 1054', controller.reserva.nomeDoHotel, 'O nome do hotel deveria ser Hotel Cert 1054');
        System.assertEquals('Rua 1', controller.reserva.enderecoDoHotel, 'O endereço do hotel deveria ser Rua 1');
        System.assertEquals('Sao Paulo', controller.reserva.cidadeDoHotel, 'A cidade do hotel deveria ser Sao Paulo');
        System.assertEquals('Sao Paulo', controller.reserva.estadoDoHotel, 'O estado do hotel deveria ser Sao Paulo');
        System.assertEquals('20/08/2022', controller.reserva.dataDeCheckIn, 'A data de checkin deveria ser 20/08/2022');
        System.assertEquals('23/08/2022', controller.reserva.dataDeCheckOut, 'A data de checkout deveria ser 23/08/2022');
        System.assertEquals('14:00', controller.reserva.horaDeCheckIn, 'A hora de checkin deveria ser 14:00');
        System.assertEquals('12:00', controller.reserva.horaDeCheckOut, 'A hora de checkout deveria ser 12:00');
        System.assertEquals(2, controller.reserva.qtdAdultos, 'Deveria ter 2 adultos');
        System.assertEquals(1, controller.reserva.qtdCriancas, 'Deveria ter 1 criança');
        System.assertEquals(1, controller.reserva.qtdQuartos, 'Deveria ter 1 quarto');
        System.assert(!controller.reserva.quartos.isEmpty(), 'Deveria existir algum quarto na reserva');

        System.assertEquals('Quarto qualquer', controller.reserva.quartos[0].nome, 'O nome do quarto deveria ser: Quarto qualquer');
        System.assertEquals('Descrição do quarto qualquer', controller.reserva.quartos[0].descricao, 'A descrição do quarto deveria ser: Descrição do quarto qualquer');
        System.assertEquals('Cancelamento grátis até 7 dias', controller.reserva.quartos[0].politicaDeCancelamento, 'A política de cancelamento do quarto deveria ser: Cancelamento grátis até 7 dias');
        System.assertEquals('Café da manhã incluso', controller.reserva.quartos[0].regimeDeAlimentacao, 'O regime de alimentação do quarto deveria ser: Café da manhã incluso');
        System.assert(!controller.reserva.quartos[0].hospedes.isEmpty(), 'Deveria existir algum hospede no quarto');

        System.assertEquals('José da Silva', controller.reserva.quartos[0].hospedes[0].nome, 'O nome do hóspede deveria ser: José da Silva');
        System.assertEquals('Adulto', controller.reserva.quartos[0].hospedes[0].tipo, 'O tipo do hóspede deveria ser: Adulto');
        System.assertEquals(null, controller.reserva.quartos[0].hospedes[0].idade, 'A idade do hóspede deveria ser nula pois não é necessário afirmar idade de adulto');
        System.assertEquals(false, controller.reserva.quartos[0].hospedes[0].isCrianca, 'Deveria ser falso');

        System.assertEquals('Maria da Silva', controller.reserva.quartos[0].hospedes[1].nome, 'O nome do hóspede deveria ser: José da Silva');
        System.assertEquals('Adulto', controller.reserva.quartos[0].hospedes[1].tipo, 'O tipo do hóspede deveria ser: Adulto');
        System.assertEquals(null, controller.reserva.quartos[0].hospedes[1].idade, 'A idade do hóspede deveria ser nula pois não é necessário afirmar idade de adulto');
        System.assertEquals(false, controller.reserva.quartos[0].hospedes[1].isCrianca, 'Deveria ser falso');

        System.assertEquals('Joãozinho da Silva', controller.reserva.quartos[0].hospedes[2].nome, 'O nome do hóspede deveria ser: José da Silva');
        System.assertEquals('Criança', controller.reserva.quartos[0].hospedes[2].tipo, 'O tipo do hóspede deveria ser: Adulto');
        System.assertEquals(5, controller.reserva.quartos[0].hospedes[2].idade, 'A idade do hóspede deveria ser: 5');
        System.assertEquals(true, controller.reserva.quartos[0].hospedes[2].isCrianca, 'Deveria ser verdadeiro');
    }
}