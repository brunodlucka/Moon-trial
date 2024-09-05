@RestResource (urlMapping = '/buscaHoteisAtivos/*')
global with sharing class BuscaHoteisAtivosController {

    private static AdministracaoHotelariaRepository administracaoHotelariaRepo = new AdministracaoHotelariaRepository();
    private static List<Integer> codigosAmenidadesGeral = new List<Integer>();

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

    private static List<Integer> obterAmenidades(String json){

        if(String.isEmpty(json)) return null;
        
        List<Integer> codigoAmenidadesLista = new List<Integer>();

        Amenidades hotelAmenidades = (Amenidades) System.JSON.deserialize(json.stripHtmlTags(), Amenidades.class);

        for(HotelAmenities amenidade : hotelAmenidades.HotelAmenities){
            codigoAmenidadesLista.add(Integer.ValueOf(amenidade.code));
        }

        if(codigoAmenidadesLista.size() > 0) codigosAmenidadesGeral.addAll(codigoAmenidadesLista);

        return codigoAmenidadesLista;
    }

    private static List<AmenidadesGeral> obterAmenidadesGeral(){

        List<AmenidadesGeral> amenidadesGeralLista = new List<AmenidadesGeral>();

        List<Amenidade__c> amenidadesLista = [SELECT Codigo__c, 
                                                     NomeNormalizado__c 
                                              FROM Amenidade__c 
                                              WHERE Codigo__c IN :codigosAmenidadesGeral 
                                               AND RecordTypeId = :AmenidadeTipoDeRegistro.HOTEL 
                                               AND NomeNormalizado__c != null];

        if(amenidadesLista.size() > 0){
            for (Amenidade__c amenidade : amenidadesLista) {
                
                AmenidadesGeral amenidadeGeral = new AmenidadesGeral();
                amenidadeGeral.nome = amenidade.NomeNormalizado__c;
                amenidadeGeral.codigo = Integer.valueOf(amenidade.Codigo__c);
                amenidadesGeralLista.add(amenidadeGeral);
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
        //public List<RoomAmenities> RoomAmenities;
        public List<HotelAmenities> HotelAmenities;
    }

    public class HotelAmenities {
        public String Code;
    }

    //public class RoomAmenities {
    //    public String RoomAmenity;
    //    public String Code;
    //}
}