@IsTest
public class SincronizarHotelariaUseCaseTest {
    private static AsyncApexJob obterTrabalhoEnfileirado () {
        return [SELECT Id, Status FROM AsyncApexJob WHERE JobType = 'Queueable'];
    }

    private static List<AsyncApexJob> obterTrabalhosEnfileirados () {
        return [SELECT Id, Status FROM AsyncApexJob WHERE JobType = 'Queueable'];
    }

    private static Administracao_Hotelaria__c obterHotel () {
        return [
            SELECT Id,
                Ativo__c,
                Hotel_Omnibees__c,
                Id_do_Hotel_Omnibees__c,
                Descricao_do_hotel_Omnibees__c,
                Localizacao__c
            FROM Administracao_Hotelaria__c WHERE RecordType.DeveloperName = 'Hoteis'
        ];
    }

    private static Administracao_Hotelaria__c obterCidade () {
        return [
            SELECT Id,
                Ativo__c,
                Cidade_Omnibees__c, 
                Id_da_Cidade_Omnibees__c, 
                Estado_Omnibees__c,
                Id_do_Estado_Omnibees__c, 
                Pais_Omnibees__c,
                Id_do_Pais_Omnibees__c 
            FROM Administracao_Hotelaria__c WHERE RecordType.DeveloperName = 'Cidades'
        ];
    }

    private static List<Administracao_Hotelaria__c> obterHoteis () {
        return [SELECT Id FROM Administracao_Hotelaria__c WHERE RecordType.DeveloperName = 'Hoteis'];
    }

    private static List<Administracao_Hotelaria__c> obterCidades () {
        return [SELECT Id FROM Administracao_Hotelaria__c WHERE RecordType.DeveloperName = 'Cidades'];
    }

    @IsTest
    public static void deveEnfileirarComSucessoUmTrabalho () {
        SincronizarHotelariaUseCase sincronizarHotelariaUseCase = new SincronizarHotelariaUseCase(
            new SincronizarHotelariaUseCaseFixtures.PesquisarHoteisCalloutStub(
                new SincronizarHotelariaUseCaseFixtures.NenhumHotelResponseStub()
            ),
            new AdministracaoHotelariaRepository()
        );

        List<Integer> listaComUnicoEstado = SincronizarHotelariaUseCaseFixtures.criarListaComUnicoEstado();

        Test.startTest();

        sincronizarHotelariaUseCase.executar(listaComUnicoEstado);

        Test.stopTest();

        AsyncApexJob trabalho = obterTrabalhoEnfileirado();

        System.assertEquals('Completed', trabalho.Status);
    }

    @IsTest
    public static void deveEnfileirarComSucessoCinquentaTrabalhos () {
        Integer quantidadeDeEstados = 50;

        SincronizarHotelariaUseCase sincronizarHotelariaUseCase = new SincronizarHotelariaUseCase(
            new SincronizarHotelariaUseCaseFixtures.PesquisarHoteisCalloutStub(
                new SincronizarHotelariaUseCaseFixtures.NenhumHotelResponseStub()
            ),
            new AdministracaoHotelariaRepository()
        );

        List<Integer> listaComVariosEstados = SincronizarHotelariaUseCaseFixtures.criarListaComVariosEstados(quantidadeDeEstados);

        Test.startTest();

        sincronizarHotelariaUseCase.executar(listaComVariosEstados);

        Test.stopTest();

        List<AsyncApexJob> trabalhos = obterTrabalhosEnfileirados();

        System.assertEquals(quantidadeDeEstados, trabalhos.size());

        for (AsyncApexJob trabalho : trabalhos) {
            System.assertEquals('Completed', trabalho.Status);
        }
    }

