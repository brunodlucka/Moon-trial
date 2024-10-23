@isTest
public class ObterDispHoteisOmnibeesUseCaseTest {

    private static final String CIDADE = 'Cidade';
    private static final String HOTEL = 'Hotel';

    @TestSetup
    public static void criarDados() {
        Administracao_Hotelaria__c cidade = TestUtils.criarAdministracaoDeHotelaria(false);
        cidade.Id_da_cidade_Omnibees__c = '2851556';
        cidade.RecordTypeId = AdministracaoHotelariaTipoDeRegistro.CIDADES;
        insert cidade;

        criarProdutos();

        Administracao_Hotelaria__c pais = new Administracao_Hotelaria__c();
        pais.Id_do_pais_Omnibees__c = '40';
        pais.Moeda_corrente__c = 'Real';
        pais.RecordTypeId = AdministracaoHotelariaTipoDeRegistro.PAISES;
        pais.Pais_Omnibees__c = 'Brazil';
        insert pais;

        List<ConversaoOmnibees__c> conversoes = new List<ConversaoOmnibees__c>();
        conversoes.add(new ConversaoOmnibees__c(Codigo_de_fator_de_moeda__c=109,Name='CodigoDolar'));
        conversoes.add(new ConversaoOmnibees__c(Codigo_de_fator_de_moeda__c=34,Name='CodigoEuro'));
        conversoes.add(new ConversaoOmnibees__c(Codigo_de_fator_de_moeda__c=6,Name='FatorConversaoDolar'));
        conversoes.add(new ConversaoOmnibees__c(Codigo_de_fator_de_moeda__c=7,Name='FatorConversaoEuro'));
        insert conversoes;
    }

    @isTest
    public static void deveEncapsularAdministracaoDeHotelaria() {
        Administracao_Hotelaria__c cidade = obterPrimeiraCidadeEncontrada();

        Administracao_Hotelaria__c hotel = criarHotel('Hotel Cert 1010', cidade.Id, '1234');
        insert hotel;

        hotel = obterPrimeiroHotelEncontrado();

        AdministracaoHotelariaWrapper hotelEncapsulado = new AdministracaoHotelariaWrapper(hotel);

        System.assertEquals('Hotel Cert 1010', hotelEncapsulado.obterNomeDoHotel(), 'O hotel encapsulado deveria ter esse nome');
        System.assertEquals('1234', hotelEncapsulado.obterCodigoDoHotel(), 'O hotel encapsulado deveria ter esse código');
        System.assertEquals('Sao Paulo', hotelEncapsulado.obterCidadeDoHotel(), 'O hotel encapsulado deveria ter essa cidade');
        System.assertEquals('SP', hotelEncapsulado.obterEstadoDoHotel(), 'O estado do hotel deveria ser SP');
        System.assertEquals('Brasil', hotelEncapsulado.obterPaisDoHotel(), 'O hotel encapsulado deveria ter esse país');
        System.assertEquals('Este é um hotel qualquer', hotelEncapsulado.obterDescricaoDoHotel(), 'O hotel encapsulado deveria ter essa descrição');
        System.assertEquals(13, hotelEncapsulado.obterAmenidadesHotel().size());
    }

 	@isTest
    public static void deveRetornarHoteisTest() {
        Administracao_Hotelaria__c cidadeSp = obterPrimeiraCidadeEncontrada();

        Administracao_Hotelaria__c hotel = criarHotel('Hotel Cert 1010', cidadeSp.Id, '1234');
        insert hotel;

        ObterDisponiblidadeHoteisOmnibeesUseCase.IRequisicao requisicao = new Requisicao(Integer.valueOf(cidadeSp.Id_da_cidade_Omnibees__c), CIDADE, true);

        ObterDisponiblidadeHoteisOmnibeesUseCase.Resposta resposta = new ObterDisponiblidadeHoteisOmnibeesUseCase(
            new DisponibilidadeHoteisOmnibeesCalloutStub(),
            new AdministracaoHotelariaRepository()
        ).executar(requisicao);
        //System.debug('FLEX' + resposta.detalhesDosHoteis[0].obterClassificacao());

        System.assertEquals('Hotel Cert 1010', resposta.detalhesDosHoteis[0].obterNomeDoHotel(), 'O nome do hotel deveria ser Hotel Cert 1010');
        System.assertEquals('Sao Paulo', resposta.detalhesDosHoteis[0].obterCidadeDoHotel(), 'A cidade do hotel deveria ser Sao Paulo');
        System.assertEquals('SP', resposta.detalhesDosHoteis[0].obterEstadoDoHotel(), 'O estado do hotel deveria ser SP');
        System.assertEquals('Brasil', resposta.detalhesDosHoteis[0].obterPaisDoHotel(), 'O país do hotel deveria ser Brasil');
        System.assertEquals('Este é um hotel qualquer', resposta.detalhesDosHoteis[0].obterDescricaoDoHotel(), 'A descrição do hotel deveria ser "Este é um hotel qualquer"');
        System.assertEquals('https://imagem.com/Images/1/Property/12.jpg', resposta.detalhesDosHoteis[0].obterUrlDaImagemDoHotel(), 'A URL da imagem do hotel deveria ser essa');
        System.assertEquals('Rua do Hotel 1054 Brooklin', resposta.detalhesDosHoteis[0].obterEnderecoDoHotel(), 'O endereço do hotel deveria ser esse');

        System.assertEquals(321, resposta.detalhesDosHoteis[0].obterRatePlanId()[0]);
        System.assertEquals(3555, resposta.detalhesDosHoteis[0].obterRoomID()[0]);
        System.assertEquals(1234, resposta.detalhesDosHoteis[0].obterHotelCode());
        System.assertEquals(1, resposta.detalhesDosHoteis[0].obterRoomTypes().size());

        System.assert(!resposta.detalhesDosHoteis[0].obterRoomTypes().isEmpty(),'A lista não deveria ser vazia');
        System.assert(!resposta.detalhesDosHoteis[0].obterRoomRates().isEmpty(),'A lista não deveria ser vazia');
        System.assert(!resposta.detalhesDosHoteis[0].obterRatePlans().isEmpty(),'A lista não deveria ser vazia');
        System.assertEquals('-23.5475', resposta.detalhesDosHoteis[0].obterLatitudeDoHotel(), 'A latitude devia ser -23.5475');
        System.assertEquals('-46.63611', resposta.detalhesDosHoteis[0].obterLongitudeDoHotel(), 'A latitude devia ser -46.63611');

        System.assertEquals(1, resposta.informacoesDePaginacao.quantidadeTotalDePaginas, 'Deveria ter somente uma página');
        System.assertEquals(1, resposta.informacoesDePaginacao.quantidadeTotalDeEstadiaEmQuartos, 'Deveria ter somente um hotel nessa página');
        System.assertEquals(1, resposta.informacoesDePaginacao.quantidadeDeEstadiaEmQuartosNaPagina, 'Deveria ter um total de 1 hotel');
        System.assertEquals('cd8c1ab3-d980-46de-b7da-eb82f1c971a4', resposta.informacoesDePaginacao.identificadorDaResposta, 'O identificador da resposta deveria ser esse');

        System.assertEquals('23', resposta.amenidadesDosHoteis[0].codigo, 'O codigo da amenidade deveria ser 23');
        System.assertEquals('Academia', resposta.amenidadesDosHoteis[0].amenidade, 'O rótulo da amenidade deveria ser academia');

        System.assertEquals('113', resposta.amenidadesDosQuartos[0].codigo, 'O codigo da amenidade deveria ser 113');
        System.assertEquals('120 AC', resposta.amenidadesDosQuartos[0].amenidade, 'O rótulo da amenidade deveria ser 120 AC');
    }

