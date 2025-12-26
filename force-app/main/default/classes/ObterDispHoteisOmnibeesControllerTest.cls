@isTest
public class ObterDispHoteisOmnibeesControllerTest {

    private static final String CIDADE = 'Cidade';
    private static final String HOTEL = 'Hotel';

    @TestSetup
    public static void criarDados() {
        Request_Parameters__c request = new Request_Parameters__c ();
        request.Name = 'ObterDisponibilidadeDeHoteisOmnibees';
        request.Endpoint__c = '/api/Pull/GetHotelAvail';
        request.Content_Type__c = 'application/json';
        request.Method__c = 'POST';
        request.TimeOut__c = 120000;
        request.Named_Credential__c = 'Omnibees';
        insert request;

        Empresa__c configuracao = new Empresa__c();
        configuracao.Name = 'QtdMaximaDeHoteisPorPagina';
        configuracao.Valor__c = '50';
        insert configuracao;

        Administracao_Hotelaria__c cidade = TestUtils.criarAdministracaoDeHotelaria(false);
        cidade.Id_da_cidade_Omnibees__c = '2851556';
        cidade.RecordTypeId = AdministracaoHotelariaTipoDeRegistro.CIDADES;
        insert cidade;

        Administracao_Hotelaria__c pais = new Administracao_Hotelaria__c();
        pais.Id_do_pais_Omnibees__c = '40';
        pais.Moeda_corrente__c = 'Real';
        pais.RecordTypeId = AdministracaoHotelariaTipoDeRegistro.PAISES;
        pais.Pais_Omnibees__c = 'Brazil';
        insert pais;

        List<ConversaoOmnibees__c> conversoes = new List<ConversaoOmnibees__c>();

        ConversaoOmnibees__c cv = new ConversaoOmnibees__c();
        cv.Name = 'CodigoDolar';
        cv.Codigo_de_fator_de_moeda__c = 109;
        conversoes.add(cv);

        cv = new ConversaoOmnibees__c();
        cv.Name = 'FatorConversaoDolar';
        cv.Codigo_de_fator_de_moeda__c = 6;
        conversoes.add(cv);

        cv = new ConversaoOmnibees__c();
        cv.Name = 'CodigoEuro';
        cv.Codigo_de_fator_de_moeda__c = 34;
        conversoes.add(cv);

        cv = new ConversaoOmnibees__c();
        cv.Name = 'FatorConversaoEuro';
        cv.Codigo_de_fator_de_moeda__c = 7;
        conversoes.add(cv);

        insert conversoes;

        criarProdutos();

        User u;
        Account conta = TestUtils.criarConta(true);
        conta.Numero_do_Documento_1__c = '39137050826';
        update conta;
        Contact contato = TestUtils.criarContato(conta, true);

        u = new User(
            FirstName = 'TestFN2',
            LastName = 'TestLN2',
            Email = 'testsf2@invalid.com',
            ProfileId = [SELECT id FROM Profile WHERE UserLicense.Name LIKE '%Community%' LIMIT 1].Id,
            Username = 'testsf2vjkf2@invalidtest.com',
            Title = 'TestTitle',
            Alias = 'TeA2',
            TimeZoneSidKey = 'America/Sao_Paulo',
            LanguageLocaleKey = 'pt_BR',
            LocaleSidKey = 'pt_BR',
            EmailEncodingKey = 'UTF-8',
            ContactId = contato.Id,
            isActive = true
        );
        insert u;

        System.runAs(u){
            Contrato_Pai__c con = TestUtils.criarContratoPai(conta, false);
            con.Forma_Pagamento__c = OpportunityPickListsValues.CARTAO_CREDITO;
            insert con;
        }

        Contrato_Pai__c contratoPai = TestUtils.criarContratoPai(conta, true);
        Entitlement direito = TestUtils.criarDireito(true, conta);
        Administracao_de_Assuntos__c assunto = TestUtils.criarAssunto(true, direito);

        Opportunity oportunidade = TestUtils.criarOportunidade(conta, contato, OpportunityPickListsValues.DEBITO_CONTA, true);

        Case caso = TestUtils.criarCaso(true, conta, contato, assunto);

        Product2 produto = TestUtils.criarProdutoBasicoDuplo();
        insert produto;

        PricebookEntry entrada = TestUtils.criarPricebookEntry(Test.getStandardPricebookId(), produto, 300.90);
        insert entrada;

        SBQQ__Quote__c cotacao = TestUtils.criarCotacao(oportunidade, OpportunityPickListsValues.DEBITO_CONTA, true);
        SBQQ__QuoteLine__c linha = TestUtils.criarLinhaDeCotacao(cotacao, produto, entrada, 7);
        insert linha;

        Contract contratoFilho = TestUtils.criarContratoFilho(true, conta, contratoPai, Test.getStandardPricebookId());

        SBQQ__Subscription__c assinatura = TestUtils.criarAssinatura(true, conta, produto, contratoFilho, linha);
    }

