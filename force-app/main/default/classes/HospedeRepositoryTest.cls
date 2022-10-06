@IsTest
public class HospedeRepositoryTest {
    @IsTest
    public static void deveInserirHospede () {
        Hospede__c hospede = new Hospede__c();

        HospedeRepository hospedeRepository = new HospedeRepository();

        Test.startTest();

        hospedeRepository.inserir(hospede);

        Test.stopTest();

        System.assertNotEquals(null, hospede.Id);
    }

    @IsTest
    public static void deveInserirHospedes () {
        List<Hospede__c> hospedes = new List<Hospede__c> {
            new Hospede__c(),
            new Hospede__c(),
            new Hospede__c()
        };

        HospedeRepository hospedeRepository = new HospedeRepository();

        Test.startTest();

        hospedeRepository.inserir(hospedes);

        Test.stopTest();

        for (Hospede__c hospede : hospedes) {
            System.assertNotEquals(null, hospede.Id);
        }
    }

    @isTest
    public static void obterHospedesPeloIdDoResgate() {
        criarDados();

        List<Hospede__c> hospedes = new HospedeRepository().obterPor(TestUtils.obterPrimeiraReservaEncontrada().Id);
        System.assertEquals(3, hospedes.size(), 'Deveria ter 3 hospedes na reserva');
    }

    @isTest
    public static void obterHospedesPelosIdsDosItens() {
        criarDados();

        List<Item_de_resgate__c> itens = [SELECT Id, Name, Resgate__c FROM Item_de_resgate__c];

        Set<Id> itensDeResgateIds = new Set<Id>();
        for(Item_de_resgate__c item : itens) {
            itensDeResgateIds.add(item.Id);
        }

        List<Hospede__c> hospedes = new HospedeRepository().obterPor(itensDeResgateIds);
        System.assertEquals(3, hospedes.size(), 'Deveria ter 3 hospedes na reserva, divididos em 2 quartos');
    }

    @isTest
    public static void obterHospedesPeloIdDoResgateENomesDosHospedes() {
        criarDados();

        List<String> nomes = new List<String>{'José da Silva'};

        List<Hospede__c> hospedes = new HospedeRepository().obterPor(TestUtils.obterPrimeiraReservaEncontrada().Id, nomes);
        System.assertEquals(1, hospedes.size(), 'Deveria ter 1 hospedes no retorno');
    }

    // método auxiliar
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
        Item_de_resgate__c quarto2 = TestUtils.criarQuartoDaReserva(true, reserva);

        List<Hospede__c> hospedes = new List<Hospede__c>();
        hospedes.add(TestUtils.criarHospedeDaReserva(false, reserva, quarto, 'José da Silva', HospedePickListsValues.ADULTO, null));
        hospedes.add(TestUtils.criarHospedeDaReserva(false, reserva, quarto2, 'Maria da Silva', HospedePickListsValues.ADULTO, null));
        hospedes.add(TestUtils.criarHospedeDaReserva(false, reserva, quarto2, 'Joãozinho da Silva', HospedePickListsValues.CRIANCA, 5));
        insert hospedes;
    }
}