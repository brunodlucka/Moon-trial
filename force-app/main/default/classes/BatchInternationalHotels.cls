/* -------------------------------------------------------------------------
* Autor....: Guilherme Kaiser - Deloitte
* Data.....: 24/08/2022
* Objetivo.: Busca Internacional dos Estados de cada Pais
* OS 2397844 - Omnibees - Sincronização de Cidades e Hotéis Internacionais
*  -------------------------------------------------------------------------
*/ 
public without sharing class BatchInternationalHotels implements Database.Batchable<sObject>, Database.AllowsCallouts, Schedulable{
    
    private Log log;
    private Administracao_Hotelaria__c state;
	private PesquisarHoteisCalloutOmnibees pesquisarHoteisCalloutOmnibees;    	
    private AdministracaoHotelariaFactory administracaoHotelariaFactory;  
    private AdministracaoHotelariaRepository administracaoHotelariaRepository;   
    public class BatchInternationalHotelsException extends Exception {}            

    Map<Integer, Administracao_Hotelaria__c> mapTrataCidadesDuplicadas = new Map<Integer, Administracao_Hotelaria__c>();
    Map<Integer, Administracao_Hotelaria__c> mapTrataHoteisDuplicados  = new Map<Integer, Administracao_Hotelaria__c>();    

    List<Administracao_Hotelaria__c> listaEstadosSemCidades  = new List<Administracao_Hotelaria__c>();    

    public List<Administracao_Hotelaria__c> start(Database.BatchableContext bc) {
        System.debug('Start =====================');

        List<Administracao_Hotelaria__c> lstEstadosAtivos = new administracaoHotelariaRepository().obterEstadosAtivos();

        return lstEstadosAtivos;
    }    

    public void execute(Database.BatchableContext bc, List<Administracao_Hotelaria__c> lstEstadosAtivos) {  
        System.debug('Execute =====================');
   
        preparaMapCidadesDedup();
        preparaMapHoteisDedup();

        administracaoHotelariaFactory = new AdministracaoHotelariaFactory();
        List<Administracao_Hotelaria__c> listaCidades = new List<Administracao_Hotelaria__c>();
        List<Administracao_Hotelaria__c> listaHoteis  = new List<Administracao_Hotelaria__c>();

        for (Administracao_Hotelaria__c state : lstEstadosAtivos) {

            String  recordIdEstado = state.Id;   // Id do registro de estado que foi passado para processamento
            Integer codigoPais     = Integer.valueOf(state.Id_do_pais_Omnibees__c);
            Integer codigoEstado   = Integer.valueOf(state.Id_do_Estado_Omnibees__c);
            String  nomePais       = state.Pais_Omnibees__c;
            String  nomeEstado     = state.Estado_Omnibees__c;

            // system.debug(Json.serializePretty(state));
            // system.debug('============ Parâmetros de entrada ============');
            // system.debug('Id ......................:'+ state.Id);
            // system.debug('Id_do_pais_Omnibees__c ..:'+ codigoPais);
            // system.debug('Id_do_estado_Omnibees__c.:'+ codigoEstado);
            // system.debug('Pais_Omnibees__c ........:'+ nomePais);
            // system.debug('Estado_Omnibees__c ......:'+ nomeEstado);
            // system.debug('==============================================');
    
            try{
                BatchInternationalHotelsGetHotels callout = new BatchInternationalHotelsGetHotels();
                PesquisarHoteisCalloutOmnibees.PesquisarHoteisRespostaOmnibees respostaDePesquisaDeHoteis = callout.send(codigoEstado);

                // system.debug('=============== Retorno Serviço ==============');
                // system.debug(JSON.serializePretty(respostaDePesquisaDeHoteis));
                // system.debug('==============================================');
                
                if(respostaDePesquisaDeHoteis!= null){

                    List<PropriedadeOmnibees> propriedades = respostaDePesquisaDeHoteis.obterPropriedades();

                    // system.debug('=============== obterPropriedades ==============');                
                    // system.debug('propriedades.isEmpty: ' +  propriedades.isEmpty());                   
                    // system.debug('propriedades: ' +  respostaDePesquisaDeHoteis.obterPropriedades());
                    // system.debug('================================================'); 

                    if (!propriedades.isEmpty()) {
                        listaCidades = criarCidadesSemDuplicacoes(propriedades, recordIdEstado, listaCidades);
                                
                        listaHoteis = criarHoteis(propriedades, listaCidades, String.valueOf(codigoEstado), listaHoteis);
                    }else{
                        listaEstadosSemCidades.add(state);
                    }
                }
            } catch (Exception ex) {
                    log.excecao(ex);
            }
        }
        if(!listaEstadosSemCidades.isEmpty()){
            system.debug('=============== Estados Sem Cidades ===============');                        
            for(Administracao_Hotelaria__c estadoSemRetorno : listaEstadosSemCidades){
                system.debug('Id ......................:'+ estadoSemRetorno.Id);
                system.debug('Id_do_pais_Omnibees__c ..:'+ estadoSemRetorno.Id_do_pais_Omnibees__c);
                system.debug('Id_do_estado_Omnibees__c.:'+ estadoSemRetorno.Id_do_Estado_Omnibees__c);
                system.debug('Pais_Omnibees__c ........:'+ estadoSemRetorno.Pais_Omnibees__c);
                system.debug('Estado_Omnibees__c ......:'+ estadoSemRetorno.Estado_Omnibees__c);
                system.debug('===================================================');
            }
        }

        if(!listaCidades.isEmpty()){
            try {
                new administracaoHotelariaRepository().inserirOuAtualizarPorCodigoDaCidade(listaCidades);

                // system.debug('==============  VERIFICA SE TEM ID =====================================');
                // system.debug(JSON.serializePretty(listaCidades));
                 listaHoteis = atualizaLocalizacaoHotel(listaCidades,listaHoteis);

                new administracaoHotelariaRepository().inserirOuAtualizarPorCodigoDoHotel(listaHoteis);
            } catch (Exception ex) {
                log.excecao(ex);
                throw new BatchInternationalHotelsException(ex.getStackTraceString());
            }
        }
    }

    public void finish(Database.BatchableContext bc) {
        System.debug('Finish =====================');
    }     

    public void execute(SchedulableContext sc) {
        Database.executeBatch(this, 2);
    }    

    public interface PesquisarHoteisCalloutOmnibees {
        void salvarLog();
        PesquisarHoteisRespostaOmnibees pesquisarPorCodigoDoEstado(Integer codigoDoEstado);
    }

    public interface PesquisarHoteisRespostaOmnibees {
        List<PropriedadeOmnibees> obterPropriedades();
    }    

    public interface PropriedadeOmnibees {
        String obterNomeDoHotel();
        String obterDescricaoDoHotel();
        Integer obterCodigoDoHotel();
        String obterEnderecoHotel();

        String obterNomeDaCidade();
        Integer obterCodigoDaCidade();

        String obterNomeDoEstado();
        Integer obterCodigoDoEstado();

        String obterNomeDoPais();
        Integer obterCodigoDoPais();
    }  
    
    public void preparaMapCidadesDedup(){
       
        List<Administracao_Hotelaria__c> lstCidadesAtivas = new administracaoHotelariaRepository().obterCidadesAtivasPorEstado();
       
        for(Administracao_Hotelaria__c cidade : lstCidadesAtivas) {
            this.mapTrataCidadesDuplicadas.put(Integer.valueOf(cidade.Id_da_Cidade_Omnibees__c), cidade);
        }
    }

    public void preparaMapHoteisDedup(){
        
        List<Administracao_Hotelaria__c> lstHoteisAtivos = new administracaoHotelariaRepository().obterHoteisAtivosPorCidades();
        
        for(Administracao_Hotelaria__c hotel : lstHoteisAtivos) {
            this.mapTrataHoteisDuplicados.put(Integer.valueOf(hotel.Id_do_hotel_Omnibees__c), hotel);
        }
    }    

    public List<Administracao_Hotelaria__c> atualizaLocalizacaoHotel(List<Administracao_Hotelaria__c> listaCidades, List<Administracao_Hotelaria__c> listaHoteis){
        Map<Integer, Administracao_Hotelaria__c> mapCidadesPorCodigoCidade = new Map<Integer, Administracao_Hotelaria__c>();

        for(Administracao_Hotelaria__c cidade : listaCidades ){
            mapCidadesPorCodigoCidade.put(Integer.valueOf(cidade.Id_da_Cidade_Omnibees__c),cidade);
        }

        List<Administracao_Hotelaria__c> listaNovaHoteis  = new List<Administracao_Hotelaria__c>();        

        //system.debug('listaHoteis.size() :' + listaHoteis.size());

        for (Administracao_Hotelaria__c hotel : listaHoteis) {
            Integer codigoDaCidade = Integer.valueOf(hotel.Id_da_Cidade_Omnibees__c);
            system.debug('codigoDaCidade: '+ codigoDaCidade);
            system.debug('hotel: '+ hotel);

            if(codigoDaCidade!=null){
                if (mapCidadesPorCodigoCidade.containsKey(codigoDaCidade)) {
                    system.debug('encontrou o codigo da cidade no mapCidadesPorCodigoCidade '+ codigoDaCidade);
                    Administracao_Hotelaria__c recordCidade = mapCidadesPorCodigoCidade.get(codigoDaCidade);
                    //
                    system.debug('recordCidade '+ recordCidade);
                    system.debug('recordCidade.Id '+ recordCidade.Id);

                    hotel.Localizacao__c = recordCidade.Id;
                    hotel.Id_da_Cidade_Omnibees__c = ''; //Limpa Referencia usada para recuperar a localização da Cidade do Hotel
                    listaNovaHoteis.add(hotel);
                }
            }
        }
    return listaNovaHoteis;
    }

    public List<Administracao_Hotelaria__c> trataRegistroCidadeDuplicado(Integer codigoCidade, Administracao_Hotelaria__c varAdministracaoHotelaria, List<Administracao_Hotelaria__c> listaNovasCidades){
        //Tratar registro duplicado
        // ** map não tem o estado que está sendo iterado
        if (!this.mapTrataCidadesDuplicadas.containsKey(codigoCidade)){
            this.mapTrataCidadesDuplicadas.put(codigoCidade, varAdministracaoHotelaria);
            listaNovasCidades.add(varAdministracaoHotelaria);                        
        }else{
            //se encontrou o registro no map então recupera o id do map e add para fazer um upsert
            //Guarda os valores duplicados
            Administracao_Hotelaria__c recordAux = this.mapTrataCidadesDuplicadas.get(codigoCidade);
            //
            varAdministracaoHotelaria.Id = recordAux.Id;
            listaNovasCidades.add(varAdministracaoHotelaria);
        }
        return listaNovasCidades;
    }

    public List<Administracao_Hotelaria__c> trataRegistroHotelDuplicado(Integer codigoHotel, Administracao_Hotelaria__c varAdministracaoHotelaria, List<Administracao_Hotelaria__c> listaNovosHoteis){
        //Tratar registro duplicado
        // ** map não tem o hotel que está sendo iterado
        if (!this.mapTrataHoteisDuplicados.containsKey(codigoHotel)){
            this.mapTrataHoteisDuplicados.put(codigoHotel, varAdministracaoHotelaria);
            listaNovosHoteis.add(varAdministracaoHotelaria);
        }else{
            //se encontrou o registro no map então recupera o id do map e add para fazer um upsert
            //Guarda os valores duplicados
            Administracao_Hotelaria__c recordAux = this.mapTrataHoteisDuplicados.get(codigoHotel);
            //
            varAdministracaoHotelaria.Id = recordAux.Id;

            //mantem a descrição que já está na tabela
            if(recordAux.Resetar_desc_na_proxima_sincronizacao__c==false){
                varAdministracaoHotelaria.Descricao_do_Hotel_Omnibees__c = recordAux.Descricao_do_Hotel_Omnibees__c;
            }
            listaNovosHoteis.add(varAdministracaoHotelaria);
        }
        return listaNovosHoteis;
    }    

    private List<PropriedadeOmnibees> filtrarPropriedadesComCidadesDuplicadas (List<PropriedadeOmnibees> propriedades) {
        Map<Integer, PropriedadeOmnibees> propriedadesPorCodigoDaCidade = new Map<Integer, PropriedadeOmnibees>();

        for (PropriedadeOmnibees propriedade : propriedades) {
            Integer codigoDaCidade = propriedade.obterCodigoDaCidade();

            if (!propriedadesPorCodigoDaCidade.containsKey(codigoDaCidade)) {
                propriedadesPorCodigoDaCidade.put(codigoDaCidade, propriedade);
            }
        }

        return propriedadesPorCodigoDaCidade.values();
    }
    
    private List<Administracao_Hotelaria__c> criarHoteis (
        List<PropriedadeOmnibees> propriedades,
        List<Administracao_Hotelaria__c> listaCidades,
        String codigoEstado,
        List<Administracao_Hotelaria__c> listaHoteis
    ) {
        Map<Integer, Id> idsDeCidadePorCodigo = criarMapaDeIdsDeCidadePorCodigo(listaCidades);  //verificar
        
        for (PropriedadeOmnibees propriedade : propriedades) {
            //String idDaCidade = idsDeCidadePorCodigo.get(propriedade.obterCodigoDaCidade());
            String idDaCidade = String.valueOf(propriedade.obterCodigoDaCidade());
            System.debug('idDaCidade: '+ idDaCidade);
            
            Administracao_Hotelaria__c administracaoHotelaria = administracaoHotelariaFactory.criarHotel(propriedade, idDaCidade);

            listaHoteis = trataRegistroHotelDuplicado(Integer.valueOf(propriedade.obterCodigoDoHotel()), administracaoHotelaria, listaHoteis );            
        }
        system.debug('hoteis: '+ Json.serializePretty(listaHoteis));
        return listaHoteis;
    }
    
    private List<Administracao_Hotelaria__c> criarCidadesSemDuplicacoes (List<PropriedadeOmnibees> propriedades, String recordIdEstado, List<Administracao_Hotelaria__c> cidades ) {

        for (PropriedadeOmnibees propriedade : filtrarPropriedadesComCidadesDuplicadas(propriedades)) {

            Administracao_Hotelaria__c administracaoHotelaria = administracaoHotelariaFactory.criarCidade(propriedade, recordIdEstado);

            cidades = trataRegistroCidadeDuplicado(Integer.valueOf(propriedade.obterCodigoDaCidade()), administracaoHotelaria, cidades );
        }
        //system.debug('cidades: '+ Json.serializePretty(cidades));

        return cidades;
    }
    
    private Map<Integer, Id> criarMapaDeIdsDeCidadePorCodigo (List<Administracao_Hotelaria__c> cidades) {
        Map<Integer, Id> idsDeCidadePorCodigo = new Map<Integer, Id>();
        
        for (Administracao_Hotelaria__c cidade : cidades) {
            Integer codigoDaCidade = Integer.valueOf(cidade.Id_da_Cidade_Omnibees__c);
            
            idsDeCidadePorCodigo.put(codigoDaCidade, cidade.Id);
        }
        
        return idsDeCidadePorCodigo;
    } 
    
    class AdministracaoHotelariaFactory {
        public Administracao_Hotelaria__c criarCidade (PropriedadeOmnibees propriedade, String recordIdEstado) {
            Administracao_Hotelaria__c administracaoHotelaria = new Administracao_Hotelaria__c();

            administracaoHotelaria.Localizacao__c           = recordIdEstado;
            administracaoHotelaria.Cidade_Omnibees__c       = propriedade.obterNomeDaCidade();
            administracaoHotelaria.Id_da_Cidade_Omnibees__c = String.valueOf(propriedade.obterCodigoDaCidade());
            administracaoHotelaria.Estado_Omnibees__c       = String.valueOf(propriedade.obterNomeDoEstado());
            administracaoHotelaria.Id_do_Estado_Omnibees__c = String.valueOf(propriedade.obterCodigoDoEstado());
            administracaoHotelaria.Pais_Omnibees__c         = String.valueOf(propriedade.obterNomeDoPais());
            administracaoHotelaria.Id_do_Pais_Omnibees__c   = String.valueOf(propriedade.obterCodigoDoPais());
            administracaoHotelaria.RecordTypeId             = AdministracaoHotelariaTipoDeRegistro.CIDADES;

            return administracaoHotelaria;
        }

        public Administracao_Hotelaria__c criarHotel (PropriedadeOmnibees propriedade, String idDaCidade) {
            Administracao_Hotelaria__c administracaoHotelaria = new Administracao_Hotelaria__c();

            administracaoHotelaria.Id_da_Cidade_Omnibees__c       = idDaCidade; //Referencia para recuperar a localização da Cidade do Hotel
            administracaoHotelaria.Hotel_Omnibees__c              = propriedade.obterNomeDoHotel();
            administracaoHotelaria.Id_do_hotel_Omnibees__c        = String.valueOf(propriedade.obterCodigoDoHotel());
            administracaoHotelaria.Descricao_do_Hotel_Omnibees__c = propriedade.obterDescricaoDoHotel();
            administracaoHotelaria.Endereco_do_hotel_Omnibees__c  = propriedade.obterEnderecoHotel();
            administracaoHotelaria.RecordTypeId                   = AdministracaoHotelariaTipoDeRegistro.HOTEIS;

            return administracaoHotelaria;
        }
    }
}