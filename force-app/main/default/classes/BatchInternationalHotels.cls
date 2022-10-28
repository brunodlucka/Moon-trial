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
        List<Administracao_Hotelaria__c> lstEstadosAtivos = new administracaoHotelariaRepository().obterEstadosAtivos();
        return lstEstadosAtivos;
    }

    public void execute(Database.BatchableContext bc, List<Administracao_Hotelaria__c> lstEstadosAtivos) {
        preparaMapCidadesDedup();
        preparaMapHoteisDedup();

        administracaoHotelariaFactory = new AdministracaoHotelariaFactory();
        List<Administracao_Hotelaria__c> listaCidades = new List<Administracao_Hotelaria__c>();
        List<Administracao_Hotelaria__c> listaHoteis  = new List<Administracao_Hotelaria__c>();

        for (Administracao_Hotelaria__c state : lstEstadosAtivos) {

            String  recordIdEstado = state.Id;
            Integer codigoPais     = Integer.valueOf(state.Id_do_pais_Omnibees__c);
            Integer codigoEstado   = Integer.valueOf(state.Id_do_Estado_Omnibees__c);
            String  nomePais       = state.Pais_Omnibees__c;
            String  nomeEstado     = state.Estado_Omnibees__c;
            try{
                BatchInternationalHotelsGetHotels callout = new BatchInternationalHotelsGetHotels();
                PesquisarHoteisCalloutOmnibees.PesquisarHoteisRespostaOmnibees respostaDePesquisaDeHoteis = callout.send(codigoEstado);

                if(respostaDePesquisaDeHoteis!= null){
                    List<PropriedadeOmnibees> propriedades = respostaDePesquisaDeHoteis.obterPropriedades();
                    if (!propriedades.isEmpty()) {
                        listaCidades = criarCidadesSemDuplicacoes(propriedades, recordIdEstado, listaCidades);
                        listaHoteis = criarHoteis(propriedades, listaCidades, String.valueOf(codigoEstado), listaHoteis);
                    }else{
                        listaEstadosSemCidades.add(state);
                    }
                }
            } catch (Exception ex) {
                    new Log().excecao(ex);
            }
        }

        if(!listaCidades.isEmpty()){
            try {
                new administracaoHotelariaRepository().inserirOuAtualizarPorCodigoDaCidade(listaCidades);
                listaHoteis = atualizaLocalizacaoHotel(listaCidades,listaHoteis);
                new administracaoHotelariaRepository().inserirOuAtualizarPorCodigoDoHotel(listaHoteis);

            } catch (Exception ex) {
                new Log().excecao(ex);
                throw new BatchInternationalHotelsException(ex.getStackTraceString());
            }
        }
    }

    public void finish(Database.BatchableContext bc) {
        if(!Test.isRunningTest()){
            BatchEmailAmenidadesHoteis batchEmailAmenidadesHoteis = new BatchEmailAmenidadesHoteis();
            Id batchId = Database.executeBatch(batchEmailAmenidadesHoteis,1);
        }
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
        String obterCEPDoHotel();
        String obterNomeDaCidade();
        Integer obterCodigoDaCidade();
        String obterNomeDoEstado();
        Integer obterCodigoDoEstado();
        String obterNomeDoPais();
        Integer obterCodigoDoPais();

        List<PesquisarHoteisCalloutOmnibees.ContactNumbers> obterContatos();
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

        for (Administracao_Hotelaria__c hotel : listaHoteis) {
            Integer codigoDaCidade = Integer.valueOf(hotel.Id_da_Cidade_Omnibees__c);

            if(codigoDaCidade!=null){
                if (mapCidadesPorCodigoCidade.containsKey(codigoDaCidade)) {
                    Administracao_Hotelaria__c recordCidade = mapCidadesPorCodigoCidade.get(codigoDaCidade);

                    hotel.Localizacao__c = recordCidade.Id;
                    hotel.Id_da_Cidade_Omnibees__c = '';
                    hotel.Id_do_Estado_Omnibees__c = '';
                    hotel.Id_do_Pais_Omnibees__c   = '';
                    hotel.Cidade_Omnibees__c       = '';
                    hotel.Estado_Omnibees__c       = '';
                    hotel.Pais_Omnibees__c         = '';
                    listaNovaHoteis.add(hotel);
                }
            }
        }
    return listaNovaHoteis;
    }

    public List<Administracao_Hotelaria__c> trataRegistroCidadeDuplicado(Integer codigoCidade, Administracao_Hotelaria__c varAdministracaoHotelaria, List<Administracao_Hotelaria__c> listaNovasCidades){
        if (!this.mapTrataCidadesDuplicadas.containsKey(codigoCidade)){
            this.mapTrataCidadesDuplicadas.put(codigoCidade, varAdministracaoHotelaria);
            listaNovasCidades.add(varAdministracaoHotelaria);
        }else{
            Administracao_Hotelaria__c recordAux = this.mapTrataCidadesDuplicadas.get(codigoCidade);
            varAdministracaoHotelaria.Id = recordAux.Id;
            listaNovasCidades.add(varAdministracaoHotelaria);
        }
        return listaNovasCidades;
    }

    public List<Administracao_Hotelaria__c> trataRegistroHotelDuplicado(Integer codigoHotel, Administracao_Hotelaria__c varAdministracaoHotelaria, List<Administracao_Hotelaria__c> listaNovosHoteis){
        if (!this.mapTrataHoteisDuplicados.containsKey(codigoHotel)){
            varAdministracaoHotelaria.Pendente_Sincronizacao_SAP__c = true;
            varAdministracaoHotelaria.Registro_inserido_SAP__c      = false;
            this.mapTrataHoteisDuplicados.put(codigoHotel, varAdministracaoHotelaria);
            listaNovosHoteis.add(varAdministracaoHotelaria);
        }else{
            Administracao_Hotelaria__c recordAux = this.mapTrataHoteisDuplicados.get(codigoHotel);
            varAdministracaoHotelaria.Id = recordAux.Id;

            if( varAdministracaoHotelaria.Hotel_Omnibees__c             != recordAux.Hotel_Omnibees__c             ||
                varAdministracaoHotelaria.Id_do_Hotel_Omnibees__c       != recordAux.Id_do_hotel_Omnibees__c       ||
                varAdministracaoHotelaria.Telefone_contato_1__c         != recordAux.Telefone_contato_1__c         ||
                varAdministracaoHotelaria.Telefone_contato_2__c         != recordAux.Telefone_contato_2__c         ||
                varAdministracaoHotelaria.Endereco_do_hotel_Omnibees__c != recordAux.Endereco_do_hotel_Omnibees__c ||
                varAdministracaoHotelaria.CEP_hotel_Omnibees__c         != recordAux.CEP_hotel_Omnibees__c         ||
                varAdministracaoHotelaria.Cidade_Omnibees__c            != recordAux.Localizacao__r.Cidade_Omnibees__c            ||
                varAdministracaoHotelaria.Id_da_Cidade_Omnibees__c      != recordAux.Localizacao__r.Id_da_Cidade_Omnibees__c      ||
                varAdministracaoHotelaria.Estado_Omnibees__c            != recordAux.Localizacao__r.Localizacao__r.Estado_Omnibees__c            ||
                varAdministracaoHotelaria.Id_do_Estado_Omnibees__c      != recordAux.Localizacao__r.Localizacao__r.Id_do_Estado_Omnibees__c      ||
                varAdministracaoHotelaria.Pais_Omnibees__c              != recordAux.Localizacao__r.Localizacao__r.Localizacao__r.Pais_Omnibees__c    ||
                varAdministracaoHotelaria.Id_do_Pais_Omnibees__c        != recordAux.Localizacao__r.Localizacao__r.Localizacao__r.Id_do_Pais_Omnibees__c){
                varAdministracaoHotelaria.Pendente_Sincronizacao_SAP__c = true;
            }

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
        for (PropriedadeOmnibees propriedade : propriedades) {
            String idDaCidade = String.valueOf(propriedade.obterCodigoDaCidade());
            Administracao_Hotelaria__c administracaoHotelaria = administracaoHotelariaFactory.criarHotel(propriedade, idDaCidade);
            listaHoteis = trataRegistroHotelDuplicado(Integer.valueOf(propriedade.obterCodigoDoHotel()), administracaoHotelaria, listaHoteis );
        }
        return listaHoteis;
    }

    private List<Administracao_Hotelaria__c> criarCidadesSemDuplicacoes (List<PropriedadeOmnibees> propriedades, String recordIdEstado, List<Administracao_Hotelaria__c> cidades ) {

        for (PropriedadeOmnibees propriedade : filtrarPropriedadesComCidadesDuplicadas(propriedades)) {
            Administracao_Hotelaria__c administracaoHotelaria = administracaoHotelariaFactory.criarCidade(propriedade, recordIdEstado);
            cidades = trataRegistroCidadeDuplicado(Integer.valueOf(propriedade.obterCodigoDaCidade()), administracaoHotelaria, cidades );
        }
        return cidades;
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

            administracaoHotelaria.Id_da_Cidade_Omnibees__c       = idDaCidade;
            administracaoHotelaria.Id_do_Estado_Omnibees__c       = String.valueOf(propriedade.obterCodigoDoEstado());
            administracaoHotelaria.Id_do_Pais_Omnibees__c         = String.valueOf(propriedade.obterCodigoDoPais());
            administracaoHotelaria.Cidade_Omnibees__c             = propriedade.obterNomeDaCidade();
            administracaoHotelaria.Estado_Omnibees__c             = propriedade.obterNomeDoEstado();
            administracaoHotelaria.Pais_Omnibees__c               = propriedade.obterNomeDoPais();
            administracaoHotelaria.Hotel_Omnibees__c              = propriedade.obterNomeDoHotel();
            administracaoHotelaria.Id_do_hotel_Omnibees__c        = String.valueOf(propriedade.obterCodigoDoHotel());
            administracaoHotelaria.Descricao_do_Hotel_Omnibees__c = propriedade.obterDescricaoDoHotel();
            administracaoHotelaria.Endereco_do_hotel_Omnibees__c  = propriedade.obterEnderecoHotel();
            administracaoHotelaria.CEP_hotel_Omnibees__c          = propriedade.obterCEPDoHotel();
            administracaoHotelaria.RecordTypeId                   = AdministracaoHotelariaTipoDeRegistro.HOTEIS;

            List<PesquisarHoteisCalloutOmnibees.ContactNumbers> listaContatos = propriedade.obterContatos();
            Integer index = 0;

            for(PesquisarHoteisCalloutOmnibees.ContactNumbers contato : listaContatos ){
                switch on index {
                    when 0 { administracaoHotelaria.Telefone_contato_1__c          = contato.PhoneNumber;}
                    when 1 { administracaoHotelaria.Telefone_contato_2__c          = contato.PhoneNumber;}
                }
                index++;
            }
            return administracaoHotelaria;
        }
    }
}