@IsTest
public class CriarSinonimoPadraoUseCaseTest {
    private static List<Sinonimo__c> obterSinonimos () {
        return [SELECT Id FROM Sinonimo__c];
    }

    private static Sinonimo__c obterSinonimo (String tipoDeSinonimo) {
        return [
            SELECT Id, 
                Name,
                Ativo__c,
                Administracao_Hotelaria__c 
            FROM Sinonimo__c
            WHERE Administracao_Hotelaria__r.RecordType.DeveloperName = :tipoDeSinonimo
        ];
    }

    @IsTest
    public static void deveCriarSinonimos () {
        Administracao_Hotelaria__c cidade = SincronizarHotelariaUseCaseFixtures.criarCidade('São Paulo');

        insert cidade;

        Administracao_Hotelaria__c hotel = SincronizarHotelariaUseCaseFixtures.criarHotel('Palácio Tangará', cidade.Id);
        
        insert hotel;
        
        CriarSinonimoPadraoUseCase criarSinonimoPadraoUseCase = new CriarSinonimoPadraoUseCase(
            new SinonimoRepository(),
            new AdministracaoHotelariaRepository()
        );

        criarSinonimoPadraoUseCase.executar(new Administracao_Hotelaria__c[] {
            cidade,
            hotel
        });

        Sinonimo__c sinonimoDoHotel = obterSinonimo('Hoteis');

        System.assertEquals(true, sinonimoDoHotel.Ativo__c);
        System.assertEquals(hotel.Hotel_Omnibees__c, sinonimoDoHotel.Name);
        System.assertEquals(hotel.Id, sinonimoDoHotel.Administracao_Hotelaria__c);

        Sinonimo__c sinonimoDaCidade = obterSinonimo('Cidades');

        System.assertEquals(true, sinonimoDaCidade.Ativo__c);
        System.assertEquals(cidade.Cidade_Omnibees__c, sinonimoDaCidade.Name);
        System.assertEquals(cidade.Id, sinonimoDaCidade.Administracao_Hotelaria__c);
    }

    @IsTest
    public static void naoDeeveCriarSinonimosQuandoHouverPeloMenosUmJaInserido () {
        Administracao_Hotelaria__c cidade = SincronizarHotelariaUseCaseFixtures.criarCidade('São Paulo');

        insert cidade;

        Sinonimo__c sinonimo = CriarSinonimoPadraoUseCaseFixtures.criarSinonimo('São Paulo', cidade.Id);
        
        insert sinonimo;
        
        CriarSinonimoPadraoUseCase criarSinonimoPadraoUseCase = new CriarSinonimoPadraoUseCase(
            new SinonimoRepository(),
            new AdministracaoHotelariaRepository()
        );

        List<Sinonimo__c> sinonimosAntesDaExecucao = obterSinonimos();

        System.assertEquals(1, sinonimosAntesDaExecucao.size());

        criarSinonimoPadraoUseCase.executar(new Administracao_Hotelaria__c[] {
            cidade
        });

        List<Sinonimo__c> sinonimosDepoisDaExecucao = obterSinonimos();
        
        System.assertEquals(1, sinonimosDepoisDaExecucao.size());
    }
}