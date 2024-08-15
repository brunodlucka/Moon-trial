@IsTest
public class AdministracaoHotelariaRepositoryTest {
    private static List<Administracao_Hotelaria__c> obterHoteis () {
        return [SELECT Id FROM Administracao_Hotelaria__c WHERE RecordType.DeveloperName = 'Hoteis'];
    }

    private static List<Administracao_Hotelaria__c> obterCidades () {
        return [SELECT Id FROM Administracao_Hotelaria__c WHERE RecordType.DeveloperName = 'Cidades'];
    }
    
    private static List<Administracao_Hotelaria__c> obterEstados () {
        return [SELECT Id FROM Administracao_Hotelaria__c WHERE RecordType.DeveloperName = 'Estados'];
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
        Administracao_Hotelaria__c pais = AdministracaoHotelariaRepositoryFixtures.criarPais('Brasil');
        System.assert(pais != null);
        System.assertEquals(pais.Ativo__c,true);
        System.assertEquals(pais.Id_do_pais_Omnibees__c, '810416');
        insert pais;
        
        Administracao_Hotelaria__c estado = AdministracaoHotelariaRepositoryFixtures.criarEstado('São Paulo', pais.Id);
        System.assert(estado != null);
        insert estado;        
        
        Administracao_Hotelaria__c administracaoHotelaria = AdministracaoHotelariaRepositoryFixtures.criarCidade('Campinas', estado.Id);
		System.assert(administracaoHotelaria != null);
        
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
        Administracao_Hotelaria__c pais = AdministracaoHotelariaRepositoryFixtures.criarPais('Brasil');
        System.assert(pais != null);
        System.assertEquals(pais.Ativo__c,true);
        System.assertEquals(pais.Id_do_pais_Omnibees__c, '810416');
        insert pais;
        
        Administracao_Hotelaria__c estado = AdministracaoHotelariaRepositoryFixtures.criarEstado('São Paulo', pais.Id);
        System.assert(estado != null);
        insert estado;                
        
        Administracao_Hotelaria__c cidade = AdministracaoHotelariaRepositoryFixtures.criarCidade('Paraíso', estado.Id);
		System.assert(cidade != null);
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
    public static void deveObterHoteisAtualizarBairro () {

        Administracao_Hotelaria__c pais = AdministracaoHotelariaRepositoryFixtures.criarPais('Brasil');
        insert pais;
        
        Administracao_Hotelaria__c estado = AdministracaoHotelariaRepositoryFixtures.criarEstado('São Paulo', pais.Id);
        insert estado;                
        
        Administracao_Hotelaria__c cidade = AdministracaoHotelariaRepositoryFixtures.criarCidade('Paraíso', estado.Id);
        insert cidade;

        Administracao_Hotelaria__c hotel = AdministracaoHotelariaRepositoryFixtures.criarHotel('Ibis Budget', cidade.Id);
        hotel.CEPNormalizado__c = '12345678';
        insert hotel;

        Test.startTest();
            AdministracaoHotelariaRepository administracaoHotelariaRepository = new AdministracaoHotelariaRepository();
            List<Administracao_Hotelaria__c> hoteisObtidos = administracaoHotelariaRepository.obterHoteisParaAtualizarBairro();
        Test.stopTest();
        
        System.assertEquals(1, hoteisObtidos.size());
    }

    @IsTest
    public static void naoDeveObterBairrosPorChave () {
        
        AdministracaoHotelariaRepository administracaoHotelariaRepository = new AdministracaoHotelariaRepository();

        Test.startTest();
            List<Administracao_Hotelaria__c> bairrosObtidos = administracaoHotelariaRepository.obterBairrosPorChave(new List<String> {'TesteTeste'});
        Test.stopTest();
        
        System.assertEquals(0, bairrosObtidos.size());
    }

    @IsTest
    public static void obterHoteisPorDiferentesIds() {

        Administracao_Hotelaria__c pais = AdministracaoHotelariaRepositoryFixtures.criarPais('Brasil');
        insert pais;
        
        Administracao_Hotelaria__c estado = AdministracaoHotelariaRepositoryFixtures.criarEstado('São Paulo', pais.Id);
        insert estado;                
        
        Administracao_Hotelaria__c cidade = AdministracaoHotelariaRepositoryFixtures.criarCidade('Paraíso', estado.Id);
        insert cidade;

        Administracao_Hotelaria__c hotel = AdministracaoHotelariaRepositoryFixtures.criarHotel('Ibis Budget', cidade.Id);
        hotel.CEPNormalizado__c = '12345678';
        insert hotel;

        Test.startTest();
            AdministracaoHotelariaRepository administracaoHotelariaRepository = new AdministracaoHotelariaRepository();
            List<Administracao_Hotelaria__c> hotelObtidoPorId       = administracaoHotelariaRepository.obterHotelPorId(hotel.Id);
            List<Administracao_Hotelaria__c> hotelObtidoPorIdBairro = administracaoHotelariaRepository.obterHoteisPorIdDoBairro(hotel.Id);
            List<Administracao_Hotelaria__c> hotelObtidoPorIdCidade = administracaoHotelariaRepository.obterHoteisPorIdDaCidade(cidade.Id);
            List<Administracao_Hotelaria__c> hotelObtidoPorIdEstado = administracaoHotelariaRepository.obterHoteisPorIdDoEstado(estado.Id);
            List<Administracao_Hotelaria__c> hotelObtidoPorIdPais   = administracaoHotelariaRepository.obterHoteisPorIdDoPais(pais.Id);
        Test.stopTest();
        
        System.assertEquals(1, hotelObtidoPorId.size());
        System.assertEquals(0, hotelObtidoPorIdBairro.size());
        System.assertEquals(1, hotelObtidoPorIdCidade.size());
        System.assertEquals(1, hotelObtidoPorIdEstado.size());
        System.assertEquals(1, hotelObtidoPorIdPais.size());
    }

    @IsTest
    public static void deveObterPorCodigoDosHoteisAtivos () {
        Administracao_Hotelaria__c pais = AdministracaoHotelariaRepositoryFixtures.criarPais('Brasil');
        System.assert(pais != null);
        System.assertEquals(pais.Ativo__c,true);
        System.assertEquals(pais.Id_do_pais_Omnibees__c, '810416');
        insert pais;
        
        Administracao_Hotelaria__c estado = AdministracaoHotelariaRepositoryFixtures.criarEstado('São Paulo', pais.Id);
        System.assert(estado != null);
        insert estado;                
        
        Administracao_Hotelaria__c cidade = AdministracaoHotelariaRepositoryFixtures.criarCidade('Paraíso', estado.Id);
		System.assert(cidade != null);
        insert cidade;

        Administracao_Hotelaria__c hotel = AdministracaoHotelariaRepositoryFixtures.criarHotel('Ibis Budget', cidade.Id);

        insert hotel;

        AdministracaoHotelariaRepository administracaoHotelariaRepository = new AdministracaoHotelariaRepository();

        List<Administracao_Hotelaria__c> hoteisObtidos = administracaoHotelariaRepository.obterPorCodigosDosHoteisAtivos(new List<String> {
            '739193'
        });

        System.assertEquals(1, hoteisObtidos.size());

        Administracao_Hotelaria__c hotelObtido = hoteisObtidos[0];

        System.assertEquals('Ibis Budget', hotelObtido.Hotel_Omnibees__c);
        System.assertEquals('739193', hotelObtido.Id_do_Hotel_Omnibees__c);
    }

	@IsTest
    public static void deveObterEstadosAtivos () {
        Administracao_Hotelaria__c pais = AdministracaoHotelariaRepositoryFixtures.criarPais('Brasil');
        System.assert(pais != null);
        System.assertEquals(pais.Ativo__c,true);
        System.assertEquals(pais.Id_do_pais_Omnibees__c, '810416');
        insert pais;
        
        Administracao_Hotelaria__c estado = AdministracaoHotelariaRepositoryFixtures.criarEstado('São Paulo', pais.Id);
        System.assert(estado != null);
        insert estado;
                       
        AdministracaoHotelariaRepository administracaoHotelariaRepository = new AdministracaoHotelariaRepository();        
        List<Administracao_Hotelaria__c> estadosObtidos = administracaoHotelariaRepository.obterEstadosAtivos();
                    
        System.assertEquals(1, estadosObtidos.size());
    }
 
	@IsTest
    public static void deveObterCidadesAtivasPorEstado () {
        Administracao_Hotelaria__c pais = AdministracaoHotelariaRepositoryFixtures.criarPais('Brasil');
        System.assert(pais != null);
        System.assertEquals(pais.Ativo__c,true);
        System.assertEquals(pais.Id_do_pais_Omnibees__c, '810416');
        insert pais;
        
        Administracao_Hotelaria__c estado = AdministracaoHotelariaRepositoryFixtures.criarEstado('São Paulo', pais.Id);
        System.assert(estado != null);
        insert estado;        
        
     Administracao_Hotelaria__c cidade = AdministracaoHotelariaRepositoryFixtures.criarCidade('São Paulo', estado.Id);
        System.assert(cidade != null);
        insert cidade;
                       
        AdministracaoHotelariaRepository administracaoHotelariaRepository = new AdministracaoHotelariaRepository();        
        List<Administracao_Hotelaria__c> cidadesObtidas = administracaoHotelariaRepository.obterCidadesAtivasPorEstado();
                    
        System.assertEquals(1, cidadesObtidas.size());
    }    

	@IsTest
    public static void deveObterHoteisAtivosPorCidades () {
        Administracao_Hotelaria__c pais = AdministracaoHotelariaRepositoryFixtures.criarPais('Brasil');
        System.assert(pais != null);
        System.assertEquals(pais.Ativo__c,true);
        System.assertEquals(pais.Id_do_pais_Omnibees__c, '810416');
        insert pais;
        
        Administracao_Hotelaria__c estado = AdministracaoHotelariaRepositoryFixtures.criarEstado('São Paulo', pais.Id);
        System.assert(estado != null);
        insert estado;        
        
        Administracao_Hotelaria__c cidade = AdministracaoHotelariaRepositoryFixtures.criarCidade('Paraíso', estado.Id);
        System.assert(cidade != null);
        insert cidade;
        
        Administracao_Hotelaria__c hotel = AdministracaoHotelariaRepositoryFixtures.criarHotel('Ibis Budget', cidade.Id);        
        System.assert(hotel != null);
        insert hotel;
                       
        AdministracaoHotelariaRepository administracaoHotelariaRepository = new AdministracaoHotelariaRepository();        
        List<Administracao_Hotelaria__c> hoteisObtidos = administracaoHotelariaRepository.obterHoteisAtivosPorCidades();
                    
        System.assertEquals(1, hoteisObtidos.size());        
    }
    
    @IsTest
    public static void deveInserirEstado () {
        Administracao_Hotelaria__c pais = AdministracaoHotelariaRepositoryFixtures.criarPais('Brasil');
        System.assert(pais != null);
        System.assertEquals(pais.Ativo__c,true);
        System.assertEquals(pais.Id_do_pais_Omnibees__c, '810416');
        insert pais;
        
        Administracao_Hotelaria__c estado = AdministracaoHotelariaRepositoryFixtures.criarEstado('São Paulo', pais.Id);
		System.assert(estado != null);
        AdministracaoHotelariaRepository administracaoHotelariaRepository = new AdministracaoHotelariaRepository();
        
        administracaoHotelariaRepository.inserirOuAtualizarPorCodigoDoEstado(new List<Administracao_Hotelaria__c> {
            estado
        });

        List<Administracao_Hotelaria__c> estados = obterEstados();

        System.assertEquals(1, estados.size());
    }    
    
    @IsTest
    public static void deveInserirCidade () {
        Administracao_Hotelaria__c pais = AdministracaoHotelariaRepositoryFixtures.criarPais('Brasil');
        System.assert(pais != null);
        System.assertEquals(pais.Ativo__c,true);
        System.assertEquals(pais.Id_do_pais_Omnibees__c, '810416');
        insert pais;
        
        Administracao_Hotelaria__c estado = AdministracaoHotelariaRepositoryFixtures.criarEstado('São Paulo', pais.Id);
        System.assert(estado != null);
        insert estado;        
        
        Administracao_Hotelaria__c cidade = AdministracaoHotelariaRepositoryFixtures.criarCidade('Guarujá',estado.Id);
		System.assert(cidade != null);
        AdministracaoHotelariaRepository administracaoHotelariaRepository = new AdministracaoHotelariaRepository();
        
        administracaoHotelariaRepository.inserirOuAtualizarPorCodigoDaCidade(new List<Administracao_Hotelaria__c> {
            cidade
        });

        List<Administracao_Hotelaria__c> cidades = obterCidades();

        System.assertEquals(1, cidades.size());
    }

    @IsTest
    public static void deveInserirCidade_Catch() {
        AdministracaoHotelariaRepository administracaoHotelariaRepository = new AdministracaoHotelariaRepository();
        Administracao_Hotelaria__c cidade = new Administracao_Hotelaria__c();
        cidade.Ativo__c = true;

        try{
            administracaoHotelariaRepository.inserirOuAtualizarPorCodigoDaCidade(new List<Administracao_Hotelaria__c>{cidade});
        }catch(Exception ex) {
        	List<Administracao_Hotelaria__c> cidades = obterCidades();
        	System.assertEquals(0, cidades.size());
        }
    }
    
    @IsTest
    public static void deveAtualizarCidade () {
        Administracao_Hotelaria__c pais = AdministracaoHotelariaRepositoryFixtures.criarPais('Brasil');
        System.assert(pais != null);
        System.assertEquals(pais.Ativo__c,true);
        System.assertEquals(pais.Id_do_pais_Omnibees__c, '810416');
        insert pais;
        
        Administracao_Hotelaria__c estado = AdministracaoHotelariaRepositoryFixtures.criarEstado('São Paulo', pais.Id);
        System.assert(estado != null);
        insert estado;        
        
        Administracao_Hotelaria__c antigaCidade = AdministracaoHotelariaRepositoryFixtures.criarCidade('Antiga São Paulo',estado.Id);
		System.assert(antigaCidade != null);
        insert antigaCidade;

        Administracao_Hotelaria__c novaCidade = AdministracaoHotelariaRepositoryFixtures.criarCidade('Nova São Paulo', estado.Id);

        AdministracaoHotelariaRepository administracaoHotelariaRepository = new AdministracaoHotelariaRepository();
        
        administracaoHotelariaRepository.inserirOuAtualizarPorCodigoDaCidade(new List<Administracao_Hotelaria__c> {
            novaCidade
        });

        Administracao_Hotelaria__c cidadeAtualizada = obterCidade();

        System.assertEquals('Nova São Paulo', cidadeAtualizada.Cidade_Omnibees__c);
    }

    @IsTest
    public static void deveInserirHotel () {
        Administracao_Hotelaria__c pais = AdministracaoHotelariaRepositoryFixtures.criarPais('Brasil');
        System.assert(pais != null);
        System.assertEquals(pais.Ativo__c,true);
        System.assertEquals(pais.Id_do_pais_Omnibees__c, '810416');
        insert pais;
        
        Administracao_Hotelaria__c estado = AdministracaoHotelariaRepositoryFixtures.criarEstado('São Paulo', pais.Id);
        System.assert(estado != null);
        insert estado;        
        
        Administracao_Hotelaria__c cidade = AdministracaoHotelariaRepositoryFixtures.criarCidade('Jundiaí', estado.Id);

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
    public static void deveInserirHotel_Catch () {
        Administracao_Hotelaria__c hotel = new Administracao_Hotelaria__c();
		hotel.Ativo__c=true;

        AdministracaoHotelariaRepository administracaoHotelariaRepository = new AdministracaoHotelariaRepository();
        try{
            administracaoHotelariaRepository.inserirOuAtualizarPorCodigoDoHotel(new List<Administracao_Hotelaria__c>{hotel});
        }catch(Exception e) {
            List<Administracao_Hotelaria__c> hoteis = obterHoteis();
        	System.assertEquals(0, hoteis.size());   
        }
    }

    @IsTest
    public static void deveAtualizarHotel () {
        Administracao_Hotelaria__c pais = AdministracaoHotelariaRepositoryFixtures.criarPais('Brasil');
        System.assert(pais != null);
        System.assertEquals(pais.Ativo__c,true);
        System.assertEquals(pais.Id_do_pais_Omnibees__c, '810416');
        insert pais;
        
        Administracao_Hotelaria__c estado = AdministracaoHotelariaRepositoryFixtures.criarEstado('São Paulo', pais.Id);
        System.assert(estado != null);
        insert estado;        
        
        Administracao_Hotelaria__c cidade = AdministracaoHotelariaRepositoryFixtures.criarCidade('Guarulhos', estado.Id);
		System.assert(cidade != null);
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

    @isTest
    static void deveObterPorCodigoDoHotel() {
        Administracao_Hotelaria__c pais = AdministracaoHotelariaRepositoryFixtures.criarPais('Brasil');
        System.assert(pais != null);
        System.assertEquals(pais.Ativo__c,true);
        System.assertEquals(pais.Id_do_pais_Omnibees__c, '810416');
        insert pais;

        Administracao_Hotelaria__c estado = AdministracaoHotelariaRepositoryFixtures.criarEstado('São Paulo', pais.Id);
        System.assert(estado != null);
        insert estado;

        Administracao_Hotelaria__c cidade = AdministracaoHotelariaRepositoryFixtures.criarCidade('São Paulo', estado.Id);
        System.assert(cidade != null);
        insert cidade;

        Administracao_Hotelaria__c hotel = AdministracaoHotelariaRepositoryFixtures.criarHotel('Hotel Teste', cidade.id);
        insert hotel;

        AdministracaoHotelariaRepository repo = new AdministracaoHotelariaRepository();
        hotel = repo.obterPorCodigoDoHotel(739193);
        System.assert(hotel != null);
    }

    @isTest
    static void deveObterPaises() {
        Administracao_Hotelaria__c pais = AdministracaoHotelariaRepositoryFixtures.criarPais('Brasil');
        System.assert(pais != null);
        System.assertEquals(pais.Ativo__c,true);
        System.assertEquals(pais.Id_do_pais_Omnibees__c, '810416');
        insert pais;
        
        List<Administracao_Hotelaria__c> paises = new AdministracaoHotelariaRepository().obterPaisesAtivos();
        Map<String,Administracao_Hotelaria__c> mapPaises = new AdministracaoHotelariaRepository().obterPaisesEmMapa();
        
        System.assert(paises != null);
        System.assert(mapPaises.get('810416') != null);
    }

    @isTest
    static void obterTodosOsHoteisAtivosTest() {
        Administracao_Hotelaria__c pais = AdministracaoHotelariaRepositoryFixtures.criarPais('Brasil');
        System.assert(pais != null);
        System.assertEquals(pais.Ativo__c,true);
        System.assertEquals(pais.Id_do_pais_Omnibees__c, '810416');
        insert pais;

        Administracao_Hotelaria__c estado = AdministracaoHotelariaRepositoryFixtures.criarEstado('São Paulo', pais.Id);
        System.assert(estado != null);
        insert estado;

        Administracao_Hotelaria__c cidade = AdministracaoHotelariaRepositoryFixtures.criarCidade('Guarulhos', estado.Id);
		System.assert(cidade != null);
        insert cidade;

        Administracao_Hotelaria__c hotel = AdministracaoHotelariaRepositoryFixtures.criarHotel('Grand Hyatt', cidade.Id);
        insert hotel;

        List<Administracao_Hotelaria__c> hoteis = new AdministracaoHotelariaRepository().obterTodosOsHoteisAtivos();

        System.assert(!hoteis.isEmpty());
    }

    @isTest
    static void obterHoteisAtivosPeloCodigoDaCidadeTest() {
        Administracao_Hotelaria__c pais = AdministracaoHotelariaRepositoryFixtures.criarPais('Brasil');
        System.assert(pais != null);
        System.assertEquals(pais.Ativo__c,true);
        System.assertEquals(pais.Id_do_pais_Omnibees__c, '810416');
        insert pais;

        Administracao_Hotelaria__c estado = AdministracaoHotelariaRepositoryFixtures.criarEstado('São Paulo', pais.Id);
        System.assert(estado != null);
        insert estado;

        Administracao_Hotelaria__c cidade = AdministracaoHotelariaRepositoryFixtures.criarCidade('Guarulhos', estado.Id);
		System.assert(cidade != null);
        insert cidade;

        Administracao_Hotelaria__c hotel = AdministracaoHotelariaRepositoryFixtures.criarHotel('Grand Hyatt', cidade.Id);
        insert hotel;

        List<Administracao_Hotelaria__c> hoteis = new AdministracaoHotelariaRepository().obterHoteisAtivosPeloCodigoDaCidade(cidade.Id_da_cidade_Omnibees__c);

        System.assert(!hoteis.isEmpty());
    }

    @isTest
    static void obterHoteisAtivosPeloCodigoDoHotelTest() {
        Administracao_Hotelaria__c pais = AdministracaoHotelariaRepositoryFixtures.criarPais('Brasil');
        System.assert(pais != null);
        System.assertEquals(pais.Ativo__c,true);
        System.assertEquals(pais.Id_do_pais_Omnibees__c, '810416');
        insert pais;

        Administracao_Hotelaria__c estado = AdministracaoHotelariaRepositoryFixtures.criarEstado('São Paulo', pais.Id);
        System.assert(estado != null);
        insert estado;

        Administracao_Hotelaria__c cidade = AdministracaoHotelariaRepositoryFixtures.criarCidade('Guarulhos', estado.Id);
		System.assert(cidade != null);
        insert cidade;

        Administracao_Hotelaria__c hotel = AdministracaoHotelariaRepositoryFixtures.criarHotel('Grand Hyatt', cidade.Id);
        insert hotel;

        List<Administracao_Hotelaria__c> hoteis = new AdministracaoHotelariaRepository().obterHoteisAtivosPeloCodigoDoHotel(hotel.Id_do_Hotel_Omnibees__c);

        System.assert(!hoteis.isEmpty());
    }
}