    @isTest
    public static void requisicaoDeveConterDadosValidosTest() {
        ObterDisponiblidadeHoteisOmnibeesUseCase.IRequisicao requisicao = new Requisicao(123456, CIDADE, true);

        System.assertEquals(123456, requisicao.getCodigoDaCidade(), 'O codigo da cidade deveria ser 123456');
        System.assertEquals(null, requisicao.getCodigoDoHotel(), 'O codigo do hotel deveria ser nulo');
        System.assertEquals(Date.today(), requisicao.getDataDeCheckIn(), 'A data de check-in deveria ser hoje');
        System.assertEquals(Date.today().addDays(10), requisicao.getDataDeCheckOut(), 'A data de check-out deveria ser daqui a 10 dias');
        System.assertEquals(1, requisicao.getQuartos().size(), 'Deveria ter apenas um quarto');
        System.assertEquals(2, requisicao.getQuartos()[0].getAdultos(), 'Deveria ter 2 adultos');
        System.assertEquals(1, requisicao.getQuartos()[0].getCriancas().size(), 'Deveria ter somente uma criança');
        System.assertEquals(5, requisicao.getQuartos()[0].getCriancas()[0].getIdade(), 'A criança deveria ter 5 anos');
    }

    @isTest
    public static void requisicaoComCodigoDoHotelDeveConterDadosValidosTest() {
        ObterDisponiblidadeHoteisOmnibeesUseCase.IRequisicao requisicao = new Requisicao(1054, HOTEL, true);

        System.assertEquals(null, requisicao.getCodigoDaCidade(), 'O codigo da cidade deveria ser nulo');
        System.assertEquals(1054, requisicao.getCodigoDoHotel(), 'O codigo do hotel deveria ser 1054');
        System.assertEquals(Date.today(), requisicao.getDataDeCheckIn(), 'A data de check-in deveria ser hoje');
        System.assertEquals(Date.today().addDays(10), requisicao.getDataDeCheckOut(), 'A data de check-out deveria ser daqui a 10 dias');
        System.assertEquals(1, requisicao.getQuartos().size(), 'Deveria ter apenas um quarto');
        System.assertEquals(2, requisicao.getQuartos()[0].getAdultos(), 'Deveria ter 2 adultos');
        System.assertEquals(1, requisicao.getQuartos()[0].getCriancas().size(), 'Deveria ter somente uma criança');
        System.assertEquals(5, requisicao.getQuartos()[0].getCriancas()[0].getIdade(), 'A criança deveria ter 5 anos');
    }

    @isTest
    public static void nenhumHotelEncontradoTest() {
        ObterDisponiblidadeHoteisOmnibeesUseCase.Resposta resposta = new ObterDisponiblidadeHoteisOmnibeesUseCase (
            new NenhumHotelDisponivelOmnibeesCalloutStub(),
            new AdministracaoHotelariaRepository()).executar(new Requisicao(10, CIDADE, true));

        System.assert(resposta.detalhesDosHoteis.isEmpty(), 'Deveria retornar uma lista vazia');

        System.assertEquals(1, resposta.informacoesDePaginacao.quantidadeTotalDePaginas, 'Deveria ter somente uma página');
        System.assertEquals(0, resposta.informacoesDePaginacao.quantidadeTotalDeEstadiaEmQuartos, 'Não deveria ter nenhum hotel nessa página');
        System.assertEquals(0, resposta.informacoesDePaginacao.quantidadeDeEstadiaEmQuartosNaPagina, 'Não deveria ter nenhum hotel');
        System.assertEquals('cd8c1ab3-d980-46de-b7da-eb82f1c971a4', resposta.informacoesDePaginacao.identificadorDaResposta, 'O identificador da resposta deveria ser esse');

        System.assert(resposta.amenidadesDosHoteis.isEmpty(), 'Não deveria ter amenidades');
        System.assert(resposta.amenidadesDosQuartos.isEmpty(), 'Não deveria ter amenidades');
    }

    @isTest
    public static void maisDeUmHotelEncontradoTest() {
        Administracao_Hotelaria__c cidadeRioDeJaneiro = criarCidadeRioDeJaneiro();
        insert cidadeRioDeJaneiro;

        Administracao_Hotelaria__c hotelTangara = criarHotel('Palacio Tangara', cidadeRioDeJaneiro.Id, '9876');
        Administracao_Hotelaria__c hotelCopacabanaPalace = criarHotel('Copacabana Palace', cidadeRioDeJaneiro.Id, '5678');
        insert new List<Administracao_Hotelaria__c>{hotelTangara, hotelCopacabanaPalace};

        ObterDisponiblidadeHoteisOmnibeesUseCase.IRequisicao requisicao = new Requisicao(Integer.valueOf(cidadeRioDeJaneiro.Id_da_cidade_Omnibees__c), CIDADE, true);

        ObterDisponiblidadeHoteisOmnibeesUseCase.Resposta resposta = new ObterDisponiblidadeHoteisOmnibeesUseCase (
            new MaisDeUmHotelDisponivelOmnibeesCalloutStub(),
            new AdministracaoHotelariaRepository()).executar(requisicao);

        System.assertEquals(2, resposta.detalhesDosHoteis.size(), 'Deveria retornar dois hoteis');

        System.assertEquals('Copacabana Palace', resposta.detalhesDosHoteis[0].obterNomeDoHotel(), 'O nome do hotel deveria ser Copacabana Palace');
        System.assertEquals('Rio de Janeiro', resposta.detalhesDosHoteis[0].obterCidadeDoHotel(), 'A cidade do hotel deveria ser Rio de Janeiro');
        System.assertEquals('RJ', resposta.detalhesDosHoteis[0].obterEstadoDoHotel(), 'O estado do hotel deveria ser RJ');
        System.assertEquals('Brasil', resposta.detalhesDosHoteis[0].obterPaisDoHotel(), 'O país do hotel deveria ser Brasil');
        System.assertEquals('Este é um hotel qualquer', resposta.detalhesDosHoteis[0].obterDescricaoDoHotel(), 'A descrição do hotel deveria ser "Este é um hotel qualquer"');
        System.assertEquals('https://imagem.com/Images/1/Property/13.jpg', resposta.detalhesDosHoteis[0].obterUrlDaImagemDoHotel(), 'A URL da imagem do hotel deveria ser essa');
        System.assertEquals('Av. Atlântica, 1702 - Copacabana, Rio de Janeiro', resposta.detalhesDosHoteis[0].obterEnderecoDoHotel(), 'O endereço do hotel deveria ser esse');
        System.assert(!resposta.detalhesDosHoteis[0].obterRoomTypes().isEmpty(),'A lista não deveria ser vazia');
        System.assert(!resposta.detalhesDosHoteis[0].obterRoomRates().isEmpty(),'A lista não deveria ser vazia');
        System.assert(!resposta.detalhesDosHoteis[0].obterRatePlans().isEmpty(),'A lista não deveria ser vazia');
        System.assertEquals('-23.5475', resposta.detalhesDosHoteis[0].obterLatitudeDoHotel(), 'A latitude devia ser -23.5475');
        System.assertEquals('-46.63611', resposta.detalhesDosHoteis[0].obterLongitudeDoHotel(), 'A latitude devia ser -46.63611');

        System.assertEquals('Palacio Tangara', resposta.detalhesDosHoteis[1].obterNomeDoHotel(), 'O nome do hotel deveria ser Palacio Tangara');
        System.assertEquals('Rio de Janeiro', resposta.detalhesDosHoteis[1].obterCidadeDoHotel(), 'A cidade do hotel deveria ser Rio de Janeiro');
        System.assertEquals('RJ', resposta.detalhesDosHoteis[1].obterEstadoDoHotel(), 'O estado do hotel deveria ser RJ');
        System.assertEquals('Brasil', resposta.detalhesDosHoteis[1].obterPaisDoHotel(), 'O país do hotel deveria ser Brasil');
        System.assertEquals('Este é um hotel qualquer', resposta.detalhesDosHoteis[1].obterDescricaoDoHotel(), 'A descrição do hotel deveria ser "Este é um hotel qualquer"');
        System.assertEquals('https://imagem.com/Images/1/Property/14.jpg', resposta.detalhesDosHoteis[1].obterUrlDaImagemDoHotel(), 'A URL da imagem do hotel deveria ser essa');
        System.assertEquals('R. Dep. Laércio Corte, 1501 - Panamby, São Paulo', resposta.detalhesDosHoteis[1].obterEnderecoDoHotel(), 'O endereço do hotel deveria ser esse');
        System.assertEquals('-25.5475', resposta.detalhesDosHoteis[1].obterLatitudeDoHotel(), 'A latitude devia ser -25.5475');
        System.assertEquals('-49.63611', resposta.detalhesDosHoteis[1].obterLongitudeDoHotel(), 'A latitude devia ser -49.63611');

        System.assertEquals(1, resposta.informacoesDePaginacao.quantidadeTotalDePaginas, 'Deveria ter somente uma página');
        System.assertEquals(2, resposta.informacoesDePaginacao.quantidadeTotalDeEstadiaEmQuartos, 'Deveria ter 2 hotéis nessa página');
        System.assertEquals(2, resposta.informacoesDePaginacao.quantidadeDeEstadiaEmQuartosNaPagina, 'Deveria ter um total de 2 hotéis');
        System.assertEquals('cd8c1ab3-d980-46de-b7da-eb82f1c971a4', resposta.informacoesDePaginacao.identificadorDaResposta, 'O identificador da resposta deveria ser esse');

        System.assertEquals('23', resposta.amenidadesDosHoteis[0].codigo, 'O codigo da amenidade deveria ser 23');
        System.assertEquals('Academia', resposta.amenidadesDosHoteis[0].amenidade, 'O rótulo da amenidade deveria ser academia');

        System.assertEquals('113', resposta.amenidadesDosQuartos[0].codigo, 'O codigo da amenidade deveria ser 113');
        System.assertEquals('120 AC', resposta.amenidadesDosQuartos[0].amenidade, 'O rótulo da amenidade deveria ser 120 AC');
    }

