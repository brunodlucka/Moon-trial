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
        return new administracaoHotelariaRepository().obterPaisesAtivos();
    }

    public void execute(Database.BatchableContext bc, List<Administracao_Hotelaria__c> listContries) {
        AdministracaoHotelariaRepository administracaoHotelariaRepository;
        List<Administracao_Hotelaria__c> listNewEstates = new List<Administracao_Hotelaria__c>();
         preparaMapEstadosDedup();

        for(Administracao_Hotelaria__c country : listContries) {
            Id     countryRecordId= country.Id;
            String countryId      = country.Id_do_pais_Omnibees__c;
            String countryName    = country.Pais_Omnibees__c;

               String retornoEstados = BatchInternationalHotelsGetStates.sendGetStatesList(countryId);

            if(retornoEstados == null) { continue; }

            Map<String, Object> mapBody;
            Map<String, Object> mapPositionsType;
            List<Object> listaPosicao;

            try {
                mapBody          = (Map<String, Object>) JSON.deserializeUntyped(retornoEstados);
                mapPositionsType = (Map<String, Object>) mapBody.get('PositionsType');
                listaPosicao     = (List<Object>) mapPositionsType.get('Positions');
            } catch (Exception exParse) {
                continue;
            }

            for(Object state : (List<Object>) listaPosicao) {
                Map<String, Object> mapPosicao = (Map<String, Object>) state;

                Integer stateId = Integer.valueOf(mapPosicao.get('Code'));

                Administracao_Hotelaria__c varAdministracaoHotelaria = montaRegistro (countryId, countryName, countryRecordId, mapPosicao);

                listNewEstates = trataRegistroDuplicado(stateId, varAdministracaoHotelaria, listNewEstates );
            }
           }
        if(!listNewEstates.isEmpty()){
            try {
                new administracaoHotelariaRepository().inserirOuAtualizarPorCodigoDoEstado(listNewEstates);
            } catch (Exception ex) {
                new Log().excecao(ex);
                throw new BatchInternationalStatesException('Não foi possível inserir/atualizar os estados.', ex);
            }
        }
    }

    public void finish(Database.BatchableContext bc) {
        if(!Test.isRunningTest()){
            BatchInternationalHotels batchCidadesHoteis = new BatchInternationalHotels();
            Id batchIdCidadesHoteis = Database.executeBatch(batchCidadesHoteis,2);
        }
    }

    public void execute(SchedulableContext sc) {
        if(!Test.isRunningTest()){
            Database.executeBatch(this, 4);
        }
    }

    public void preparaMapEstadosDedup(){
        List<Administracao_Hotelaria__c> lstEstadosAtivos = new administracaoHotelariaRepository().obterEstados();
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
        varAdministracaoHotelaria.Localizacao__c             = countryRecordId;

        return varAdministracaoHotelaria;
    }

    public List<Administracao_Hotelaria__c> trataRegistroDuplicado(Integer stateId, Administracao_Hotelaria__c varAdministracaoHotelaria, List<Administracao_Hotelaria__c> listNewEstates){
        if (!this.mapTrataEstadosDuplicados.containsKey(stateId)){
            this.mapTrataEstadosDuplicados.put(stateId, varAdministracaoHotelaria);
            listNewEstates.add(varAdministracaoHotelaria);
        }else{
            Administracao_Hotelaria__c recordAux = this.mapTrataEstadosDuplicados.get(stateId);
            varAdministracaoHotelaria.Id = recordAux.Id;
            listNewEstates.add(varAdministracaoHotelaria);
        }
        return listNewEstates;
    }
}