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

        Administracao_Hotelaria__c bairro = new Administracao_Hotelaria__c();
        bairro.RecordTypeId = AdministracaoHotelariaTipoDeRegistro.BAIRROS;
        bairro.Localizacao__c = cidade.Id;
        bairro.Bairro__c = 'Barra Funda';
        insert bairro;
        
        CriarSinonimoPadraoUseCase criarSinonimoPadraoUseCase = new CriarSinonimoPadraoUseCase(
            new SinonimoRepository(),
            new AdministracaoHotelariaRepository()
        );

        criarSinonimoPadraoUseCase.executar(new Administracao_Hotelaria__c[] {
            cidade,
            hotel,
            bairro
        });

        Sinonimo__c sinonimoDoHotel = obterSinonimo('Hoteis');

        System.assertEquals(true, sinonimoDoHotel.Ativo__c);
        System.assertEquals(hotel.Hotel_Omnibees__c, sinonimoDoHotel.Name);
        System.assertEquals(hotel.Id, sinonimoDoHotel.Administracao_Hotelaria__c);

        Sinonimo__c sinonimoDaCidade = obterSinonimo('Cidades');

        System.assertEquals(true, sinonimoDaCidade.Ativo__c);
        System.assertEquals(cidade.Cidade_Omnibees__c, sinonimoDaCidade.Name);
        System.assertEquals(cidade.Id, sinonimoDaCidade.Administracao_Hotelaria__c);
        
        Sinonimo__c sinonimoDoBairro = obterSinonimo('Bairros');

        System.assertEquals(true, sinonimoDoBairro.Ativo__c);
        System.assertEquals(bairro.Bairro__c, sinonimoDoBairro.Name);
        System.assertEquals(bairro.Id, sinonimoDoBairro.Administracao_Hotelaria__c);
    }
}