    @isTest
    public static void numeroDeHoteisEncontradosNoSalesforceDeveSerIgualAoNumeroDeHoteisRetornadosDaApiTest() {
        Administracao_Hotelaria__c cidadeRioDeJaneiro = criarCidadeRioDeJaneiro();
        insert cidadeRioDeJaneiro;

        Administracao_Hotelaria__c hotelTangara = criarHotel('Palacio Tangara', cidadeRioDeJaneiro.Id, '9876');
        Administracao_Hotelaria__c hotelCopacabanaPalace = criarHotel('Copacabana Palace', cidadeRioDeJaneiro.Id, '5678');
        insert new List<Administracao_Hotelaria__c>{hotelTangara, hotelCopacabanaPalace};

        List<Administracao_Hotelaria__c> hoteis = obterTodosOsHoteisEncontrados();

        ObterDisponiblidadeHoteisOmnibeesUseCase.IRequisicao requisicao = new Requisicao(Integer.valueOf(cidadeRioDeJaneiro.Id_da_cidade_Omnibees__c), CIDADE, true);

        ObterDisponiblidadeHoteisOmnibeesUseCase.Resposta resposta = new ObterDisponiblidadeHoteisOmnibeesUseCase (
            new MaisDeUmHotelDisponivelOmnibeesCalloutStub(),
            new AdministracaoHotelariaRepository()).executar(requisicao);

        System.assertEquals(hoteis.size(), resposta.detalhesDosHoteis.size(), 'As listas deveriam ter o mesmo tamanho');
    }

    @isTest
    public static void obterDisponibilidadeDeHoteisPeloCodigoDoHotelComSucessoTest() {
        Administracao_Hotelaria__c hotelCert = criarHotel('Hotel Cert 1054', obterPrimeiraCidadeEncontrada().Id, '1054');
        insert hotelCert;

        ObterDisponiblidadeHoteisOmnibeesUseCase.IRequisicao requisicao = new Requisicao(Integer.valueOf(hotelCert.Id_do_Hotel_Omnibees__c), HOTEL, true);

        ObterDisponiblidadeHoteisOmnibeesUseCase.Resposta resposta = new ObterDisponiblidadeHoteisOmnibeesUseCase(
            new HotelCertDisponivelOmnibeesCalloutStub(),
            new AdministracaoHotelariaRepository()
        ).executar(requisicao);

        System.assertEquals('Hotel Cert 1054', resposta.detalhesDosHoteis[0].obterNomeDoHotel(), 'O nome do hotel deveria ser Hotel Cert 1054');
        System.assertEquals('Sao Paulo', resposta.detalhesDosHoteis[0].obterCidadeDoHotel(), 'A cidade do hotel deveria ser Sao Paulo');
        System.assertEquals('SP', resposta.detalhesDosHoteis[0].obterEstadoDoHotel(), 'O estado do hotel deveria ser SP');
        System.assertEquals('Brasil', resposta.detalhesDosHoteis[0].obterPaisDoHotel(), 'O país do hotel deveria ser Brasil');
        System.assertEquals('Este é um hotel qualquer', resposta.detalhesDosHoteis[0].obterDescricaoDoHotel(), 'A descrição do hotel deveria ser "Este é um hotel qualquer"');
        System.assertEquals('https://imagem.com/Images/1054/Property/1054.jpg', resposta.detalhesDosHoteis[0].obterUrlDaImagemDoHotel(), 'A URL da imagem do hotel deveria ser essa');
        System.assertEquals('Endereco do Hotel Cert 1054', resposta.detalhesDosHoteis[0].obterEnderecoDoHotel(), 'O endereço do hotel deveria ser esse');
    }
	
    @isTest
    public static void deveFiltrarQuandoHotelNaoAceitarVoucher () {
        ObterDisponiblidadeHoteisOmnibeesUseCase obterDisponiblidadeHoteisOmnibeesUseCase = new ObterDisponiblidadeHoteisOmnibeesUseCase(
            new HotelNaoAceitaVoucherCalloutStub(),
            new AdministracaoHotelariaRepository()
        );

        ObterDisponiblidadeHoteisOmnibeesUseCase.Resposta resposta = obterDisponiblidadeHoteisOmnibeesUseCase.executar(new Requisicao(9581, HOTEL, true));

        System.assert(resposta.detalhesDosHoteis.isEmpty());
    }


    // Métodos e classes auxiliares

