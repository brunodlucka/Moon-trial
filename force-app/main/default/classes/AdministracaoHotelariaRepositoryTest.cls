@IsTest
public class AdministracaoHotelariaRepositoryTest {
    private static List<Administracao_Hotelaria__c> obterHoteis () {
        return [SELECT Id FROM Administracao_Hotelaria__c WHERE RecordType.DeveloperName = 'Hoteis'];
    }

    private static List<Administracao_Hotelaria__c> obterCidades () {
        return [SELECT Id FROM Administracao_Hotelaria__c WHERE RecordType.DeveloperName = 'Cidades'];
    }

    private static Administracao_Hotelaria__c obterHotel () {
        return [
            SELECT Id,
                Hotel_Omnibees__c,
                Id_do_hotel_Omnibees__c
            FROM Administracao_Hotelaria__c
            WHERE RecordType.DeveloperName = 'Hoteis'
        ];
    }

    private static Administracao_Hotelaria__c obterCidade () {
        return [
            SELECT Id,
                Cidade_Omnibees__c
            FROM Administracao_Hotelaria__c
            WHERE RecordType.DeveloperName = 'Cidades'
        ];
    }

    @IsTest
    public static void deveObterAdministracaoHotelariaComSinonimos () {
        Administracao_Hotelaria__c administracaoHotelaria = AdministracaoHotelariaRepositoryFixtures.criarCidade('Campinas');

        insert administracaoHotelaria;

        Sinonimo__c sinonimo = AdministracaoHotelariaRepositoryFixtures.criarSinonimo(administracaoHotelaria.Id);

        insert sinonimo;

        AdministracaoHotelariaRepository administracaoHotelariaRepository = new AdministracaoHotelariaRepository();
                
        List<Id> listaDeIdsDeAdministracaoHotelaria = new List<Id> {
            administracaoHotelaria.Id
        };

        List<Administracao_Hotelaria__c> listaDeAdministracaoHotelariaAtualizada = administracaoHotelariaRepository.obterComSinonimos(listaDeIdsDeAdministracaoHotelaria);

        System.assertEquals(1, listaDeAdministracaoHotelariaAtualizada.size());

        Administracao_Hotelaria__c administracaoHotelariaAtualizada = listaDeAdministracaoHotelariaAtualizada[0];

        System.assertEquals(1, administracaoHotelariaAtualizada.Sinonimos__r.size());
    }

    @IsTest
    public static void deveObterPorCodigoDosHoteis () {
        Administracao_Hotelaria__c cidade = AdministracaoHotelariaRepositoryFixtures.criarCidade('Paraíso');

        insert cidade;

        Administracao_Hotelaria__c hotel = AdministracaoHotelariaRepositoryFixtures.criarHotel('Ibis Budget', cidade.Id);

        insert hotel;

        AdministracaoHotelariaRepository administracaoHotelariaRepository = new AdministracaoHotelariaRepository();

        List<Administracao_Hotelaria__c> hoteisObtidos = administracaoHotelariaRepository.obterPorCodigosDosHoteis(new List<String> {
            '739193'
        });

        System.assertEquals(1, hoteisObtidos.size());

        Administracao_Hotelaria__c hotelObtido = hoteisObtidos[0];

        System.assertEquals('Ibis Budget', hotelObtido.Hotel_Omnibees__c);
        System.assertEquals('739193', hotelObtido.Id_do_Hotel_Omnibees__c);
    }

    @IsTest
    public static void deveInserirCidade () {
        Administracao_Hotelaria__c cidade = AdministracaoHotelariaRepositoryFixtures.criarCidade('Guarujá');

        AdministracaoHotelariaRepository administracaoHotelariaRepository = new AdministracaoHotelariaRepository();
        
        administracaoHotelariaRepository.inserirOuAtualizarPorCodigoDaCidade(new List<Administracao_Hotelaria__c> {
            cidade
        });

        List<Administracao_Hotelaria__c> cidades = obterCidades();

        System.assertEquals(1, cidades.size());
    }

    @IsTest
    public static void deveAtualizarCidade () {
        Administracao_Hotelaria__c antigaCidade = AdministracaoHotelariaRepositoryFixtures.criarCidade('Antiga São Paulo');

        insert antigaCidade;

        Administracao_Hotelaria__c novaCidade = AdministracaoHotelariaRepositoryFixtures.criarCidade('Nova São Paulo');

        AdministracaoHotelariaRepository administracaoHotelariaRepository = new AdministracaoHotelariaRepository();
        
        administracaoHotelariaRepository.inserirOuAtualizarPorCodigoDaCidade(new List<Administracao_Hotelaria__c> {
            novaCidade
        });

        Administracao_Hotelaria__c cidadeAtualizada = obterCidade();

        System.assertEquals('Nova São Paulo', cidadeAtualizada.Cidade_Omnibees__c);
    }

    @IsTest
    public static void deveInserirHotel () {
        Administracao_Hotelaria__c cidade = AdministracaoHotelariaRepositoryFixtures.criarCidade('Jundiaí');

        insert cidade;

        Administracao_Hotelaria__c hotel = AdministracaoHotelariaRepositoryFixtures.criarHotel('Palácio Tangará', cidade.Id);

        AdministracaoHotelariaRepository administracaoHotelariaRepository = new AdministracaoHotelariaRepository();
        
        administracaoHotelariaRepository.inserirOuAtualizarPorCodigoDoHotel(new List<Administracao_Hotelaria__c> {
            hotel
        });

        List<Administracao_Hotelaria__c> hoteis = obterHoteis();

        System.assertEquals(1, hoteis.size());
    }

    
    @IsTest
    public static void deveAtualizarHotel () {
        Administracao_Hotelaria__c cidade = AdministracaoHotelariaRepositoryFixtures.criarCidade('Guarulhos');

        insert cidade;

        Administracao_Hotelaria__c antigoHotel = AdministracaoHotelariaRepositoryFixtures.criarHotel('Antigo Grand Hyatt', cidade.Id);

        insert antigoHotel;

        Administracao_Hotelaria__c novoHotel = AdministracaoHotelariaRepositoryFixtures.criarHotel('Novo Grand Hyatt', cidade.Id);

        AdministracaoHotelariaRepository administracaoHotelariaRepository = new AdministracaoHotelariaRepository();
        
        administracaoHotelariaRepository.inserirOuAtualizarPorCodigoDoHotel(new List<Administracao_Hotelaria__c> {
            novoHotel
        });

        Administracao_Hotelaria__c hotelAtualizado = obterHotel();

        System.assertEquals('Novo Grand Hyatt', hotelAtualizado.Hotel_Omnibees__c);
    }
}