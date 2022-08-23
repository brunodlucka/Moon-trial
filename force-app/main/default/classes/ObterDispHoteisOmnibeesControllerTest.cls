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

        Administracao_Hotelaria__c cidade = TestUtils.criarAdministracaoDeHotelaria(false);
        cidade.Id_da_cidade_Omnibees__c = '2851556';
        cidade.RecordTypeId = AdministracaoHotelariaTipoDeRegistro.CIDADES;
        insert cidade;
        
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
    }

    @isTest
    public static void obterDisponibilidadeDeHoteisPeloCodigoDaCidadeComSucessoTest() {
        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('GetHotelAvailResource');
        Test.setMock(HttpCalloutMock.class, mock);

        Administracao_Hotelaria__c cidadeSp = obterPrimeiraCidadeEncontrada();

        Administracao_Hotelaria__c hotel = criarHotel('Hotel Cert 1054', cidadeSp.Id, '1054');
        insert hotel;

        ObterDispHoteisOmnibeesController.Requisicao requisicao = montarRequisicao(Integer.valueOf(cidadeSp.Id_da_cidade_Omnibees__c), CIDADE);

        Test.startTest();
        ObterDispHoteisOmnibeesController.DisponibilidadeDeHoteisDTO dto = ObterDispHoteisOmnibeesController.executar(requisicao);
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
    }

    @isTest
    public static void obterDisponibilidadeDeHoteisPeloCodigoDoHotelComSucessoTest() {
        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('GetHotelAvailResource');
        Test.setMock(HttpCalloutMock.class, mock);

        Administracao_Hotelaria__c hotelCert = criarHotel('Hotel Cert 1054', obterPrimeiraCidadeEncontrada().Id, '1054');
        insert hotelCert;

        ObterDispHoteisOmnibeesController.Requisicao requisicao = montarRequisicao(Integer.valueOf(hotelCert.Id_do_Hotel_Omnibees__c), HOTEL);

        Test.startTest();
        ObterDispHoteisOmnibeesController.DisponibilidadeDeHoteisDTO dto = ObterDispHoteisOmnibeesController.executar(requisicao);
        Test.stopTest();
        System.debug('EDUARDO DTO ' + dto);

        System.assertEquals('Hotel Cert 1054', dto.hoteis[0].nomeDoHotel, 'O nome do hotel deveria ser Hotel Cert 1054');
        System.assertEquals('Sao Paulo', dto.hoteis[0].cidadeDoHotel, 'A cidade do hotel deveria ser Sao Paulo');
        System.assertEquals('SP', dto.hoteis[0].estadoDoHotel, 'A estado do hotel deveria ser SP');
        System.assertEquals('Brasil', dto.hoteis[0].paisDoHotel, 'O país do hotel deveria ser Brasil');
        System.assertEquals('Este é um hotel qualquer', dto.hoteis[0].descricaoDoHotel, 'A descrição do hotel deveria ser "Este é um hotel qualquer"');
        System.assertEquals('https://imageserviceV1-cert.omnibees.com/Images/1054/Property/12592.jpg', dto.hoteis[0].urlDaImagemDoHotel, 'A URL da imagem do hotel deveria ser essa');
        System.assertEquals('Rua do Hotel 1054\r\nBrooklin', dto.hoteis[0].enderecoDoHotel, 'O endereço do hotel deveria ser esse');
    }

    @isTest
    public static void nenhumHotelEncontradoDeveRetornarListaVaziaTest() {
        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('GetHotelAvailCidadeNaoEncontradaResource');
        Test.setMock(HttpCalloutMock.class, mock);

        Administracao_Hotelaria__c cidadeSp = obterPrimeiraCidadeEncontrada();

        Administracao_Hotelaria__c hotel = criarHotel('Hotel Cert 10', cidadeSp.Id, '10');
        insert hotel;

        ObterDispHoteisOmnibeesController.Requisicao requisicao = montarRequisicao(Integer.valueOf(cidadeSp.Id_da_cidade_Omnibees__c), CIDADE);

        Test.startTest();
        ObterDispHoteisOmnibeesController.DisponibilidadeDeHoteisDTO dto = ObterDispHoteisOmnibeesController.executar(requisicao);
        Test.stopTest();

        System.assert(dto.hoteis.isEmpty(), 'A lista deveria ser vazia');
    }

    @isTest
    public static void cenarioDeExcecaoTest() {
        Test.startTest();
        ObterDispHoteisOmnibeesController.DisponibilidadeDeHoteisDTO dto = ObterDispHoteisOmnibeesController.executar(new ObterDispHoteisOmnibeesController.Requisicao());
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

        requisicao.dataDeCheckIn = Date.today();
        requisicao.dataDeCheckOut = Date.today().addDays(10);

        ObterDispHoteisOmnibeesController.Quarto quarto = new ObterDispHoteisOmnibeesController.Quarto();
        quarto.adultos = 2;
        
        ObterDispHoteisOmnibeesController.Crianca crianca = new ObterDispHoteisOmnibeesController.Crianca();
        crianca.idade = 5;

        quarto.criancas = new List<ObterDispHoteisOmnibeesController.Crianca> {crianca};

        requisicao.quartos = new List<ObterDispHoteisOmnibeesController.Quarto> {quarto};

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
		
        produto = criarProduto(0, 161.37, 'BASICODUPLO');
        produtos.add(produto);
        
        produto = criarProduto(0, 198.63, 'BASICOTRIPLO');
        produtos.add(produto);
        
        produto = criarProduto(161.38, 271.26, 'COMPLETODUPLO');
        produtos.add(produto);
        
        produto = criarProduto(198.64, 321.66, 'COMPLETOTRIPLO');
        produtos.add(produto);
        
        produto = criarProduto(271.27, 381.15, 'IDEALDUPLO');
        produtos.add(produto);
        
        produto = criarProduto(312.67, 444.69, 'IDEALTRIPLO');
        produtos.add(produto);
        
        produto = criarProduto(381.16, 558.49, 'EXCLUSIVODUPLO');
        produtos.add(produto);
        
        produto = criarProduto(447.70, 618.30, 'EXCLUSIVOTRIPLO');
        produtos.add(produto);
        
        produto = criarProduto(558.49, 758.49, 'REQUINTEDUPLO');
        produtos.add(produto);
        
        produto = criarProduto(618.31, 818.31, 'REQUINTETRIPLO');
        produtos.add(produto);
        
        produto = criarProduto(758.5, 958.5, 'PLUSDUPLO');
        produtos.add(produto);
                
        produto = criarProduto(818.32, 1018.32, 'PLUSTRIPLO');
        produtos.add(produto);
        
        produto = criarProduto(958.51, 1395, 'BLACKDUPLO');
        produtos.add(produto);
        
		produto = criarProduto(1018.33, 1460.09, 'BLACKTRIPLO');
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