    public static void criarProdutos() {
        List<Product2> produtos = new List<Product2>();
        Product2 produto;

        produto = criarProduto(0, 10, 'BASICODUPLO');
        produtos.add(produto);

        produto = criarProduto(0, 15, 'BASICOTRIPLO');
        produtos.add(produto);

        produto = criarProduto(10.1, 20, 'COMPLETODUPLO');
        produtos.add(produto);

        produto = criarProduto(15.1, 30, 'COMPLETOTRIPLO');
        produtos.add(produto);

        produto = criarProduto(20.1, 35, 'IDEALDUPLO');
        produtos.add(produto);

        produto = criarProduto(30.1, 40, 'IDEALTRIPLO');
        produtos.add(produto);

        produto = criarProduto(35.1, 50, 'EXCLUSIVODUPLO');
        produtos.add(produto);

        produto = criarProduto(40.1, 60, 'EXCLUSIVOTRIPLO');
        produtos.add(produto);

        produto = criarProduto(50.1, 70, 'REQUINTEDUPLO');
        produtos.add(produto);

        produto = criarProduto(60.1, 80, 'REQUINTETRIPLO');
        produtos.add(produto);

        produto = criarProduto(70.1, 90, 'PLUSDUPLO');
        produtos.add(produto);
                
        produto = criarProduto(80.1, 100, 'PLUSTRIPLO');
        produtos.add(produto);

        produto = criarProduto(90.1, 103, 'BLACKDUPLO');
        produtos.add(produto);

        produto = criarProduto(100.1, 140, 'BLACKTRIPLO');
        produtos.add(produto);

        insert produtos;
    }

    public static Administracao_Hotelaria__c criarHotel(String nome, Id idCidade, String idHotel) {
        Administracao_Hotelaria__c hotel = new Administracao_Hotelaria__c();

        hotel.Ativo__c = true;
        hotel.Hotel_Omnibees__c = nome;
        hotel.Id_do_Hotel_Omnibees__c = idHotel;
        hotel.Descricao_do_hotel_Omnibees__c = 'Este é um hotel qualquer';
        hotel.Localizacao__c = idCidade;
        hotel.RecordTypeId = AdministracaoHotelariaTipoDeRegistro.HOTEIS;
        hotel.Amenidades__c = '{"RoomAmenities":[{"RoomAmenity":"Ar Condicionado","Code":"2"},{"RoomAmenity":"Cofre para Computadores","Code":"262"},{"RoomAmenity":"Cofre","Code":"92"},{"RoomAmenity":"Apartamento para não Fumantes","Code":"74"},{"RoomAmenity":"Internet Wireless","Code":"123"},{"RoomAmenity":"Frigobar","Code":"88"},{"RoomAmenity":"Artigos para Banheiro","Code":"11"},{"RoomAmenity":"Ducha","Code":"142"},{"RoomAmenity":"Secador de cabelo","Code":"50"},{"RoomAmenity":"Banheiro privado","Code":"85"},{"RoomAmenity":"Tv com controle Remoto","Code":"90"},{"RoomAmenity":"Serviço de Despertar","Code":"116"},{"RoomAmenity":"Área de Estar","Code":"99"},{"RoomAmenity":"Banheira","Code":"13"},{"RoomAmenity":"Telefone","Code":"107"}],"HotelAmenities":[{"HotelAmenity":"Quartos para Deficientes","Code":"258"},{"HotelAmenity":"Lavanderia/Limpeza a seco","Code":"58"},{"HotelAmenity":"Aceita os principais cartões de crédito","Code":"10009"},{"HotelAmenity":"Acessibilidade para Cadeira de Rodas","Code":"101"},{"HotelAmenity":"Serviço de limpeza diário","Code":"50"},{"HotelAmenity":"Fotocópias","Code":"267"},{"HotelAmenity":"Recepção 24 horas","Code":"1"},{"HotelAmenity":"Estacionamento Gratuito","Code":"42"},{"HotelAmenity":"Piscina Exterior","Code":"66"},{"HotelAmenity":"Salas de Reuniões","Code":"24"},{"HotelAmenity":"Elevador","Code":"33"},{"HotelAmenity":"Free Wifi","Code":"10007"},{"HotelAmenity":"Academia gratuita","Code":"10006"}]}}';

        return hotel;
    }

    public static Administracao_Hotelaria__c criarCidadeRioDeJaneiro() {
        Administracao_Hotelaria__c cidadeRioDeJaneiro = new Administracao_Hotelaria__c();

        cidadeRioDeJaneiro.RecordTypeId = AdministracaoHotelariaTipoDeRegistro.CIDADES;
        cidadeRioDeJaneiro.Ativo__c = true;
        cidadeRioDeJaneiro.Cidade_Omnibees__c = 'Rio de Janeiro';
        cidadeRioDeJaneiro.Estado_Omnibees__c = 'Rio de Janeiro';
        cidadeRioDeJaneiro.Pais_Omnibees__c = 'Brasil';
        cidadeRioDeJaneiro.Id_da_cidade_Omnibees__c = '654321';
        cidadeRioDeJaneiro.Id_do_estado_Omnibees__c = '65982';
        cidadeRioDeJaneiro.Id_do_pais_Omnibees__c = '40';

        return cidadeRioDeJaneiro;
    }

    public static Administracao_Hotelaria__c obterPrimeiraCidadeEncontrada() {
        return [SELECT Id,
                    Cidade_Omnibees__c,
                    Pais_Omnibees__c,
                    Estado_Omnibees__c,
                    Id_da_cidade_Omnibees__c,
                    Sigla_do_estado_Omnibees__c
                FROM Administracao_Hotelaria__c
                WHERE RecordTypeId =: AdministracaoHotelariaTipoDeRegistro.CIDADES LIMIT 1];
    }

    public static Administracao_Hotelaria__c obterPrimeiroHotelEncontrado() {
        return [SELECT Id, 
                    Hotel_Omnibees__c,
                    Id_do_Hotel_Omnibees__c,
                    Descricao_do_hotel_Omnibees__c,
                    Localizacao__r.Cidade_Omnibees__c,
                    Localizacao__r.Sigla_do_estado_Omnibees__c,
                	Amenidades__c,
                    Localizacao__r.Pais_Omnibees__c
                FROM Administracao_Hotelaria__c
                WHERE RecordTypeId =: AdministracaoHotelariaTipoDeRegistro.HOTEIS LIMIT 1];
    }

    public static List<Administracao_Hotelaria__c> obterTodosOsHoteisEncontrados() {
        return [SELECT Id,
                    Hotel_Omnibees__c,
                    Id_do_Hotel_Omnibees__c,
                    Descricao_do_hotel_Omnibees__c,
                    Localizacao__r.Cidade_Omnibees__c,
                    Localizacao__r.Sigla_do_estado_Omnibees__c,
                    Localizacao__r.Pais_Omnibees__c
                FROM Administracao_Hotelaria__c
                WHERE RecordTypeId =: AdministracaoHotelariaTipoDeRegistro.HOTEIS];
    }
    
    public static Product2 criarProduto(Decimal valorMinimo, Decimal valorMaximo, String codProduto) {
        return new Product2 (
            Valor_Minimo__c = valorMinimo,
            Valor_Maximo__c = valorMaximo,
            ProductCode = codProduto,
            Name = codProduto,
            isActive = true);
    }

    private class Requisicao implements ObterDisponiblidadeHoteisOmnibeesUseCase.IRequisicao {
        private Integer codigo;
        private String pesquisarPor;
        private Boolean temPlanoDuplo;
        private Boolean isModify;
        private String numeroDaReserva;
        private String numeroDoQuarto;

