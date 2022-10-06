/* -------------------------------------------------------------------------
* Autor....: Guilherme Kaiser - Deloitte
* Data.....: 24/08/2022
* Objetivo.: Busca Internacional dos Estados de cada Pais
* OS 2397844 - Omnibees - Sincronização de Cidades e Hotéis Internacionais
*  -------------------------------------------------------------------------
*/ 
public without sharing class BatchInternationalStates implements Database.Batchable<sObject>, Database.AllowsCallouts, Schedulable{
    
    private Log log;
    private List<Object> listObjects;  
	public AdministracaoHotelariaRepository administracaoHotelariaRepository;
    public class BatchInternationalStatesException extends Exception {}    
    
    Map<Integer, Administracao_Hotelaria__c> mapTrataEstadosDuplicados = new Map<Integer, Administracao_Hotelaria__c>();



    public List<Administracao_Hotelaria__c> start(Database.BatchableContext bc) {
        System.debug('Start =====================');
        return new administracaoHotelariaRepository().obterPaisesAtivos();
    }

    public void execute(Database.BatchableContext bc, List<Administracao_Hotelaria__c> listContries) {  
        
        System.debug('Execute =====================');
        
		AdministracaoHotelariaRepository administracaoHotelariaRepository;
        List<Administracao_Hotelaria__c> listNewEstates = new List<Administracao_Hotelaria__c>();   
                
 		preparaMapEstadosDedup();
                        
        for(Administracao_Hotelaria__c country : listContries) {
            Id     countryRecordId= country.Id;
            String countryId      = country.Id_do_pais_Omnibees__c;
            String countryName    = country.Pais_Omnibees__c;
            
           	String retornoEstados = BatchInternationalHotelsGetStates.sendGetStatesList(countryId);
            
            //System.debug('retornoEstados: '+ retornoEstados);
            
            if(retornoEstados!= null) {

                Map<String, Object> mapBody = (Map<String, Object>) JSON.deserializeUntyped(retornoEstados);
                Map<String, Object> mapPositionsType  = (Map<String, Object>) mapBody.get('PositionsType');            
                
                List<Object> listaPosicao = (List<Object>) mapPositionsType.get('Positions');
                                              
                for(Object state : (List<Object>) listaPosicao) {
                    Map<String, Object> mapPosicao = (Map<String, Object>) state;
                    
                    Integer stateId = Integer.valueOf(mapPosicao.get('Code'));
                    
                    Administracao_Hotelaria__c varAdministracaoHotelaria = montaRegistro (countryId, countryName, countryRecordId, mapPosicao);
                                       
                    listNewEstates = trataRegistroDuplicado(stateId, varAdministracaoHotelaria, listNewEstates );
				}                                             
   			}
	   	}
        if(!listNewEstates.isEmpty()){
            try {
                new administracaoHotelariaRepository().inserirOuAtualizarPorCodigoDoEstado(listNewEstates);
            } catch (Exception ex) {
                throw new BatchInternationalStatesException('Não foi possível inserir/atualizar os estados.', ex);
            }
        }
    }

    public void finish(Database.BatchableContext bc) {
        System.debug('Finish =====================');
        if(!Test.isRunningTest()){
            BatchInternationalHotels batchCidadesHoteis = new BatchInternationalHotels();
            //Integer parametroQtdeRegistrosProcessarPorBatchHoteis  = ConfiguracaoEmpresaUtils.obterBatchSizeInternationalHotels();         
            //Id batchIdCidadesHoteis = Database.executeBatch(batchCidadesHoteis,parametroQtdeRegistrosProcessarPorBatchHoteis); 
            Id batchIdCidadesHoteis = Database.executeBatch(batchCidadesHoteis,2); 
        }
    }

    public void execute(SchedulableContext sc) {
        if(!Test.isRunningTest()){        
            //Integer parametroQtdeRegistrosProcessarPorBatchEstados = ConfiguracaoEmpresaUtils.obterBatchSizeInternationalStates();        
            //Database.executeBatch(this, parametroQtdeRegistrosProcessarPorBatchEstados);
            Database.executeBatch(this, 4);
        }
    }
    
    public void preparaMapEstadosDedup(){   
        
        List<Administracao_Hotelaria__c> lstEstadosAtivos = new administracaoHotelariaRepository().obterEstadosAtivos();
        
        for(Administracao_Hotelaria__c estado : lstEstadosAtivos) {
            this.mapTrataEstadosDuplicados.put(Integer.valueOf(estado.Id_do_Estado_Omnibees__c), estado);
        }
    }
    
    public Administracao_Hotelaria__c montaRegistro(String countryId,String countryName, Id countryRecordId, Map<String, Object> mapPosicao) {
        
        Administracao_Hotelaria__c varAdministracaoHotelaria = new Administracao_Hotelaria__c();
        varAdministracaoHotelaria.Id_do_pais_Omnibees__c	 = countryId;
        varAdministracaoHotelaria.Pais_Omnibees__c		  	 = countryName;
        varAdministracaoHotelaria.Id_do_Estado_Omnibees__c   = String.valueOf(mapPosicao.get('Code'));
        varAdministracaoHotelaria.Estado_Omnibees__c         = String.ValueOf(mapPosicao.get('Name'));
        varAdministracaoHotelaria.RecordTypeId               = AdministracaoHotelariaTipoDeRegistro.ESTADOS; 
        varAdministracaoHotelaria.Localizacao__c             = countryRecordId; //recordid do País
        
        return varAdministracaoHotelaria;
    }
        
    public List<Administracao_Hotelaria__c> trataRegistroDuplicado(Integer stateId, Administracao_Hotelaria__c varAdministracaoHotelaria, List<Administracao_Hotelaria__c> listNewEstates){
        //Tratar registro duplicado
        // ** map não tem o estado que está sendo iterado
        if (!this.mapTrataEstadosDuplicados.containsKey(stateId)){
            this.mapTrataEstadosDuplicados.put(stateId, varAdministracaoHotelaria);
            listNewEstates.add(varAdministracaoHotelaria);                        
        }else{
            //se encontrou o registro no map então recupera o id do map e add para fazer um upsert
            //Guarda os valores duplicados
            Administracao_Hotelaria__c recordAux = this.mapTrataEstadosDuplicados.get(stateId);
            //
            varAdministracaoHotelaria.Id = recordAux.Id;
            listNewEstates.add(varAdministracaoHotelaria);
        }
        return listNewEstates;
    }
}