    @isTest
    public static void obterDisponibilidadeDeHoteisPeloCodigoDaCidadeComSucessoTest() {
        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('GetHotelAvailResource');
        Test.setMock(HttpCalloutMock.class, mock);

        Case caso = TestUtils.obterPrimeiroCasoEncontrado();

        Administracao_Hotelaria__c cidadeSp = obterPrimeiraCidadeEncontrada();

        Administracao_Hotelaria__c hotel = criarHotel('Hotel Cert 1054', cidadeSp.Id, '1054');
        insert hotel;

        ObterDispHoteisOmnibeesController.Requisicao requisicao = montarRequisicao(Integer.valueOf(cidadeSp.Id_da_cidade_Omnibees__c), CIDADE);
        Test.startTest();
        ObterDispHoteisOmnibeesController.DisponibilidadeDeHoteisDTO dto = ObterDispHoteisOmnibeesController.executar(requisicao, caso.Id);
        Test.stopTest();
        List<Log__c> l = [SELECT Excecao__c FROM Log__c];
        for(Log__c lo : l) {
            System.debug('Excecao:' + lo);
        }

        System.assertEquals('Hotel Cert 1054', dto.hoteis[0].nomeDoHotel, 'O nome do hotel deveria ser Hotel Cert 1054');
        System.assertEquals('Sao Paulo', dto.hoteis[0].cidadeDoHotel, 'A cidade do hotel deveria ser Sao Paulo');
        System.assertEquals('SP', dto.hoteis[0].estadoDoHotel, 'A estado do hotel deveria ser SP');
        System.assertEquals('Brasil', dto.hoteis[0].paisDoHotel, 'O país do hotel deveria ser Brasil');
        System.assertEquals('Este é um hotel qualquer', dto.hoteis[0].descricaoDoHotel, 'A descrição do hotel deveria ser "Este é um hotel qualquer"');
        System.assertEquals('https://imageserviceV1-cert.omnibees.com/Images/1054/Property/12592.jpg', dto.hoteis[0].urlDaImagemDoHotel, 'A URL da imagem do hotel deveria ser essa');
        System.assertEquals('Rua do Hotel 1054\r\nBrooklin', dto.hoteis[0].enderecoDoHotel, 'O endereço do hotel deveria ser esse');

        System.assertEquals('113', dto.amenidadesDosQuartos[0].codigo, 'O código da amenidade deveria ser esse');
        System.assertEquals('120 AC', dto.amenidadesDosQuartos[0].amenidade, 'O nome da amenidade deveria ser esse');
        System.assertEquals('23', dto.amenidadesDosHoteis[0].codigo, 'O código da amenidade deveria ser esse');
        System.assertEquals('Academia', dto.amenidadesDosHoteis[0].amenidade, 'O nome da amenidade deveria ser esse');

        System.assertEquals('cd8c1ab3-d980-46de-b7da-eb82f1c971a4', dto.informacoesDePaginacao.identificadorDaResposta, 'Este deveria ser o indicador');
        System.assertEquals(1, dto.informacoesDePaginacao.quantidadeDeEstadiaEmQuartosNaPagina, 'Deveria ter apenas um hotel');
        System.assertEquals(1, dto.informacoesDePaginacao.quantidadeTotalDeEstadiaEmQuartos, 'Deveria ter apenas um hotel');
        System.assertEquals(1, dto.informacoesDePaginacao.quantidadeTotalDePaginas, 'Deveria ter apenas uma página');
    }