        public Requisicao(Integer codigo, String pesquisarPor, Boolean temPlanoDuplo) {
            this.codigo = codigo;
            this.pesquisarPor = pesquisarPor;
            this.temPlanoDuplo= temPlanoDuplo;
            this.isModify = false;
        } 

        public Integer getCodigoDaCidade() {
            if (this.pesquisarPor == CIDADE) {
                return this.codigo;
            }
            return null;
        }

        public Integer getCodigoDoHotel() {
            if(this.pesquisarPor == HOTEL) {
                return this.codigo;
            }
            return null;
        }

        public Date getDataDeCheckIn() {
            return Date.today();
        }

        public Date getDataDeCheckOut() {
            return Date.today().addDays(10);
        }

        public List<Quarto> getQuartos() {
            return new List<Quarto>{new Quarto()};
        }

        public Boolean getTemPlanoDuplo() {
            return temPlanoDuplo;
        }

        public Boolean getIsModify() {
            return isModify;
        }

        public String getNumeroDaReserva() {
            return this.numeroDaReserva;
        }

        public String getNumeroDoQuarto() {
            return this.numeroDoQuarto;
        }

        public Integer getNumeroDaPagina() {
            return 1;
        }

        public String getIdentificadorDaResposta() {return null;}
        public List<AmenidadeDoHotel> getAmenidadesDoHotel() {return new List<AmenidadeDoHotel>{new AmenidadeDoHotel()};}
        public List<AmenidadeDoQuarto> getAmenidadesDosQuartos() {return new List<AmenidadeDoQuarto>{new AmenidadeDoQuarto()};}
        public List<Integer> getRegimesDeAlimentacao() {return null;}
    }

    private class Quarto implements ObterDisponiblidadeHoteisOmnibeesUseCase.IQuarto {

        public Integer getAdultos() {return 2;}
        public List<Crianca> getCriancas() {return new List<Crianca>{new Crianca()};}
    }

    private class Crianca implements ObterDisponiblidadeHoteisOmnibeesUseCase.ICrianca {

        public Integer getIdade() {return 5;}
    }

    private class AmenidadeDoHotel implements ObterDisponiblidadeHoteisOmnibeesUseCase.IAmenidadeDoHotel {

        public String obterCodigo() {return null;}
        public String obterAmenidade() {return null;}
    }

    private class AmenidadeDoQuarto implements ObterDisponiblidadeHoteisOmnibeesUseCase.IAmenidadeDoQuarto {

        public String obterCodigo() {return null;}
        public String obterAmenidade() {return null;}
    }

    private class DisponibilidadeHoteisOmnibeesCalloutStub implements ObterDisponiblidadeHoteisOmnibeesUseCase.IDisponibilidadeHoteisOmnibeesCallOut {
        public ObterDisponiblidadeHoteisOmnibeesUseCase.IDisponibilidadeHoteisOmnibeesResponse obter ( 
            ObterDisponiblidadeHoteisOmnibeesUseCase.IRequisicao requisicao
        ) {
            return new HotelAvailResponseStub();
        }

        public void salvarLog() {}
    }

    private class HotelAvailResponseStub implements ObterDisponiblidadeHoteisOmnibeesUseCase.IDisponibilidadeHoteisOmnibeesResponse {

        public List<ObterDisponiblidadeHoteisOmnibeesUseCase.IEstadiaEmQuarto> obterEstadiaEmQuartos() {
            return new List<ObterDisponiblidadeHoteisOmnibeesUseCase.IEstadiaEmQuarto>{new RoomStayStub()};
        }

        public Integer obterQuantidadeTotalDePaginas() {return 1;}
        public Integer obterQuantidadeTotalDeEstadiaEmQuartos() {return 1;}
        public Integer obterQuantidadeDeEstadiaEmQuartosNaPagina() {return 1;}
        public String obterIdentificadorDaResposta() {return 'cd8c1ab3-d980-46de-b7da-eb82f1c971a4';}

        public List<ObterDisponiblidadeHoteisOmnibeesUseCase.IAmenidadeDoHotel> obterTodasAsAmenidadesDoHotel() {
            return new List<AmenidadeDoHotelStub>{new AmenidadeDoHotelStub()};
        }

        public List<ObterDisponiblidadeHoteisOmnibeesUseCase.IAmenidadeDoQuarto> obterTodasAsAmenidadesDosQuartosDoHotel() {
            return new List<AmenidadeDoQuartoStub>{new AmenidadeDoQuartoStub()};
        }
    }

    private class RoomStayStub implements ObterDisponiblidadeHoteisOmnibeesUseCase.IEstadiaEmQuarto {
        public Boolean aceitaVoucher () {
            return true;
        }

        public String obterUrlDaImagemDoHotel() {
            return 'https://imagem.com/Images/1/Property/12.jpg';
        }

        public String obterEnderecoDoHotel() {
            return 'Rua do Hotel 1054 Brooklin';
        }

        public Integer obterRating() {
            return 5;
        }

        public Integer obterCodigoDoHotel() {
            return 1234;
        }

        public Decimal obterAmountAfterTaxMinimo() {
            return 5644.84;
        }

        public List<Decimal> obterAmountAfterTax() {
            Decimal valor = 19600.00;
            return new List<Decimal>{valor};
        }

        public List<Integer> obterRoomId() {
            return new List<Integer>{3555};
        }

        public List<Integer> obterNumeroRoomRates() {
            return new List<Integer>{1,2,3};
        }

        public List<Integer> obterRatePlanId() {
            return new List<Integer>{321};
        }
        
        public List<Integer> obterCurrencyCode() {
            return new List<Integer>{109, 34, 16};
        }

        public List<ObterDisponiblidadeHoteisOmnibeesUseCase.IRoomType> obterRoomTypes() {
            return new List<ObterDisponiblidadeHoteisOmnibeesUseCase.IRoomType>{new RoomTypeStub()};
        }

        public List<ObterDisponiblidadeHoteisOmnibeesUseCase.IRoomRate> obterRoomRates() {
            return new List<ObterDisponiblidadeHoteisOmnibeesUseCase.IRoomRate>{new RoomRateStub()};
        }

        public List<ObterDisponiblidadeHoteisOmnibeesUseCase.IRatePlan> obterRatePlans() {
            return new List<ObterDisponiblidadeHoteisOmnibeesUseCase.IRatePlan>{new RatePlansStub()};
        }
        
        public List<ObterDisponiblidadeHoteisOmnibeesUseCase.IRoomRate> obterRoomRatesComMenorTarifa() {
            OmnibeesData.RoomRate roomrate = OmnibeesDataFixture.criarRoomRate();
            return new List<ObterDisponiblidadeHoteisOmnibeesUseCase.IRoomRate>{roomrate};
        }
        
        public Integer obterCodigoPais() {return 12;}
        public String obterLatitudeDoHotel() {return '-23.5475';}
        public String obterLongitudeDoHotel() {return '-46.63611';}
    }

    private class AmenidadeDoHotelStub implements ObterDisponiblidadeHoteisOmnibeesUseCase.IAmenidadeDoHotel {

        public String obterCodigo() {return '23';}
        public String obterAmenidade() {return 'Academia';}
    }

    private class AmenidadeDoQuartoStub implements ObterDisponiblidadeHoteisOmnibeesUseCase.IAmenidadeDoQuarto {

