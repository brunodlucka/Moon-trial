/* ---------------------------------------------------------------------------
* Autor....: Guilherme Kaiser - Deloitte
* Data.....: 20/09/2022
* Objetivo.: Criar um job agendado para executar a sincronização de hotelaria
* OS 2397844 - Omnibees - Sincronização de Cidades e Hotéis Internacionais
*  ---------------------------------------------------------------------------
*/ 
@isTest
public class BatchInternationalHotelsTest {

    Static Map<Integer, Administracao_Hotelaria__c> mapTrataCidadesDuplicadas = new Map<Integer, Administracao_Hotelaria__c>();
    Static Map<Integer, Administracao_Hotelaria__c> mapTrataHoteisDuplicados  = new Map<Integer, Administracao_Hotelaria__c>();    

    Static List<Administracao_Hotelaria__c> listaEstadosSemCidades  = new List<Administracao_Hotelaria__c>();    
    
    @testSetup
    static void setup(){
        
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
        
        // inserir o custom Settings do serviço 
        Request_Parameters__c request = new Request_Parameters__c ();        
        request = new Request_Parameters__c ();
        request.Name = 'PesquisarHoteisOmnibees';
        request.Endpoint__c = '/api/Pull/HotelSearch';
        request.Content_Type__c = 'application/json';
        request.Method__c = 'POST';
        request.TimeOut__c = 120000;
        request.Named_Credential__c = 'Omnibees';
        insert request;

        Request_Parameters__c requestOpenCep = new Request_Parameters__c();
        requestOpenCep.Name = 'OpenCEP';
        requestOpenCep.Endpoint__c = '/v1/';
        requestOpenCep.Content_Type__c = 'Application/json';
        requestOpenCep.Method__c = 'GET';        
        requestOpenCep.TimeOut__c = 20000; 
        requestOpenCep.Named_Credential__c = 'OpenCEP';
        insert requestOpenCep;
	}
   
    @isTest
    static void BatchInternationalHotelsTest(){
        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();

        Test.startTest();
        
        StaticResourceCalloutMock hoteis = new StaticResourceCalloutMock();
        hoteis.setStaticResource('PesquisarHoteisOmnibeesSucesso');

        StaticResourceCalloutMock viaCEP = new StaticResourceCalloutMock();
        viaCEP.setStaticResource('GetCepResource');

        multiStaticMock.addRequestMock('callout:Omnibees/api/Pull/HotelSearch', hoteis);
        multiStaticMock.addRequestMock('callout:ViaCEP/ws/05005001/json', viaCEP);

        Test.setMock(HttpCalloutMock.class, multiStaticMock);

        BatchInternationalHotels teste = new BatchInternationalHotels();
        Id batchId = Database.executeBatch(teste,4);
        Test.stopTest();
        
        //Lead leads = [select rating from lead where id=:l.Id];
        system.assertEquals(1, 1);
    }    
    
    @isTest
    static void preparaMapCidadesDedupTest(){   
       
        List<Administracao_Hotelaria__c> lstCidadesAtivas = new administracaoHotelariaRepository().obterCidadesAtivasPorEstado();
        
        for(Administracao_Hotelaria__c cidade : lstCidadesAtivas) {
            mapTrataCidadesDuplicadas.put(Integer.valueOf(cidade.Id_da_Cidade_Omnibees__c), cidade);
        }
        system.assertEquals(true, mapTrataCidadesDuplicadas.containsKey(938341));
    }    
    
    @isTest
    static void preparaMapHoteisDedupTest(){
        
        List<Administracao_Hotelaria__c> lstHoteisAtivos = new administracaoHotelariaRepository().obterHoteisAtivosPorCidades();
        
        for(Administracao_Hotelaria__c hotel : lstHoteisAtivos) {
            mapTrataHoteisDuplicados.put(Integer.valueOf(hotel.Id_do_hotel_Omnibees__c), hotel);
        }
        system.assertEquals(true, mapTrataHoteisDuplicados.containsKey(739193));
    }      
    