    @isTest
    public static void obterDisponibilidadeDeHoteisPeloCodigoDoHotelComSucessoTest() {
        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('GetHotelAvailResource');
        Test.setMock(HttpCalloutMock.class, mock);

        Case caso = TestUtils.obterPrimeiroCasoEncontrado();

        Administracao_Hotelaria__c hotelCert = criarHotel('Hotel Cert 1054', obterPrimeiraCidadeEncontrada().Id, '1054');
        insert hotelCert;

        ObterDispHoteisOmnibeesController.Requisicao requisicao = montarRequisicao(Integer.valueOf(hotelCert.Id_do_Hotel_Omnibees__c), HOTEL);

        Test.startTest();
        ObterDispHoteisOmnibeesController.DisponibilidadeDeHoteisDTO dto = ObterDispHoteisOmnibeesController.executar(requisicao, caso.Id);
        Test.stopTest();

        System.assertEquals('Hotel Cert 1054', dto.hoteis[0].nomeDoHotel, 'O nome do hotel deveria ser Hotel Cert 1054');
        System.assertEquals('Sao Paulo', dto.hoteis[0].cidadeDoHotel, 'A cidade do hotel deveria ser Sao Paulo');
        System.assertEquals('SP', dto.hoteis[0].estadoDoHotel, 'A estado do hotel deveria ser SP');
        System.assertEquals('Brasil', dto.hoteis[0].paisDoHotel, 'O país do hotel deveria ser Brasil');
        System.assertEquals('Este é um hotel qualquer', dto.hoteis[0].descricaoDoHotel, 'A descrição do hotel deveria ser "Este é um hotel qualquer"');
        System.assertEquals('https://imageserviceV1-cert.omnibees.com/Images/1054/Property/12592.jpg', dto.hoteis[0].urlDaImagemDoHotel, 'A URL da imagem do hotel deveria ser essa');
        System.assertEquals('Rua do Hotel 1054\r\nBrooklin', dto.hoteis[0].enderecoDoHotel, 'O endereço do hotel deveria ser esse');

        System.assertEquals('113', dto.amenidadesDosQuartos[0].codigo, 'O código da amenidade deveria ser esse');
        System.assertEquals('120 AC', dto.amenidadesDosQuartos[0].amenidade, 'O nome da amenidade deveria ser esse');
        System.assertEquals('23', dto.amenidadesDosHoteis[0].codigo, 'O código da amenidade deveria ser esse');
        System.assertEquals('Academia', dto.amenidadesDosHoteis[0].amenidade, 'O nome da amenidade deveria ser esse');

        System.assertEquals('cd8c1ab3-d980-46de-b7da-eb82f1c971a4', dto.informacoesDePaginacao.identificadorDaResposta, 'Este deveria ser o indicador');
        System.assertEquals(1, dto.informacoesDePaginacao.quantidadeDeEstadiaEmQuartosNaPagina, 'Deveria ter apenas um hotel');
        System.assertEquals(1, dto.informacoesDePaginacao.quantidadeTotalDeEstadiaEmQuartos, 'Deveria ter apenas um hotel');
        System.assertEquals(1, dto.informacoesDePaginacao.quantidadeTotalDePaginas, 'Deveria ter apenas uma página');
    }

    @isTest
    public static void nenhumHotelEncontradoDeveRetornarListaVaziaTest() {
        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('GetHotelAvailCidadeNaoEncontradaResource');
        Test.setMock(HttpCalloutMock.class, mock);

        Case caso = TestUtils.obterPrimeiroCasoEncontrado();

        Administracao_Hotelaria__c cidadeSp = obterPrimeiraCidadeEncontrada();

        Administracao_Hotelaria__c hotel = criarHotel('Hotel Cert 10', cidadeSp.Id, '10');
        insert hotel;

        ObterDispHoteisOmnibeesController.Requisicao requisicao = montarRequisicao(Integer.valueOf(cidadeSp.Id_da_cidade_Omnibees__c), CIDADE);

        Test.startTest();
        ObterDispHoteisOmnibeesController.DisponibilidadeDeHoteisDTO dto = ObterDispHoteisOmnibeesController.executar(requisicao, caso.Id);
        Test.stopTest();

        System.assert(dto.hoteis.isEmpty(), 'A lista deveria ser vazia');
    }

    @isTest
    public static void contratoPaiInativoOuCanceladoDeveRetornarMensagemDeErroTest() {
        List<Contrato_Pai__c> contratosPai = [SELECT Id, Status__c FROM Contrato_Pai__c];
        for(Contrato_Pai__c contratoPai : contratosPai) {
            contratoPai.Status__c = ContratoPaiPickListsValues.CANCELADO;
        }
        update contratosPai;

        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('GetHotelAvailResource');
        Test.setMock(HttpCalloutMock.class, mock);

        Case caso = TestUtils.obterPrimeiroCasoEncontrado();

        Administracao_Hotelaria__c hotelCert = criarHotel('Hotel Cert 1054', obterPrimeiraCidadeEncontrada().Id, '1054');
        insert hotelCert;

        ObterDispHoteisOmnibeesController.Requisicao requisicao = montarRequisicao(Integer.valueOf(hotelCert.Id_do_Hotel_Omnibees__c), HOTEL);

        Test.startTest();
        ObterDispHoteisOmnibeesController.DisponibilidadeDeHoteisDTO dto = ObterDispHoteisOmnibeesController.executar(requisicao, caso.Id);
        Test.stopTest();

        System.assertEquals(ObterDispHoteisOmnibeesController.CONTRATO_INATIVO_OU_CANCELADO, dto.erro, 'Deveria ter retornado esta mensagem de erro');
        System.assert(dto.hoteis.isEmpty(), 'Não deveria retornar hoteis');
    }