        public String obterCodigo() {return '113';}
        public String obterAmenidade() {return '120 AC';}
    }

    private class RoomTypeStub implements ObterDisponiblidadeHoteisOmnibeesUseCase.IRoomType {

        public Integer obterRoomID() {return 3555;}
        public Integer obterMaxOccupancy() {return 3;}
        public Integer obterNumberOfUnits() { return 2; }
        public String obterRoomName() {return 'King Execute';}
        public ObterDisponiblidadeHoteisOmnibeesUseCase.IRoomDescription obterRoomDescription() {return new RoomDescriptionStub();}
    }

    private class RoomDescriptionStub implements ObterDisponiblidadeHoteisOmnibeesUseCase.IRoomDescription {

        public String obterDescription() {return 'Amplo, luminoso y exterior quarto de 27 m2 e com vistas para a Praça de Espanha e o Parque de Mª Luisa.';}
    }

    private class RoomRateStub implements ObterDisponiblidadeHoteisOmnibeesUseCase.IRoomRate {
        Integer RoomStayCandidateRPH = 15;
        Datetime EffectiveDate = System.Today();
        Datetime ExpireDate = System.today().addDays(3);
        Integer RatePlanID = 321;
        Integer RoomID = 3555;

        public Integer obterRoomId() {return 3555;}
        public Integer obterRatePlanId() {return 321;}
        public Decimal getTotalAfterTax() {return 165.25;}
        public Integer obterCurrencyCode() {return 1;}
        public Integer obterNumeroAdultos() {return 1;}
        public Integer obterNumeroCriancas() {return 1;}
        public Boolean aceitaPagamentoEmDolar() {return true;}
		public Boolean aceitaPagamentoEmEuro() {return true;}
        public Boolean aceitaPagamentoEmReal() {return true;}
        public Datetime getEffectiveDate() {return Datetime.newInstance(1960, 2, 17);}
        public Datetime getExpireDate() {return Datetime.newInstance(1960, 3, 17);}
        public Boolean getAmountIncludingMarkup() {return true;}
        public Boolean getAmountIsPackage() {return true;}
        public Integer obterRoomStayCandidateRPH() {return 1;}
    }

    private class RatePlansStub implements ObterDisponiblidadeHoteisOmnibeesUseCase.IRatePlan {

        public List<ObterDisponiblidadeHoteisOmnibeesUseCase.ICancelPenalties> obterPoliticasDeCancelamento() {
            return new List<ObterDisponiblidadeHoteisOmnibeesUseCase.ICancelPenalties>{new CancelPenaltiesStub()};
        }
        public Boolean aceitaPagamentoEmReal(){return true;}
        public Boolean aceitaPagamentoEmDolar(){return true;}
        public Boolean aceitaPagamentoEmEuro(){return true;}
        public OmnibeesData.MealsIncluded obterMealsIncluded(){return OmnibeesDataFixture.criarMealsIncluded();}
        public Integer obterRatePlanId() {return 321;}
        public String obterRegimeDeAlimentacao() {return 'Refeição Completa';}
        public Boolean almocoIncluso() {return true;}
        public Boolean jantaIncluso() {return true;}
        public Integer obterMealPlanCode() {return 987;}
        public Datetime obterDataDeCheckin() {return Datetime.newInstance(1960, 3, 17);}
        public String obterExtrasIncluidos() {return 'Extras incluídos: Estacionamento para 1 vaga incluso na diária.';}
    }

    private class CancelPenaltiesStub implements ObterDisponiblidadeHoteisOmnibeesUseCase.ICancelPenalties {
		public Boolean IsNonRefundable() {return true;}
        public ObterDisponiblidadeHoteisOmnibeesUseCase.IDeadLine obterDeadLine() {return null;}
        public ObterDisponiblidadeHoteisOmnibeesUseCase.IPenaltyDescription obterPenaltyDescription() {return new PenaltyDescriptionStub();}
        public void setNonRefundable(Boolean NonRefundable) {}
        public String obterDescription() { 
            return 'O prazo para cancelamentos e alterações sem cobrança é de 48 horas antes da data de entrada do hóspede. Em caso de cancelamento fora do prazo, será cobrado o valor referente a uma diária.';
        }
    }
    
    private class PenaltyDescriptionStub implements ObterDisponiblidadeHoteisOmnibeesUseCase.IPenaltyDescription{
        public String Name;
        public Integer Language;
        public String Description;

        public void setDescription(String Description)
        {
            this.Description = Description;
        }

        public String obterDescription()
        {
            return this.Description;
        }
    }

    private class NenhumHotelDisponivelOmnibeesCalloutStub implements ObterDisponiblidadeHoteisOmnibeesUseCase.IDisponibilidadeHoteisOmnibeesCallOut {
        public ObterDisponiblidadeHoteisOmnibeesUseCase.IDisponibilidadeHoteisOmnibeesResponse obter ( 
            ObterDisponiblidadeHoteisOmnibeesUseCase.IRequisicao requisicao
        ) {
            return new NenhumHotelDisponivelStub();
        }

        public void salvarLog() {}
    }

    private class NenhumHotelDisponivelStub implements ObterDisponiblidadeHoteisOmnibeesUseCase.IDisponibilidadeHoteisOmnibeesResponse {

        public List<ObterDisponiblidadeHoteisOmnibeesUseCase.IEstadiaEmQuarto> obterEstadiaEmQuartos() {
            return new List<ObterDisponiblidadeHoteisOmnibeesUseCase.IEstadiaEmQuarto>();
        }

        public Integer obterQuantidadeTotalDePaginas() {return 1;}
        public Integer obterQuantidadeTotalDeEstadiaEmQuartos() {return 0;}
        public Integer obterQuantidadeDeEstadiaEmQuartosNaPagina() {return 0;}
        public String obterIdentificadorDaResposta() {return 'cd8c1ab3-d980-46de-b7da-eb82f1c971a4';}

        public List<ObterDisponiblidadeHoteisOmnibeesUseCase.IAmenidadeDoHotel> obterTodasAsAmenidadesDoHotel() {
            return new List<AmenidadeDoHotelStub>();
        }

        public List<ObterDisponiblidadeHoteisOmnibeesUseCase.IAmenidadeDoQuarto> obterTodasAsAmenidadesDosQuartosDoHotel() {
            return new List<AmenidadeDoQuartoStub>();
        }
    }

    private class MaisDeUmHotelDisponivelOmnibeesCalloutStub implements ObterDisponiblidadeHoteisOmnibeesUseCase.IDisponibilidadeHoteisOmnibeesCallOut {

        public ObterDisponiblidadeHoteisOmnibeesUseCase.IDisponibilidadeHoteisOmnibeesResponse obter ( 
            ObterDisponiblidadeHoteisOmnibeesUseCase.IRequisicao requisicao
        ) {
            return new MaisDeUmHotelDisponivelStub();
        }

        public void salvarLog() {}
    }

    private class MaisDeUmHotelDisponivelStub implements ObterDisponiblidadeHoteisOmnibeesUseCase.IDisponibilidadeHoteisOmnibeesResponse {

        public List<ObterDisponiblidadeHoteisOmnibeesUseCase.IEstadiaEmQuarto> obterEstadiaEmQuartos() {
            return new List<ObterDisponiblidadeHoteisOmnibeesUseCase.IEstadiaEmQuarto> {
                new CopacabanaPalaceStub(), 
                new PalacioTangaraStub()
            };
        }