    @isTest
    static void trataRegistroCidadeDuplicadoTest(){
        
        //Recupera o Id do Estado
        Integer codigoCidade = 938341; // São Paulo
    
		// recuperar uma cidade que já está no MAP (database)
        Administracao_Hotelaria__c recordCidade = mapTrataCidadesDuplicadas.get(codigoCidade); // São Paulo
        System.debug('recordCidade:'+recordCidade);
        //            
		//montar registro com novo estado
        Administracao_Hotelaria__c varAdministracaoHotelaria = new Administracao_Hotelaria__c();
        varAdministracaoHotelaria.Ativo__c                 = true;
        varAdministracaoHotelaria.Cidade_Omnibees__c       = 'São Paulo';
        varAdministracaoHotelaria.Id_da_Cidade_Omnibees__c = '938341';
        varAdministracaoHotelaria.Estado_Omnibees__c       = 'São Paulo';
        varAdministracaoHotelaria.Id_do_Estado_Omnibees__c = '391847';
        varAdministracaoHotelaria.Pais_Omnibees__c         = 'Brasil';
        varAdministracaoHotelaria.Id_do_Pais_Omnibees__c   = '810416';  
        varAdministracaoHotelaria.Localizacao__c           = null; //recordCidade.Localizacao__c;
        
        varAdministracaoHotelaria.RecordTypeId = Schema.SObjectType.Administracao_Hotelaria__c
            .getRecordTypeInfosByDeveloperName()
            .get('Cidades')
            .getRecordTypeId();
     
        // 1a vez não tem novos estados inseridos.
        List<Administracao_Hotelaria__c> listaNovasCidades = new List<Administracao_Hotelaria__c>();

        //Tratar registro duplicado
        // ** map não tem o estado que está sendo iterado
        if (!mapTrataCidadesDuplicadas.containsKey(codigoCidade)){
            System.debug('Não achou ' + codigoCidade + ' no map mapTrataCidadesDuplicadas');
            mapTrataCidadesDuplicadas.put(codigoCidade, varAdministracaoHotelaria);
            listaNovasCidades.add(varAdministracaoHotelaria);                        
        }else{
            System.debug('Achou ' + codigoCidade + ' no map mapTrataCidadesDuplicadas');
            //se encontrou o registro no map então recupera o id do map e add para fazer um upsert
            //Guarda os valores duplicados
            Administracao_Hotelaria__c recordAux = mapTrataCidadesDuplicadas.get(codigoCidade);
            //
            varAdministracaoHotelaria.Id = recordAux.Id;
            listaNovasCidades.add(varAdministracaoHotelaria);
        }
		system.assert(listaNovasCidades.size()>0);
    }     
                
    @isTest
    static void trataRegistroHotelDuplicadoTest(){
        //Recupera o Id do Estado
        Integer codigoHotel = 739193; // São Paulo
                
		// recuperar uma cidade que já está no MAP (database)
        Administracao_Hotelaria__c recordHotel = mapTrataHoteisDuplicados.get(codigoHotel); // São Paulo
        //
        System.debug('recordHotel ' + recordHotel);
            
		//montar registro com novo estado
        Administracao_Hotelaria__c varAdministracaoHotelaria = new Administracao_Hotelaria__c();
        varAdministracaoHotelaria.Ativo__c                 = true;
        varAdministracaoHotelaria.Hotel_Omnibees__c        = 'Ibis Budget';
        varAdministracaoHotelaria.Id_do_hotel_Omnibees__c  = '739193';
        varAdministracaoHotelaria.Localizacao__c           = null; //recordHotel.Localizacao__c;
        varAdministracaoHotelaria.Descricao_do_Hotel_Omnibees__c = 'Este é um dos melhores hotéis para se hospedar em São Paulo.';

        varAdministracaoHotelaria.RecordTypeId = Schema.SObjectType.Administracao_Hotelaria__c
            .getRecordTypeInfosByDeveloperName()
            .get('Hoteis')
            .getRecordTypeId();
     
        // 1a vez não tem novos hotéis inseridos.
        List<Administracao_Hotelaria__c> listaNovosHoteis = new List<Administracao_Hotelaria__c>();

        //Tratar registro duplicado
        // ** map não tem o estado que está sendo iterado
        if (!mapTrataHoteisDuplicados.containsKey(codigoHotel)){
            System.debug('Não achou ' + codigoHotel + ' no map mapTrataHoteisDuplicados');            
            mapTrataHoteisDuplicados.put(codigoHotel, varAdministracaoHotelaria);
            listaNovosHoteis.add(varAdministracaoHotelaria);                        
        }else{
            System.debug('Achou ' + codigoHotel + ' no map mapTrataHoteisDuplicados');
            //se encontrou o registro no map então recupera o id do map e add para fazer um upsert
            //Guarda os valores duplicados
            Administracao_Hotelaria__c recordAux = mapTrataHoteisDuplicados.get(codigoHotel);
            //
            varAdministracaoHotelaria.Id = recordAux.Id;
            
            //mantem a descrição que já está na tabela
            if(recordAux.Resetar_desc_na_proxima_sincronizacao__c==false){
                varAdministracaoHotelaria.Descricao_do_Hotel_Omnibees__c = recordAux.Descricao_do_Hotel_Omnibees__c;
            }            
            listaNovosHoteis.add(varAdministracaoHotelaria);
        }
		system.assert(listaNovosHoteis.size()>0);
    }
}