    @isTest
    public static void cenarioDeExcecaoTest() {
        Test.startTest();
        Case caso = TestUtils.obterPrimeiroCasoEncontrado();

        ObterDispHoteisOmnibeesController.DisponibilidadeDeHoteisDTO dto = ObterDispHoteisOmnibeesController.executar(new ObterDispHoteisOmnibeesController.Requisicao(), caso.Id);
        Test.stopTest();

        Log__c log = [SELECT Id, Excecao__c FROM Log__c WHERE Tipo__c =: LogTipo.EXCECAO];
        System.assert(log != null, 'Deveria ter gerado um log de excecao');
    }

    private static ObterDispHoteisOmnibeesController.Requisicao montarRequisicao(Integer codigo, String pesquisarPor) {
        ObterDispHoteisOmnibeesController.Requisicao requisicao = new ObterDispHoteisOmnibeesController.Requisicao();

        if(pesquisarPor == CIDADE) {
            requisicao.codigoDaCidade = codigo;
        }
        else {
            requisicao.codigoDoHotel = codigo;
        }

        requisicao.dataDeCheckIn = String.valueOf(Date.today());
        requisicao.dataDeCheckOut = String.valueOf(Date.today().addDays(10));

        ObterDispHoteisOmnibeesController.Quarto quarto = new ObterDispHoteisOmnibeesController.Quarto();
        quarto.adultos = 2;

        ObterDispHoteisOmnibeesController.Crianca crianca = new ObterDispHoteisOmnibeesController.Crianca();
        crianca.idade = 5;

        quarto.criancas = new List<ObterDispHoteisOmnibeesController.Crianca> {crianca};
        requisicao.quartos = new List<ObterDispHoteisOmnibeesController.Quarto> {quarto};

        ObterDispHoteisOmnibeesController.AmenidadeDoHotel amenidadeDoHotel = new ObterDispHoteisOmnibeesController.AmenidadeDoHotel();
        amenidadeDoHotel.codigo = '23';

        ObterDispHoteisOmnibeesController.AmenidadeDoQuarto amenidadeDoQuarto = new ObterDispHoteisOmnibeesController.AmenidadeDoQuarto();
        amenidadeDoQuarto.codigo = '113';

        requisicao.amenidadesDosHoteis = new List<ObterDispHoteisOmnibeesController.AmenidadeDoHotel>{amenidadeDoHotel};
        requisicao.amenidadesDosQuartos = new List<ObterDispHoteisOmnibeesController.AmenidadeDoQuarto>{amenidadeDoQuarto};

        return requisicao;
    }

    public static Administracao_Hotelaria__c criarHotel(String nome, Id idCidade, String idHotel) {
        Administracao_Hotelaria__c hotel = new Administracao_Hotelaria__c();

        hotel.Ativo__c = true;
        hotel.Hotel_Omnibees__c = nome;
        hotel.Id_do_Hotel_Omnibees__c = idHotel;
        hotel.Descricao_do_hotel_Omnibees__c = 'Este é um hotel qualquer';
        hotel.Localizacao__c = idCidade;
        hotel.RecordTypeId = AdministracaoHotelariaTipoDeRegistro.HOTEIS;

        return hotel;
    }

    public static Administracao_Hotelaria__c obterPrimeiraCidadeEncontrada() {
        return [SELECT Id,
                    Cidade_Omnibees__c,
                    Pais_Omnibees__c,
                    Estado_Omnibees__c,
                    Sigla_do_estado_Omnibees__c,
                    Id_da_cidade_Omnibees__c
                FROM Administracao_Hotelaria__c
                WHERE RecordTypeId =: AdministracaoHotelariaTipoDeRegistro.CIDADES LIMIT 1];
    }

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

    public static Product2 criarProduto(Decimal valorMinimo, Decimal valorMaximo, String codProduto) {
        return new Product2(
            Valor_Minimo__c = valorMinimo,
            Valor_Maximo__c = valorMaximo,
            ProductCode = codProduto,
            Name = codProduto,
            isActive = true);
    }
}