        public Integer obterQuantidadeTotalDePaginas() {return 1;}
        public Integer obterQuantidadeTotalDeEstadiaEmQuartos() {return 2;}
        public Integer obterQuantidadeDeEstadiaEmQuartosNaPagina() {return 2;}
        public String obterIdentificadorDaResposta() {return 'cd8c1ab3-d980-46de-b7da-eb82f1c971a4';}

        public List<ObterDisponiblidadeHoteisOmnibeesUseCase.IAmenidadeDoHotel> obterTodasAsAmenidadesDoHotel() {
            return new List<AmenidadeDoHotelStub>{new AmenidadeDoHotelStub()};
        }

        public List<ObterDisponiblidadeHoteisOmnibeesUseCase.IAmenidadeDoQuarto> obterTodasAsAmenidadesDosQuartosDoHotel() {
            return new List<AmenidadeDoQuartoStub>{new AmenidadeDoQuartoStub()};
        }
    }

    private class HotelCertDisponivelOmnibeesCalloutStub implements ObterDisponiblidadeHoteisOmnibeesUseCase.IDisponibilidadeHoteisOmnibeesCallOut {
        public ObterDisponiblidadeHoteisOmnibeesUseCase.IDisponibilidadeHoteisOmnibeesResponse obter ( 
            ObterDisponiblidadeHoteisOmnibeesUseCase.IRequisicao requisicao
        ) {
            return new HotelCertAvailResponseStub();
        }

        public void salvarLog() {}
    }

    private class HotelCertAvailResponseStub implements ObterDisponiblidadeHoteisOmnibeesUseCase.IDisponibilidadeHoteisOmnibeesResponse {

        public List<ObterDisponiblidadeHoteisOmnibeesUseCase.IEstadiaEmQuarto> obterEstadiaEmQuartos() {
            return new List<ObterDisponiblidadeHoteisOmnibeesUseCase.IEstadiaEmQuarto>{new HotelCertStub()};
        }

        public Integer obterQuantidadeTotalDePaginas() {return 1;}
        public Integer obterQuantidadeTotalDeEstadiaEmQuartos() {return 1;}
        public Integer obterQuantidadeDeEstadiaEmQuartosNaPagina() {return 1;}
        public String obterIdentificadorDaResposta() {return 'cd8c1ab3-d980-46de-b7da-eb82f1c971a4';}

        public List<ObterDisponiblidadeHoteisOmnibeesUseCase.IAmenidadeDoHotel> obterTodasAsAmenidadesDoHotel() {
            return new List<AmenidadeDoHotelStub>{new AmenidadeDoHotelStub()};
        }

        public List<ObterDisponiblidadeHoteisOmnibeesUseCase.IAmenidadeDoQuarto> obterTodasAsAmenidadesDosQuartosDoHotel() {
            return new List<AmenidadeDoQuartoStub>{new AmenidadeDoQuartoStub()};
        }
    }

    private class CopacabanaPalaceStub implements ObterDisponiblidadeHoteisOmnibeesUseCase.IEstadiaEmQuarto {
        public Boolean aceitaVoucher () {
            return true;
        }

        public String obterUrlDaImagemDoHotel() {
            return 'https://imagem.com/Images/1/Property/13.jpg';
        }

        public String obterEnderecoDoHotel() {
            return 'Av. Atlântica, 1702 - Copacabana, Rio de Janeiro';
        }

        public Integer obterCodigoDoHotel() {
            return 5678;
        }

        public Integer obterRating() {
            return 5;
        }

        public Decimal obterAmountAfterTaxMinimo() {
            return 5644.84;
        }
        
        public List<Integer> obterCurrencyCode(){
            Integer fator = 109;
            return new List<Integer>{fator};
        }

        public List<Decimal> obterAmountAfterTax() {
            Decimal valor = 600.00;
            return new List<Decimal>{valor};
        }
        
         public List<Integer> obterRoomId() {
            return new List<Integer>{3555};
        }

        public List<Integer> obterNumeroRoomRates() {
            return new List<Integer>{1,2,3};
        }
        
        public List<Integer> obterRatePlanId() {
            return new List<Integer>{321};
        }

        public List<ObterDisponiblidadeHoteisOmnibeesUseCase.IRoomType> obterRoomTypes() {
            return new List<ObterDisponiblidadeHoteisOmnibeesUseCase.IRoomType>{new RoomTypeStub()};
        }

        public List<ObterDisponiblidadeHoteisOmnibeesUseCase.IRoomRate> obterRoomRates() {
            return new List<ObterDisponiblidadeHoteisOmnibeesUseCase.IRoomRate>{new RoomRateStub()};
        }

        public List<ObterDisponiblidadeHoteisOmnibeesUseCase.IRatePlan> obterRatePlans() {
            return new List<ObterDisponiblidadeHoteisOmnibeesUseCase.IRatePlan>{new RatePlansStub()};
        }
        
        public List<ObterDisponiblidadeHoteisOmnibeesUseCase.IRoomRate> obterRoomRatesComMenorTarifa() {
            OmnibeesData.RoomRate roomrate = OmnibeesDataFixture.criarRoomRate();
            return new List<ObterDisponiblidadeHoteisOmnibeesUseCase.IRoomRate>{roomrate};
        }
		
        public Integer obterCodigoPais(){return 12;}
        public String obterLatitudeDoHotel() {return '-23.5475';}
        public String obterLongitudeDoHotel() {return '-46.63611';}
    }

    private class PalacioTangaraStub implements ObterDisponiblidadeHoteisOmnibeesUseCase.IEstadiaEmQuarto {

        public Boolean aceitaVoucher () {
            return true;
        }

        public String obterUrlDaImagemDoHotel() {
            return 'https://imagem.com/Images/1/Property/14.jpg';
        }

        public String obterEnderecoDoHotel() {
            return 'R. Dep. Laércio Corte, 1501 - Panamby, São Paulo';
        }

        public Integer obterCodigoDoHotel() {
            return 9876;
        }

        public Integer obterRating() {
            return 5;
        }
        
        public Decimal obterAmountAfterTaxMinimo() {
            return 5644.84;
        }

        public List<Decimal> obterAmountAfterTax() {
            Decimal valor = 600.00;
            return new List<Decimal>{valor};
        }

        public List<Integer> obterCurrencyCode(){
            Integer fator = 109;
            return new List<Integer>{fator};
        }

         public List<Integer> obterRoomId() {
            return new List<Integer>{3555};
        }

        public List<Integer> obterNumeroRoomRates() {
            return new List<Integer>{1,2,3};
        }

        public List<Integer> obterRatePlanId() {
            return new List<Integer>{321};
        }

        public List<ObterDisponiblidadeHoteisOmnibeesUseCase.IRoomType> obterRoomTypes() {
            return new List<ObterDisponiblidadeHoteisOmnibeesUseCase.IRoomType>{new RoomTypeStub()};
        }

        public List<ObterDisponiblidadeHoteisOmnibeesUseCase.IRoomRate> obterRoomRates() {
            return new List<ObterDisponiblidadeHoteisOmnibeesUseCase.IRoomRate>{new RoomRateStub()};
        }

        public List<ObterDisponiblidadeHoteisOmnibeesUseCase.IRatePlan> obterRatePlans() {
            return new List<ObterDisponiblidadeHoteisOmnibeesUseCase.IRatePlan>{new RatePlansStub()};
        }
        
