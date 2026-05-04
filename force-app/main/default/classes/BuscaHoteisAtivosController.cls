@RestResource (urlMapping = '/buscaHoteisAtivos/*')
global with sharing class BuscaHoteisAtivosController {

    private static AdministracaoHotelariaRepository administracaoHotelariaRepo = new AdministracaoHotelariaRepository();
    private static List<Integer> codigosAmenidadesHotelGeral = new List<Integer>();
    private static List<Integer> codigosAmenidadesQuartoGeral = new List<Integer>();
    private static Map<Integer,Amenidade__c> amenidadesHotelMap = new Map<Integer,Amenidade__c>();
    private static Map<Integer,Amenidade__c> amenidadesQuartoMap = new Map<Integer,Amenidade__c>();

    @HttpGet
    global static void obterRegistros() {
        RestRequest request = RestContext.request;
        String idRegistro = request.params.get('Id');
        String tipoId = request.params.get('tipoId');

        List<Administracao_Hotelaria__c> hoteis = new List<Administracao_Hotelaria__c>();

        if (String.isEmpty(idRegistro) || String.isEmpty(tipoId)) {

            Blob bodyRetorno = Blob.valueOf('{"error": "Os parâmetros não podem ser nulos!"}');
            RestResponse response = obterRestResponse(400,bodyRetorno);

        }else {
            switch on tipoId.toUpperCase() {
                when 'HOTEL' {
                    hoteis = administracaoHotelariaRepo.obterHotelPorId(idRegistro);
                }
                when 'CIDADE' {
                    hoteis = administracaoHotelariaRepo.obterHoteisPorIdDaCidade(idRegistro);
                }
                when 'BAIRRO' {
                    hoteis = administracaoHotelariaRepo.obterHoteisPorIdDoBairro(idRegistro);
                }
                //when 'ESTADO' {
                //    hoteis = administracaoHotelariaRepo.obterHoteisPorIdDoEstado(idRegistro);
                //}
                //when 'PAIS' {
                //    hoteis = administracaoHotelariaRepo.obterHoteisPorIdDoPais(idRegistro);
                //}
            }

            if(hoteis.size() > 0){

                List<ResultadoHoteis> resultadoHoteisLista = new List<ResultadoHoteis>();

                construirAmenidadesMap();

                for(Administracao_Hotelaria__c hotel : hoteis){

                    ResultadoHoteis resultadoHoteis = new ResultadoHoteis();
                    resultadoHoteis.id              = hotel.Id;
                    resultadoHoteis.nome            = hotel.Hotel_Omnibees__c;
                    resultadoHoteis.latitude        = hotel.Geolocalizacao__Latitude__s;
                    resultadoHoteis.longitude       = hotel.Geolocalizacao__Longitude__s;
                    resultadoHoteis.descricao       = hotel.Descricao_do_hotel_Omnibees__c;
                    resultadoHoteis.idOmnibees      = hotel.Id_do_Hotel_Omnibees__c;
                    resultadoHoteis.urlImagens      = hotel.URLsDeImagens__c;
                    resultadoHoteis.hotelDestaque   = hotel.HotelDestaque__c;
                    resultadoHoteis.montrealIndica  = hotel.MontrealIndica__c;
                    resultadoHoteis.hotelPetFriendly= hotel.HotelPetFriendly__c;
<<<<<<< HEAD
=======
                    resultadoHoteis.novoHotel       = hotel.Novo_Hotel__c;
>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65
                    resultadoHoteis.amenidades      = obterAmenidades(hotel.Amenidades__c);
                    preencherCamposEndereco(resultadoHoteis, hotel);

                    resultadoHoteisLista.add(resultadoHoteis);
                }

                Resultado resultado = new Resultado();
                resultado.resultadoHoteis = resultadoHoteisLista;
                resultado.amenidadesGeral = obteramenidadesGeral();

                Blob bodyRetorno = Blob.valueOf(JSON.serialize(resultado));
                RestResponse response = obterRestResponse(200,bodyRetorno);

            }else{
                Blob bodyRetorno = Blob.valueOf('{"error": "Nenhum registro foi encontrado para os parâmetros informados!"}');
                RestResponse response = obterRestResponse(404,bodyRetorno);
            }
        }
    }

    private static void preencherCamposEndereco(ResultadoHoteis resultadoHoteis, Administracao_Hotelaria__c hotel){

        resultadoHoteis.rua = hotel.Endereco_do_hotel_Omnibees__c;

        if(hotel.Localizacao__r.RecordType.DeveloperName == 'Cidades'){
            resultadoHoteis.cidade = hotel.Localizacao__r.Nome_padrao__c != null ? 
                                     hotel.Localizacao__r.Nome_padrao__c : hotel.Localizacao__r.Cidade_Omnibees__c;
            resultadoHoteis.uf     = hotel.Localizacao__r.Sigla_do_estado_Omnibees__c;
            resultadoHoteis.pais   = hotel.Localizacao__r.Localizacao__r.Pais_Omnibees__c;

            resultadoHoteis.idCidadeOmnibees = hotel.Localizacao__r.Id_da_cidade_Omnibees__c;
            resultadoHoteis.idCidadeSalesforce = hotel.Localizacao__r.Id;
        }else {
            resultadoHoteis.cidade = hotel.Localizacao__r.Localizacao__r.Nome_padrao__c != null ? 
                                     hotel.Localizacao__r.Localizacao__r.Nome_padrao__c : hotel.Localizacao__r.Localizacao__r.Cidade_Omnibees__c;
            resultadoHoteis.uf     = hotel.Localizacao__r.Localizacao__r.Sigla_do_estado_Omnibees__c;
            resultadoHoteis.pais   = hotel.Localizacao__r.Localizacao__r.Localizacao__r.Pais_Omnibees__c;

            resultadoHoteis.idCidadeOmnibees = hotel.Localizacao__r.Localizacao__r.Id_da_cidade_Omnibees__c;
            resultadoHoteis.idCidadeSalesforce = hotel.Localizacao__r.Localizacao__r.Id;
        }

    }

    private static void construirAmenidadesMap(){

        List<Amenidade__c> amenidadesLista = [SELECT Codigo__c, 
                                          AmenidadeNormalizada__r.Name,
                                          AmenidadeNormalizada__r.CodigoUnico__c,
                                          RecordTypeId
                                   FROM Amenidade__c 
                                   WHERE Codigo__c != null
                                    AND (RecordTypeId = :AmenidadeTipoDeRegistro.HOTEL OR RecordTypeId = :AmenidadeTipoDeRegistro.QUARTO)
                                    AND AmenidadeNormalizada__c != null];

        for(Amenidade__c amenidade : amenidadesLista){
            if(amenidade.RecordTypeId == AmenidadeTipoDeRegistro.HOTEL){
                amenidadesHotelMap.put(Integer.valueOf(amenidade.Codigo__c),amenidade);
            }else {
                amenidadesQuartoMap.put(Integer.valueOf(amenidade.Codigo__c),amenidade);
            }
        }
    }

    private static List<Integer> obterAmenidades(String json){

        if(String.isEmpty(json)) return null;
        
        List<Integer> codigoAmenidadesHotelLista = new List<Integer>();
        List<Integer> codigoAmenidadesQuartoLista = new List<Integer>();
        List<Integer> codigoUnicoSalesforceLista = new List<Integer>();

        Amenidades hotelAmenidades = (Amenidades) System.JSON.deserialize(json.stripHtmlTags(), Amenidades.class);

        for(HotelAmenities amenidade : hotelAmenidades.HotelAmenities){
            
            codigoAmenidadesHotelLista.add(Integer.ValueOf(amenidade.code));
            if(amenidadesHotelMap.get(Integer.ValueOf(amenidade.code)) != null){
                codigoUnicoSalesforceLista.add(
                Integer.ValueOf(amenidadesHotelMap.get(Integer.ValueOf(amenidade.code)).AmenidadeNormalizada__r.CodigoUnico__c));
            }
        }

        for(RoomAmenities amenidadeQuarto : hotelAmenidades.RoomAmenities){

            codigoAmenidadesQuartoLista.add(Integer.ValueOf(amenidadeQuarto.code));
            if(amenidadesQuartoMap.get(Integer.ValueOf(amenidadeQuarto.code)) != null){
                codigoUnicoSalesforceLista.add(
                Integer.ValueOf(amenidadesQuartoMap.get(Integer.ValueOf(amenidadeQuarto.code)).AmenidadeNormalizada__r.CodigoUnico__c));
            }
        }

        if(codigoAmenidadesHotelLista.size() > 0) codigosAmenidadesHotelGeral.addAll(codigoAmenidadesHotelLista);
        if(codigoAmenidadesQuartoLista.size() > 0) codigosAmenidadesQuartoGeral.addAll(codigoAmenidadesQuartoLista);

        return codigoUnicoSalesforceLista;
    }

    private static List<AmenidadesGeral> obterAmenidadesGeral(){

        List<AmenidadesGeral> amenidadesGeralLista = new List<AmenidadesGeral>();
        Map<Integer,Integer> controleDuplicados = new Map<Integer,Integer>();

        if(codigosAmenidadesHotelGeral.size() > 0 || codigosAmenidadesQuartoGeral.size() > 0){
            for (Integer codigo : codigosAmenidadesHotelGeral) {
                if(amenidadesHotelMap.get(codigo) != null){

                    Integer codigoUnico = Integer.valueOf(amenidadesHotelMap.get(codigo).AmenidadeNormalizada__r.CodigoUnico__c);

                    if(!controleDuplicados.containsKey(codigoUnico)){
                        AmenidadesGeral amenidadeGeral = new AmenidadesGeral();
                        amenidadeGeral.nome = amenidadesHotelMap.get(codigo).AmenidadeNormalizada__r.Name;
                        amenidadeGeral.codigo = Integer.valueOf(amenidadesHotelMap.get(codigo).AmenidadeNormalizada__r.CodigoUnico__c);
                        amenidadesGeralLista.add(amenidadeGeral);

                        controleDuplicados.put(codigoUnico,codigoUnico);
                    }
                    
                }                
            }

            for (Integer codigo : codigosAmenidadesQuartoGeral) {
                if(amenidadesQuartoMap.get(codigo) != null){

                    Integer codigoUnico = Integer.valueOf(amenidadesQuartoMap.get(codigo).AmenidadeNormalizada__r.CodigoUnico__c);

                    if(!controleDuplicados.containsKey(codigoUnico)){
                        AmenidadesGeral amenidadeGeral = new AmenidadesGeral();
                        amenidadeGeral.nome = amenidadesQuartoMap.get(codigo).AmenidadeNormalizada__r.Name;
                        amenidadeGeral.codigo = Integer.valueOf(amenidadesQuartoMap.get(codigo).AmenidadeNormalizada__r.CodigoUnico__c);
                        amenidadesGeralLista.add(amenidadeGeral);

                        controleDuplicados.put(codigoUnico,codigoUnico);
                    }
                    
                }                
            }
            return amenidadesGeralLista;
        }else{
            return null;
        }
    }

    private static RestResponse obterRestResponse(Integer codigoRetorno, Blob bodyRetorno){
        RestResponse response = RestContext.response;
        response.statusCode = codigoRetorno;
        response.addHeader('Content-Type', 'application/json');
        response.responseBody = bodyRetorno;
        return response;
    }

    public class Resultado{
        List<AmenidadesGeral> amenidadesGeral;
        List<ResultadoHoteis> resultadoHoteis;
    }

    public class ResultadoHoteis{
        public String id;
        public String idOmnibees;
        public String idCidadeOmnibees;
        public String idCidadeSalesforce;
        public String nome;
        public String descricao;
        public Decimal latitude;
        public Decimal longitude;
        public String urlImagens;
        public Boolean hotelDestaque;
        public Boolean montrealIndica;
        public Boolean hotelPetFriendly;
<<<<<<< HEAD
=======
        public Boolean novoHotel;
>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65
        public List<Integer> amenidades;
        public String rua;
        public String cidade;
        public String uf;
        public String pais;
    }

    public class AmenidadesGeral{
        public String nome;
        public Integer codigo;
    }

    public class Amenidade{
        public String nome;
        public Integer codigo;
    }

    public class Amenidades{
        public List<RoomAmenities> RoomAmenities;
        public List<HotelAmenities> HotelAmenities;
    }

    public class HotelAmenities {
        public String Code;
    }

    public class RoomAmenities {
        public String RoomAmenity;
        public String Code;
    }
}