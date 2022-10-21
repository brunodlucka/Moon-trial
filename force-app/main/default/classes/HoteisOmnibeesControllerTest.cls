@isTest
public class HoteisOmnibeesControllerTest {

    @TestSetup
    public static void criarDados(){
        Administracao_Hotelaria__c admHotelariaCidade = TestUtils.criarAdministracaoDeHotelaria(false);
        admHotelariaCidade.RecordTypeId = AdministracaoHotelariaTipoDeRegistro.CIDADES;
        insert admHotelariaCidade;
    }

    @isTest
    public static void obterHoteisAtivosCadastradosTest() {
        Administracao_Hotelaria__c admHotelariaCidade = obterCidade();

        List<Administracao_Hotelaria__c> admHotelariaHoteis = criarHoteis(50, admHotelariaCidade);
        insert admHotelariaHoteis;

        criarRequisicao(null);

        HoteisOmnibeesController.Resposta resposta = HoteisOmnibeesController.obterHoteis();

        System.assertEquals(50, resposta.hoteis.size(), 'Deveria ter retornado 50 hotéis cadastrados');
        System.assertEquals(50, resposta.quantidadeTotal, 'Deveria ter retornado 50 hotéis cadastrados');
        System.assertEquals(200, obterCodigoDeStatusDaRespostaAtual(), 'Deveria ter retornado 200');
    }

    @isTest
    public static void obterHoteisAtivosPeloCodigoDaCidadeTest() {
        Administracao_Hotelaria__c admHotelariaCidade = obterCidade();

        List<Administracao_Hotelaria__c> admHotelariaHoteis = criarHoteis(10, admHotelariaCidade);
        insert admHotelariaHoteis;

        criarRequisicao(admHotelariaCidade.Id_da_cidade_Omnibees__c);

        HoteisOmnibeesController.Resposta resposta = HoteisOmnibeesController.obterHoteis();

        System.assertEquals(10, resposta.hoteis.size(), 'Deveria ter retornado 10 hotéis para esta cidade');
        System.assertEquals(10, resposta.quantidadeTotal, 'Deveria ter retornado 10 hotéis para esta cidade');
        System.assertEquals(200, obterCodigoDeStatusDaRespostaAtual(), 'Deveria ter retornado 200');
    }

    @isTest
    public static void obterHotelAtivoPeloCodigoDaCidadeTest() {
        Administracao_Hotelaria__c admHotelariaCidade = obterCidade();

        List<Administracao_Hotelaria__c> admHotelariaHoteis = criarHoteis(10, admHotelariaCidade);
        insert admHotelariaHoteis;

        criarRequisicao(admHotelariaHoteis.get(0).Id_do_hotel_Omnibees__c);

        HoteisOmnibeesController.Resposta resposta = HoteisOmnibeesController.obterHoteis();

        System.assertEquals(1, resposta.hoteis.size(), 'Deveria ter retornado 1 hotel para o codigo pesquisado');
        System.assertEquals(1, resposta.quantidadeTotal, 'Deveria ter retornado 1 hotel para o codigo pesquisado');
        System.assertEquals(200, obterCodigoDeStatusDaRespostaAtual(), 'Deveria ter retornado 200');
    }

    @isTest
    public static void codigoInexistenteDeveRetornar404ENenhumHotelTest() {
        Administracao_Hotelaria__c admHotelariaCidade = obterCidade();

        List<Administracao_Hotelaria__c> admHotelariaHoteis = criarHoteis(10, admHotelariaCidade);
        insert admHotelariaHoteis;

        criarRequisicao('codigoInexistente');

        HoteisOmnibeesController.Resposta resposta = HoteisOmnibeesController.obterHoteis();

        System.assertEquals(0, resposta.hoteis.size(), ' Não deveria ter retornado nenhum hotel');
        System.assertEquals(0, resposta.quantidadeTotal, ' Não deveria ter retornado nenhum hotel');
        System.assertEquals(404, obterCodigoDeStatusDaRespostaAtual(), 'Deveria ter retornado 404');
    }

    private static void criarRequisicao(String codigo) {
        RestRequest request = new RestRequest();
        RestResponse response = new RestResponse();

        request.httpMethod = 'GET';
        request.addHeader('Content-Type', 'application/json');

        if(String.isBlank(codigo)) {
            request.requestUri = '/services/apexrest/Montreal/Produtos/';
        }
        else {
            request.requestUri = '/services/apexrest/Montreal/Produtos/' + codigo;
        }

        RestContext.request = request;
        RestContext.response = response;
    }

    private static Integer obterCodigoDeStatusDaRespostaAtual () {
        return RestContext.response.statusCode;
    }

    private static List<Administracao_Hotelaria__c> criarHoteis(Integer quantidade, Administracao_Hotelaria__c localizacao) {
        List<Administracao_Hotelaria__c> hoteis = new List<Administracao_Hotelaria__c>();

        for(Integer i=0; i<quantidade; i++) {
            hoteis.add(criarHotel(String.valueOf(1050+i), localizacao));
        }

        return hoteis;
    }

    private static Administracao_Hotelaria__c criarHotel(String codigoDoHotel, Administracao_Hotelaria__c localizacao) {
        Administracao_Hotelaria__c hotel = new Administracao_Hotelaria__c();
        hotel.Localizacao__c = localizacao.Id;
        hotel.RecordTypeId = AdministracaoHotelariaTipoDeRegistro.HOTEIS;
        hotel.Ativo__c = true;
        hotel.Nome_padrao__c = 'Hotel Cert ' + codigoDoHotel;
        hotel.Hotel_Omnibees__c = 'Hotel Cert ' + codigoDoHotel;
        hotel.Endereco_do_hotel_Omnibees__c = 'Rua 1';
        hotel.Descricao_do_hotel_Omnibees__c = 'Descrição qualquer';
        hotel.Id_do_hotel_Omnibees__c = codigoDoHotel;

        return hotel;
    }

    private static Administracao_Hotelaria__c obterCidade() {
        return [
            SELECT Id,
                Ativo__c,
                Cidade_Omnibees__c, 
                Id_da_Cidade_Omnibees__c, 
                Estado_Omnibees__c,
                Id_do_Estado_Omnibees__c, 
                Pais_Omnibees__c,
                Id_do_Pais_Omnibees__c 
            FROM Administracao_Hotelaria__c WHERE RecordTypeId =: AdministracaoHotelariaTipoDeRegistro.CIDADES
        ];
    }
}