        public List<ObterDisponiblidadeHoteisOmnibeesUseCase.IRoomRate> obterRoomRatesComMenorTarifa() {
            OmnibeesData.RoomRate roomrate = OmnibeesDataFixture.criarRoomRate();
            return new List<ObterDisponiblidadeHoteisOmnibeesUseCase.IRoomRate>{roomrate};
        }
		
        public Integer obterCodigoPais(){return 12;}

        public String obterLatitudeDoHotel() {return '-25.5475';}
        public String obterLongitudeDoHotel() {return '-49.63611';}
    }

    private class HotelCertStub implements ObterDisponiblidadeHoteisOmnibeesUseCase.IEstadiaEmQuarto {
        public Boolean aceitaVoucher () {
            return true;
        }

        public String obterUrlDaImagemDoHotel() {
            return 'https://imagem.com/Images/1054/Property/1054.jpg';
        }

        public String obterEnderecoDoHotel() {
            return 'Endereco do Hotel Cert 1054';
        }

        public Integer obterCodigoDoHotel() {
            return 1054;
        }

        public Integer obterRating() {
            return 5;
        }
        
        public Decimal obterAmountAfterTaxMinimo() {
            return 5644.84;
        }

        public List<Decimal> obterAmountAfterTax() {
            Decimal valor = 600.00;
            return new List<Decimal>{valor};
        }

        public List<Integer> obterCurrencyCode(){
            Integer fator = 109;
            return new List<Integer>{fator};
        }

         public List<Integer> obterRoomId() {
            return new List<Integer>{3555};
        }

        public List<Integer> obterNumeroRoomRates() {
            return new List<Integer>{1,2,3};
        }

        public List<Integer> obterRatePlanId() {
            return new List<Integer>{321};
        }

        public List<ObterDisponiblidadeHoteisOmnibeesUseCase.IRoomType> obterRoomTypes() {
            return new List<ObterDisponiblidadeHoteisOmnibeesUseCase.IRoomType>{new RoomTypeStub()};
        }

        public List<ObterDisponiblidadeHoteisOmnibeesUseCase.IRoomRate> obterRoomRates() {
            return new List<ObterDisponiblidadeHoteisOmnibeesUseCase.IRoomRate>{new RoomRateStub()};
        }

        public List<ObterDisponiblidadeHoteisOmnibeesUseCase.IRatePlan> obterRatePlans() {
            return new List<ObterDisponiblidadeHoteisOmnibeesUseCase.IRatePlan>{new RatePlansStub()};
        }
        
        public List<ObterDisponiblidadeHoteisOmnibeesUseCase.IRoomRate> obterRoomRatesComMenorTarifa() {
            OmnibeesData.RoomRate roomrate = OmnibeesDataFixture.criarRoomRate();
            return new List<ObterDisponiblidadeHoteisOmnibeesUseCase.IRoomRate>{roomrate};
        }
		
        public Integer obterCodigoPais(){return 12;}

        public String obterLatitudeDoHotel() {return '-29.5475';}
        public String obterLongitudeDoHotel() {return '-53.63611';}
    }

    private class HotelNaoAceitaVoucherCalloutStub implements ObterDisponiblidadeHoteisOmnibeesUseCase.IDisponibilidadeHoteisOmnibeesCallOut {
        public void salvarLog () {}

        public HotelNaoAceitaVoucherResponseStub obter (ObterDisponiblidadeHoteisOmnibeesUseCase.IRequisicao requisicao) {
            return new HotelNaoAceitaVoucherResponseStub();
        }
    }

    private class HotelNaoAceitaVoucherResponseStub implements ObterDisponiblidadeHoteisOmnibeesUseCase.IDisponibilidadeHoteisOmnibeesResponse {

        public List<ObterDisponiblidadeHoteisOmnibeesUseCase.IEstadiaEmQuarto> obterEstadiaEmQuartos () {
            return new List<ObterDisponiblidadeHoteisOmnibeesUseCase.IEstadiaEmQuarto> {
                new HotelNaoAceitaVoucherStub()
            };
        }

        public Integer obterQuantidadeTotalDePaginas() {return 1;}
        public Integer obterQuantidadeTotalDeEstadiaEmQuartos() {return 1;}
        public Integer obterQuantidadeDeEstadiaEmQuartosNaPagina() {return 1;}
        public String obterIdentificadorDaResposta() {return 'cd8c1ab3-d980-46de-b7da-eb82f1c971a4';}

        public List<ObterDisponiblidadeHoteisOmnibeesUseCase.IAmenidadeDoHotel> obterTodasAsAmenidadesDoHotel() {
            return new List<AmenidadeDoHotelStub>{new AmenidadeDoHotelStub()};
        }

        public List<ObterDisponiblidadeHoteisOmnibeesUseCase.IAmenidadeDoQuarto> obterTodasAsAmenidadesDosQuartosDoHotel() {
            return new List<AmenidadeDoQuartoStub>{new AmenidadeDoQuartoStub()};
        }
    }

    private class HotelNaoAceitaVoucherStub implements ObterDisponiblidadeHoteisOmnibeesUseCase.IEstadiaEmQuarto {

        public Boolean aceitaVoucher () {
            return false;
        }

        public String obterUrlDaImagemDoHotel() {
            return 'https://imagem.com/Images/9581/Property/9581.jpg';
        }

        public String obterEnderecoDoHotel() {
            return 'Rua das Flores, 81';
        }

        public Integer obterCodigoDoHotel() {
            return 9581;
        }

        public Integer obterRating() {
            return 5;
        }
        
        public Decimal obterAmountAfterTaxMinimo() {
            return 5644.84;
        }

        public List<Decimal> obterAmountAfterTax() {
            Decimal valor = 600.00;
            return new List<Decimal>{valor};
        }
        
        public List<Integer> obterCurrencyCode(){
            Integer fator = 109;
            return new List<Integer>{fator};
        }

         public List<Integer> obterRoomId() {
            return new List<Integer>{3555};
        }

        public List<Integer> obterNumeroRoomRates() {
            return new List<Integer>{1,2,3};
        }

        public List<Integer> obterRatePlanId() {
            return new List<Integer>{321};
        }

        public List<ObterDisponiblidadeHoteisOmnibeesUseCase.IRoomType> obterRoomTypes() {
            return new List<ObterDisponiblidadeHoteisOmnibeesUseCase.IRoomType>{new RoomTypeStub()};
        }

        public List<ObterDisponiblidadeHoteisOmnibeesUseCase.IRoomRate> obterRoomRates() {
            return new List<ObterDisponiblidadeHoteisOmnibeesUseCase.IRoomRate>{new RoomRateStub()};
        }

        public List<ObterDisponiblidadeHoteisOmnibeesUseCase.IRatePlan> obterRatePlans() {
            return new List<ObterDisponiblidadeHoteisOmnibeesUseCase.IRatePlan>{new RatePlansStub()};
        }
        
        public List<ObterDisponiblidadeHoteisOmnibeesUseCase.IRoomRate> obterRoomRatesComMenorTarifa() {
            OmnibeesData.RoomRate roomrate = OmnibeesDataFixture.criarRoomRate();
            return new List<ObterDisponiblidadeHoteisOmnibeesUseCase.IRoomRate>{roomrate};
        }

        public Integer obterCodigoPais(){return 12;}

        public String obterLatitudeDoHotel() {return '-35.5475';}
        public String obterLongitudeDoHotel() {return '-58.63611';}
    }
}