@isTest
public class ItemDeResgateRepositoryTest {

    @TestSetup
    static void criarDados() {
        Account conta = TestUtils.criarConta(true);
        Contact contato = TestUtils.criarContato(conta, true);
        Entitlement direito = TestUtils.criarDireito(true, conta);
        Administracao_de_Assuntos__c assunto = TestUtils.criarAssunto(true, direito);
        Case caso = TestUtils.criarCaso(true, conta, contato, assunto);
    }

    @isTest
    public static void obterItensPeloIdDoResgate() {
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        Case caso = TestUtils.obterPrimeiroCasoEncontrado();

        Resgate__c resgate = TestUtils.criarResgate(true, conta, caso);
        Item_de_resgate__c item = TestUtils.criarItemDeResgate(true, resgate);

        Test.startTest();
        List<Item_de_resgate__c> itens = new ItemdeResgateRepository().obterPor(resgate.Id);
        Test.stopTest();

        System.assertEquals(1, itens.size(), 'Deveria existir um item de resgate');
    }
    
    @isTest
    public static void obterItensPorListaDeIdsResgate() {
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        Case caso = TestUtils.obterPrimeiroCasoEncontrado();

        Resgate__c resgate = TestUtils.criarResgate(true, conta, caso);
        Item_de_resgate__c item = TestUtils.criarItemDeResgate(true, resgate);
        
        List<String> IdsResgate = new List<String>{resgate.Id};

        Test.startTest();
        List<Item_de_resgate__c> itens = new ItemdeResgateRepository().obterPorResgates(IdsResgate);
        Test.stopTest();

        System.assertEquals(1, itens.size(), 'Deveria existir um item de resgate');
    }

    @isTest
    public static void obterQuartosPeloIdDaReserva() {
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        Case caso = TestUtils.obterPrimeiroCasoEncontrado();

        Administracao_Hotelaria__c admHotelariaCidade = TestUtils.criarAdministracaoDeHotelaria(false);
        admHotelariaCidade.RecordTypeId = AdministracaoHotelariaTipoDeRegistro.CIDADES;
        insert admHotelariaCidade;

        Administracao_Hotelaria__c admHotelariaHotel = TestUtils.criarHotel(true, admHotelariaCidade);
        Resgate__c reserva = TestUtils.criarReserva(true, conta, caso, admHotelariaHotel);
        Item_de_resgate__c item = TestUtils.criarQuartoDaReserva(true, reserva);

        Test.startTest();
        List<Item_de_resgate__c> itens = new ItemdeResgateRepository().obterQuartosPor(reserva.Id);
        Test.stopTest();

        System.assertEquals(1, itens.size(), 'Deveria existir um item(quarto)');
    }

    @isTest
    public static void obterItensDeResgatePorIdsTest() {
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        Case caso = TestUtils.obterPrimeiroCasoEncontrado();

        Resgate__c resgate = TestUtils.criarResgate(true, conta, caso);
        Item_de_resgate__c item = TestUtils.criarItemDeResgate(true, resgate);

        List<String> itensDeResgateIds = new List<String> { item.Id };

        Test.startTest();
        List<Item_de_resgate__c> itens = new ItemdeResgateRepository().obterItensDeResgatePorIds(itensDeResgateIds);
        Test.stopTest();

        System.assertEquals(1, itens.size(), 'Deveria existir um item de resgate');
    }
}