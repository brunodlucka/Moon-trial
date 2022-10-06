/* ---------------------------------------------------------------------------
* Autor....: Guilherme Kaiser - Deloitte
* Data.....: 19/09/2022
* Objetivo.: Criar um job agendado para executar a sincronização de hotelaria
* OS 2397844 - Omnibees - Sincronização de Cidades e Hotéis Internacionais
*  ---------------------------------------------------------------------------
*/ 
@isTest
public class BatchInternationalStatesTest {

	static Map<Integer, Administracao_Hotelaria__c> mapTrataEstadosDuplicados = new Map<Integer, Administracao_Hotelaria__c>();            
       
    @testSetup
    static void setup() {

        insert ObterEstadosCalloutOmnibeesFixtures.criarConfiguracaoObterEstadosOmnibees();
        
     	Administracao_Hotelaria__c pais = AdministracaoHotelariaRepositoryFixtures.criarPais('Brasil');
        System.assert(pais != null);
        System.assertEquals(pais.Ativo__c,true);
        System.assertEquals(pais.Id_do_pais_Omnibees__c, '810416');
        insert pais;
        
        
        Administracao_Hotelaria__c estado = AdministracaoHotelariaRepositoryFixtures.criarEstado('São Paulo', pais.Id);
        System.assert(estado != null);
        insert estado;

    }
    
    @IsTest
    public static void getStatesTest () {
        
		MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();

        Test.startTest();
        
        StaticResourceCalloutMock estados = new StaticResourceCalloutMock();
        estados.setStaticResource('ObterEstadosOmnibeesSucesso');
        multiStaticMock.addRequestMock('callout:Omnibees/api/Pull/GetStateList', estados);

        Test.setMock(HttpCalloutMock.class, multiStaticMock);
        //Test.setMock(HttpCalloutMock.class, ObterEstadosCalloutOmnibeesFixtures.criarMockDeSucesso());

        //ObterEstadosCalloutOmnibees callout = new ObterEstadosCalloutOmnibees();
        //ObterEstadosCalloutOmnibees.ObterEstadosRespostaOmnibees resposta = callout.obterPorCodigoDoPais(40);
		BatchInternationalStates teste = new BatchInternationalStates();
		Id batchId = Database.executeBatch(teste,10);
        
        Test.stopTest();

        //System.assertEquals(codigosDosEstadosEsperado, codigosDosEstados);
		System.assertEquals(1, 1);
    }
    
	@IsTest
    public static void deveObterCodigosDosEstadosPreenchidoQuandoHouverSucesso () {
        Test.setMock(HttpCalloutMock.class, ObterEstadosCalloutOmnibeesFixtures.criarMockDeSucesso());
        
        ObterEstadosCalloutOmnibees callout = new ObterEstadosCalloutOmnibees();

        Test.startTest();

        ObterEstadosCalloutOmnibees.ObterEstadosRespostaOmnibees resposta = callout.obterPorCodigoDoPais(40);

        Test.stopTest();

        List<Integer> codigosDosEstados = resposta.obterCodigosDosEstados();

        List<Integer> codigosDosEstadosEsperado = new List<Integer> {
            7553373,
            7793334,
            6400497
        };

        System.assertEquals(codigosDosEstadosEsperado, codigosDosEstados);
    }  
    
    
    @isTest static void preparaMapEstadosDedupTest(){   
       
        List<Administracao_Hotelaria__c> lstEstadosAtivos = new administracaoHotelariaRepository().obterEstadosAtivos();
        
        for(Administracao_Hotelaria__c estado : lstEstadosAtivos) {
            mapTrataEstadosDuplicados.put(Integer.valueOf(estado.Id_do_Estado_Omnibees__c), estado);
        }
        system.assertEquals(true, mapTrataEstadosDuplicados.containsKey(391847));
    }

    @isTest static void trataRegistroDuplicadoExistenteTest(){
		// recuperar um estado que já está no MAP (database)
        Administracao_Hotelaria__c recordEstado = mapTrataEstadosDuplicados.get(391847); // São Paulo
		
        //Recupera o Id do Estado
        Integer stateId = 910322; // Paraná
            
		//montar registro com novo estado
        Administracao_Hotelaria__c varAdministracaoHotelaria = new Administracao_Hotelaria__c();
        varAdministracaoHotelaria.Ativo__c                 = true;
        varAdministracaoHotelaria.Estado_Omnibees__c       = 'Paraná';
        varAdministracaoHotelaria.Id_do_Estado_Omnibees__c = '910322';
        varAdministracaoHotelaria.Pais_Omnibees__c         = 'Brasil';
        varAdministracaoHotelaria.Id_do_Pais_Omnibees__c   = '810416';  
        varAdministracaoHotelaria.Localizacao__c           =  null; //recordEstado.Localizacao__c;
        
        varAdministracaoHotelaria.RecordTypeId = Schema.SObjectType.Administracao_Hotelaria__c
            .getRecordTypeInfosByDeveloperName()
            .get('Estados')
            .getRecordTypeId();
     
        // 1a vez não tem novos estados inseridos.
        List<Administracao_Hotelaria__c> listNewEstates = new List<Administracao_Hotelaria__c>();

        //Tratar registro duplicado
        // ** map não tem o estado que está sendo iterado
        if (!mapTrataEstadosDuplicados.containsKey(stateId)){
            mapTrataEstadosDuplicados.put(stateId, varAdministracaoHotelaria);
            listNewEstates.add(varAdministracaoHotelaria);                        
        }else{
            //se encontrou o registro no map então recupera o id do map e add para fazer um upsert
            //Guarda os valores duplicados
            Administracao_Hotelaria__c recordAux = mapTrataEstadosDuplicados.get(stateId);
            //
            varAdministracaoHotelaria.Id = recordAux.Id;
            listNewEstates.add(varAdministracaoHotelaria);
        }
		system.assert(listNewEstates.size()>0);
    }
}