    @IsTest
    public static void deveInserirDadosValidos ()  {
        SincronizarHotelariaUseCase sincronizarHotelariaUseCase = new SincronizarHotelariaUseCase(
            new SincronizarHotelariaUseCaseFixtures.PesquisarHoteisCalloutStub(
                new SincronizarHotelariaUseCaseFixtures.UnicoHotelResponseStub()
            ),
            new AdministracaoHotelariaRepository()
        );

        List<Integer> listaComUnicoEstado = SincronizarHotelariaUseCaseFixtures.criarListaComUnicoEstado();

        Test.startTest();

        sincronizarHotelariaUseCase.executar(listaComUnicoEstado);

        Test.stopTest();

        Administracao_Hotelaria__c hotel = obterHotel();

        System.assertEquals(true, hotel.Ativo__c);
        System.assertEquals('Palácio Tangará', hotel.Hotel_Omnibees__c);
        System.assertEquals('739193', hotel.Id_do_Hotel_Omnibees__c);
        System.assertEquals('Este é um dos melhores hotéis para se hospedar em São Paulo.', hotel.Descricao_do_Hotel_Omnibees__c);

        Administracao_Hotelaria__c cidade = obterCidade();

        System.assertEquals(true, cidade.Ativo__c);
        System.assertEquals('São Paulo', cidade.Cidade_Omnibees__c);
        System.assertEquals('938341', cidade.Id_da_Cidade_Omnibees__c);
        System.assertEquals('São Paulo', cidade.Estado_Omnibees__c);
        System.assertEquals('391847', cidade.Id_do_Estado_Omnibees__c);
        System.assertEquals('Brasil', cidade.Pais_Omnibees__c);
        System.assertEquals('810416', cidade.Id_do_Pais_Omnibees__c);

        System.assertEquals(hotel.Localizacao__c, cidade.Id);
    }

    @IsTest
    public static void deveAtualizarDadosCasoJaExistem () {
        Administracao_Hotelaria__c administacaoHotelariaSaoPaulo = SincronizarHotelariaUseCaseFixtures.criarCidade('Antiga São Paulo');

        insert administacaoHotelariaSaoPaulo;

        Administracao_Hotelaria__c administacaoHotelariaPalacioTangara = SincronizarHotelariaUseCaseFixtures.criarHotel(
            'Antigo Palácio Tangará',
            administacaoHotelariaSaoPaulo.Id
        );

        insert administacaoHotelariaPalacioTangara;

        SincronizarHotelariaUseCase sincronizarHotelariaUseCase = new SincronizarHotelariaUseCase(
            new SincronizarHotelariaUseCaseFixtures.PesquisarHoteisCalloutStub(
                new SincronizarHotelariaUseCaseFixtures.UnicoHotelResponseStub()
            ),
            new AdministracaoHotelariaRepository()
        );

        List<Integer> listaComUnicoEstado = SincronizarHotelariaUseCaseFixtures.criarListaComUnicoEstado();

        Test.startTest();

        sincronizarHotelariaUseCase.executar(listaComUnicoEstado);

        Test.stopTest();

        Administracao_Hotelaria__c cidade = obterCidade();

        System.assertEquals('São Paulo', cidade.Cidade_Omnibees__c);

        Administracao_Hotelaria__c hotel = obterHotel();

        System.assertEquals('Palácio Tangará', hotel.Hotel_Omnibees__c);
    }

    @IsTest
    public static void deveFiltrarCidadesDuplicadas () {
        SincronizarHotelariaUseCase sincronizarHotelariaUseCase = new SincronizarHotelariaUseCase(
            new SincronizarHotelariaUseCaseFixtures.PesquisarHoteisCalloutStub(
                new SincronizarHotelariaUseCaseFixtures.DoisHoteisDeMesmaCidadeResponseStub()
            ),
            new AdministracaoHotelariaRepository()
        );

        List<Integer> listaComUnicoEstado = SincronizarHotelariaUseCaseFixtures.criarListaComUnicoEstado();

        Test.startTest();

        sincronizarHotelariaUseCase.executar(listaComUnicoEstado);

        Test.stopTest();

        List<Administracao_Hotelaria__c> hoteis = obterHoteis();
        List<Administracao_Hotelaria__c> cidades = obterCidades();

        System.assertEquals(2, hoteis.size());
        System.assertEquals(1, cidades.size());
    }
}