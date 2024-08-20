public without sharing class BatchInternationalHotels implements Database.Batchable<sObject>, Database.AllowsCallouts, Schedulable{

    private Log log;
    private Administracao_Hotelaria__c state;
    private PesquisarHoteisCalloutOmnibees pesquisarHoteisCalloutOmnibees;
    private AdministracaoHotelariaFactory administracaoHotelariaFactory;
    private AdministracaoHotelariaRepository administracaoHotelariaRepository;
    public class BatchInternationalHotelsException extends Exception {}

    Map<Integer, Administracao_Hotelaria__c> mapTrataCidadesDuplicadas = new Map<Integer, Administracao_Hotelaria__c>();
    Map<String, Administracao_Hotelaria__c> mapTrataHoteisDuplicados  = new Map<String, Administracao_Hotelaria__c>();
    AdministracaoHotelariaRepository admHotelariaRepo = new AdministracaoHotelariaRepository();

    public List<Administracao_Hotelaria__c> start(Database.BatchableContext bc) {
        List<Administracao_Hotelaria__c> lstEstadosAtivos = admHotelariaRepo.obterEstadosAtivos();
        return lstEstadosAtivos;
    }

    public void execute(Database.BatchableContext bc, List<Administracao_Hotelaria__c> lstEstadosAtivos) {
        try{
            preparaMapCidadesDedup();
            preparaMapHoteisDedup();

            administracaoHotelariaFactory = new AdministracaoHotelariaFactory();
            List<Administracao_Hotelaria__c> listaCidades = new List<Administracao_Hotelaria__c>();
            List<Administracao_Hotelaria__c> listaHoteis  = new List<Administracao_Hotelaria__c>();
            BatchInternationalHotelsGetHotels callout = new BatchInternationalHotelsGetHotels();

            for (Administracao_Hotelaria__c state : lstEstadosAtivos) {

                String  recordIdEstado = state.Id;
                Integer codigoPais     = Integer.valueOf(state.Id_do_pais_Omnibees__c);
                Integer codigoEstado   = Integer.valueOf(state.Id_do_Estado_Omnibees__c);
                String  nomePais       = state.Pais_Omnibees__c;
                String  nomeEstado     = state.Estado_Omnibees__c;
        
                PesquisarHoteisCalloutOmnibees.PesquisarHoteisRespostaOmnibees respostaDePesquisaDeHoteis = callout.send(codigoEstado);

                if(respostaDePesquisaDeHoteis!= null) {
                    List<PropriedadeOmnibees> propriedades = respostaDePesquisaDeHoteis.obterPropriedades();
                    if (!propriedades.isEmpty()) {
                        criarCidadesSemDuplicacoes(propriedades, recordIdEstado, listaCidades);
                        criarHoteis(propriedades, listaHoteis);
                    }
                }
            }

            if(!listaCidades.isEmpty()){
                admHotelariaRepo.inserirOuAtualizarPorCodigoDaCidade(listaCidades);
                listaHoteis = atualizaLocalizacaoHotel(listaCidades, listaHoteis);
                admHotelariaRepo.inserirOuAtualizarPorCodigoDoHotel(listaHoteis);
            }
        } catch (Exception ex) {
            new Log().excecao(ex);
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

    public void preparaMapCidadesDedup(){
        List<Administracao_Hotelaria__c> lstCidadesAtivas = admHotelariaRepo.obterCidadesAtivasPorEstado();
        for(Administracao_Hotelaria__c cidade : lstCidadesAtivas) {
            this.mapTrataCidadesDuplicadas.put(Integer.valueOf(cidade.Id_da_Cidade_Omnibees__c), cidade);
        }
    }

    public void preparaMapHoteisDedup(){
        List<Administracao_Hotelaria__c> lstHoteisAtivos = admHotelariaRepo.obterHoteisAtivosPorCidades();
        for(Administracao_Hotelaria__c hotel : lstHoteisAtivos) {
            this.mapTrataHoteisDuplicados.put(hotel.Id_do_hotel_Omnibees__c, hotel);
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

            if (codigoDaCidade != null && mapCidadesPorCodigoCidade.containsKey(codigoDaCidade)) {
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
        return listaNovaHoteis;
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

    public Administracao_Hotelaria__c trataRegistroCidadeDuplicado(Administracao_Hotelaria__c novaCidade){
        Integer codigoCidade = Integer.valueOf(novaCidade.Id_da_Cidade_Omnibees__c);
        if (!this.mapTrataCidadesDuplicadas.containsKey(codigoCidade)){
            this.mapTrataCidadesDuplicadas.put(codigoCidade, novaCidade);
        }else{
            Administracao_Hotelaria__c cidade = this.mapTrataCidadesDuplicadas.get(codigoCidade);
            novaCidade.Id = cidade.Id;
        }
        return novaCidade;
    }

    public Administracao_Hotelaria__c trataRegistroHotelDuplicado(Administracao_Hotelaria__c novoHotel){
        String codigoHotel = novoHotel.Id_do_hotel_Omnibees__c;
        if (!this.mapTrataHoteisDuplicados.containsKey(codigoHotel)){
            novoHotel.Pendente_Sincronizacao_SAP__c = true;
            novoHotel.Registro_inserido_SAP__c      = false;
            this.mapTrataHoteisDuplicados.put(codigoHotel, novoHotel);
        }else{
            Administracao_Hotelaria__c hotel = this.mapTrataHoteisDuplicados.get(codigoHotel);
            novoHotel.Id = hotel.Id;

            if( novoHotel.Hotel_Omnibees__c             != hotel.Hotel_Omnibees__c             ||
                novoHotel.Id_do_Hotel_Omnibees__c       != hotel.Id_do_hotel_Omnibees__c       ||
                novoHotel.Telefone_contato_1__c         != hotel.Telefone_contato_1__c         ||
                novoHotel.Telefone_contato_2__c         != hotel.Telefone_contato_2__c         ||
                novoHotel.Endereco_do_hotel_Omnibees__c != hotel.Endereco_do_hotel_Omnibees__c ||
                novoHotel.CEP_hotel_Omnibees__c         != hotel.CEP_hotel_Omnibees__c         ||
                novoHotel.Cidade_Omnibees__c            != hotel.Localizacao__r.Cidade_Omnibees__c            ||
                novoHotel.Id_da_Cidade_Omnibees__c      != hotel.Localizacao__r.Id_da_Cidade_Omnibees__c      ||
                novoHotel.Estado_Omnibees__c            != hotel.Localizacao__r.Localizacao__r.Estado_Omnibees__c            ||
                novoHotel.Id_do_Estado_Omnibees__c      != hotel.Localizacao__r.Localizacao__r.Id_do_Estado_Omnibees__c      ||
                novoHotel.Pais_Omnibees__c              != hotel.Localizacao__r.Localizacao__r.Localizacao__r.Pais_Omnibees__c    ||
                novoHotel.Id_do_Pais_Omnibees__c        != hotel.Localizacao__r.Localizacao__r.Localizacao__r.Id_do_Pais_Omnibees__c){
                novoHotel.Pendente_Sincronizacao_SAP__c = true;
            }

            if(hotel.Resetar_desc_na_proxima_sincronizacao__c == false){
                novoHotel.Descricao_do_Hotel_Omnibees__c = hotel.Descricao_do_Hotel_Omnibees__c;
            }
        }
        return novoHotel;
    }

    private void criarHoteis (
        List<PropriedadeOmnibees> propriedades,
        List<Administracao_Hotelaria__c> listaHoteis
    ) {

        AdministracaoHotelariaFactory factory = new AdministracaoHotelariaFactory();
        for (PropriedadeOmnibees propriedade : propriedades) {
            String idDaCidade = String.valueOf(propriedade.obterCodigoDaCidade());
            Administracao_Hotelaria__c novoHotel = factory.criarHotel(propriedade);
            listaHoteis.add(trataRegistroHotelDuplicado(novoHotel));
        }
    }

    private void criarCidadesSemDuplicacoes (List<PropriedadeOmnibees> propriedades, String recordIdEstado, List<Administracao_Hotelaria__c> cidades ) {
        AdministracaoHotelariaFactory factory = new AdministracaoHotelariaFactory();
        for (PropriedadeOmnibees propriedade : filtrarPropriedadesComCidadesDuplicadas(propriedades)) {
            Administracao_Hotelaria__c novaCidade = factory.criarCidade(propriedade, recordIdEstado);
            cidades.add(trataRegistroCidadeDuplicado(novaCidade));
        }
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

        public Administracao_Hotelaria__c criarHotel (PropriedadeOmnibees propriedade) {
            Administracao_Hotelaria__c administracaoHotelaria = new Administracao_Hotelaria__c();

            administracaoHotelaria.Id_da_Cidade_Omnibees__c       = String.valueOf(propriedade.obterCodigoDaCidade());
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
            administracaoHotelaria.CEPNormalizado__c              = normalizarCEP(administracaoHotelaria.CEP_hotel_Omnibees__c);
            administracaoHotelaria.RecordTypeId                   = AdministracaoHotelariaTipoDeRegistro.HOTEIS;
            administracaoHotelaria.Geolocalizacao__Longitude__s   = Decimal.valueOf(propriedade.obterLongitude());
            administracaoHotelaria.Geolocalizacao__Latitude__s    = Decimal.valueOf(propriedade.obterLatitude());

            List<PesquisarHoteisCalloutOmnibees.ContactNumbers> listaContatos = propriedade.obterContatos();
            
            if(!listaContatos.isEmpty()) {
                PesquisarHoteisCalloutOmnibees.ContactNumbers contato1 = listaContatos.get(0);
                PesquisarHoteisCalloutOmnibees.ContactNumbers contato2 = listaContatos.size() > 1 ? listaContatos.get(1) : null;

                administracaoHotelaria.Telefone_contato_1__c = tratarTamanhoTelefone(contato1?.PhoneNumber);
                administracaoHotelaria.Telefone_contato_2__c = tratarTamanhoTelefone(contato2?.PhoneNumber);
            }

            return administracaoHotelaria;
        }

        private String normalizarCEP(String CEP){
            String caracteresInvalidos = '[^0-9]';
            String CEPNormalizado = CEP != null? CEP.replaceAll(caracteresInvalidos, '') : null;
            return CEPNormalizado;
        }

        private String tratarTamanhoTelefone(String telefone) {
            if(String.isBlank(telefone))
                return telefone;

            Integer tamanhoDoCampo = SObjectType.Administracao_Hotelaria__c.Fields.Telefone_contato_2__c.Length;

            if(telefone.length() > tamanhoDoCampo)
                return telefone.substring(0, tamanhoDoCampo);
    
            return telefone;
        }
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
        String obterLatitude();
        String obterLongitude();

        List<PesquisarHoteisCalloutOmnibees.ContactNumbers> obterContatos();
    }
}