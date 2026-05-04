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

        String amenidadesPlainText = admHotelariaHoteis.get(0).Amenidades__c.replace('&quot;', '"');

        configurarCenarioDeIntegracao('GET');

        HoteisOmnibeesController.Resposta resposta = HoteisOmnibeesController.obterTodosOsHoteisAtivos();

        System.assertEquals(50, resposta.hoteis.size(), 'Deveria ter retornado 50 hotéis cadastrados');
        System.assertEquals(50, resposta.quantidadeTotal, 'Deveria ter retornado 50 hotéis cadastrados');
        System.assertEquals(200, obterCodigoDeStatusDaRespostaAtual(), 'Deveria ter retornado 200');

        for(HoteisOmnibeesController.HotelDTO hotel : resposta.hoteis) {
            System.assertEquals(amenidadesPlainText, hotel.amenidades, 'Deveria ter montado a string de amenidades em plain text');
        }
    }

    @isTest
    public static void obterHoteisAtivosPeloCodigoDaCidadeTest() {
        Administracao_Hotelaria__c admHotelariaCidade = obterCidade();

        List<Administracao_Hotelaria__c> admHotelariaHoteis = criarHoteis(10, admHotelariaCidade);
        insert admHotelariaHoteis;

        String amenidadesPlainText = admHotelariaHoteis.get(0).Amenidades__c.replace('&quot;', '"');

        configurarCenarioDeIntegracao('POST');

        HoteisOmnibeesController.Requisicao requisicao = montarCorpoDaRequisicao(admHotelariaCidade.Id_da_Cidade_Omnibees__c, null);

        HoteisOmnibeesController.Resposta resposta = HoteisOmnibeesController.obterHoteisPorCodigo(requisicao);

        System.assertEquals(10, resposta.hoteis.size(), 'Deveria ter retornado 10 hotéis para esta cidade');
        System.assertEquals(10, resposta.quantidadeTotal, 'Deveria ter retornado 10 hotéis para esta cidade');
        System.assertEquals(200, obterCodigoDeStatusDaRespostaAtual(), 'Deveria ter retornado 200');

        for(HoteisOmnibeesController.HotelDTO hotel : resposta.hoteis) {
            System.assertEquals(amenidadesPlainText, hotel.amenidades, 'Deveria ter montado a string de amenidades em plain text');
        }
    }

    @isTest
    public static void obterHotelAtivoPeloCodigoDoHotelTest() {
        List<Administracao_Hotelaria__c> admHotelariaHoteis = criarHoteis(10, obterCidade());
        insert admHotelariaHoteis;

        String amenidadesPlainText = admHotelariaHoteis.get(0).Amenidades__c.replace('&quot;', '"');

        configurarCenarioDeIntegracao('POST');

        HoteisOmnibeesController.Requisicao requisicao = montarCorpoDaRequisicao(null, admHotelariaHoteis.get(0).Id_do_hotel_Omnibees__c);

        HoteisOmnibeesController.Resposta resposta = HoteisOmnibeesController.obterHoteisPorCodigo(requisicao);

        System.assertEquals(1, resposta.hoteis.size(), 'Deveria ter retornado 1 hotel para o codigo pesquisado');
        System.assertEquals(1, resposta.quantidadeTotal, 'Deveria ter retornado 1 hotel para o codigo pesquisado');
        System.assertEquals(200, obterCodigoDeStatusDaRespostaAtual(), 'Deveria ter retornado 200');

        for(HoteisOmnibeesController.HotelDTO hotel : resposta.hoteis) {
            System.assertEquals(amenidadesPlainText, hotel.amenidades, 'Deveria ter montado a string de amenidades em plain text');
        }
    }

    @isTest
    public static void codigoInexistenteDeveRetornar404ENenhumHotelTest() {
        Administracao_Hotelaria__c admHotelariaCidade = obterCidade();

        List<Administracao_Hotelaria__c> admHotelariaHoteis = criarHoteis(10, admHotelariaCidade);
        insert admHotelariaHoteis;

        configurarCenarioDeIntegracao('POST');

        HoteisOmnibeesController.Resposta resposta = HoteisOmnibeesController.obterHoteisPorCodigo(new HoteisOmnibeesController.Requisicao());

        System.assertEquals(0, resposta.hoteis.size(), ' Não deveria ter retornado nenhum hotel');
        System.assertEquals(0, resposta.quantidadeTotal, ' Não deveria ter retornado nenhum hotel');
        System.assertEquals(404, obterCodigoDeStatusDaRespostaAtual(), 'Deveria ter retornado 404');
    }

    private static void configurarCenarioDeIntegracao(String metodo) {
        criarRequisicao(metodo);
        criarResposta();
    }

    private static void criarRequisicao(String metodo) {
        RestRequest requisicao = new RestRequest(); 

        requisicao.requestURI = '/services/apexrest/v1/hoteis';
        requisicao.httpMethod = metodo;
        RestContext.request = requisicao;
    }

    private static void criarResposta() {
        RestResponse resposta = new RestResponse();
        resposta.statusCode = 200;
        RestContext.response= resposta;
    }

    private static HoteisOmnibeesController.Requisicao montarCorpoDaRequisicao(String codigoCidade, String codigoHotel) {
        HoteisOmnibeesController.Requisicao requisicao = new HoteisOmnibeesController.Requisicao();
        requisicao.codigoCidade = codigoCidade;
        requisicao.codigoHotel = codigoHotel;

        return requisicao;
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
        hotel.Amenidades__c = '{&quot;RoomAmenities&quot;:[{&quot;RoomAmenity&quot;:&quot;Ar Condicionado&quot;,&quot;Code&quot;:&quot;2&quot;},{&quot;RoomAmenity&quot;:&quot;Telefone&quot;,&quot;Code&quot;:&quot;107&quot;},{&quot;RoomAmenity&quot;:&quot;Cofre&quot;,&quot;Code&quot;:&quot;92&quot;},{&quot;RoomAmenity&quot;:&quot;220 AC&quot;,&quot;Code&quot;:&quot;115&quot;},{&quot;RoomAmenity&quot;:&quot;Apartamento para fumantes&quot;,&quot;Code&quot;:&quot;101&quot;},{&quot;RoomAmenity&quot;:&quot;Internet Wireless&quot;,&quot;Code&quot;:&quot;123&quot;},{&quot;RoomAmenity&quot;:&quot;Artigos para Banheiro&quot;,&quot;Code&quot;:&quot;11&quot;},{&quot;RoomAmenity&quot;:&quot;Ducha&quot;,&quot;Code&quot;:&quot;142&quot;},{&quot;RoomAmenity&quot;:&quot;Secador de cabelo&quot;,&quot;Code&quot;:&quot;50&quot;},{&quot;RoomAmenity&quot;:&quot;Banheiro privado&quot;,&quot;Code&quot;:&quot;85&quot;},{&quot;RoomAmenity&quot;:&quot;Serviço de Despertar&quot;,&quot;Code&quot;:&quot;116&quot;},{&quot;RoomAmenity&quot;:&quot;Frigobar&quot;,&quot;Code&quot;:&quot;88&quot;},{&quot;RoomAmenity&quot;:&quot;TV a Cabo&quot;,&quot;Code&quot;:&quot;18&quot;}],&quot;HotelAmenities&quot;:[{&quot;HotelAmenity&quot;:&quot;Serviços/Sala de Bagagem&quot;,&quot;Code&quot;:&quot;201&quot;},{&quot;HotelAmenity&quot;:&quot;Berço disponível a pedido&quot;,&quot;Code&quot;:&quot;10003&quot;},{&quot;HotelAmenity&quot;:&quot;Quartos para Deficientes&quot;,&quot;Code&quot;:&quot;258&quot;},{&quot;HotelAmenity&quot;:&quot;Aceita os principais cartões de crédito&quot;,&quot;Code&quot;:&quot;10009&quot;},{&quot;HotelAmenity&quot;:&quot;Acessibilidade para Cadeira de Rodas&quot;,&quot;Code&quot;:&quot;101&quot;},{&quot;HotelAmenity&quot;:&quot;Business Center&quot;,&quot;Code&quot;:&quot;228&quot;},{&quot;HotelAmenity&quot;:&quot;Recepção 24 horas&quot;,&quot;Code&quot;:&quot;1&quot;},{&quot;HotelAmenity&quot;:&quot;Serviço de Quarto 24 horas&quot;,&quot;Code&quot;:&quot;2&quot;},{&quot;HotelAmenity&quot;:&quot;Bar&quot;,&quot;Code&quot;:&quot;62&quot;},{&quot;HotelAmenity&quot;:&quot;Restaurante&quot;,&quot;Code&quot;:&quot;76&quot;},{&quot;HotelAmenity&quot;:&quot;SPA&quot;,&quot;Code&quot;:&quot;84&quot;},{&quot;HotelAmenity&quot;:&quot;Piscina&quot;,&quot;Code&quot;:&quot;71&quot;},{&quot;HotelAmenity&quot;:&quot;Sauna&quot;,&quot;Code&quot;:&quot;79&quot;},{&quot;HotelAmenity&quot;:&quot;Elevador&quot;,&quot;Code&quot;:&quot;33&quot;},{&quot;HotelAmenity&quot;:&quot;Free Wifi&quot;,&quot;Code&quot;:&quot;10007&quot;},{&quot;HotelAmenity&quot;:&quot;Academia gratuita&quot;,&quot;Code&quot;:&quot;10006&quot;}]}';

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
<<<<<<< HEAD
}
=======
}
>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65
