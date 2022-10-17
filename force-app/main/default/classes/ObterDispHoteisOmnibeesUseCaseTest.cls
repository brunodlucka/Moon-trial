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
        
        insert new ConversaoOmnibees__c(Codigo_de_fator_de_moeda__c=109,Name='CodigoDolar');
        insert new ConversaoOmnibees__c(Codigo_de_fator_de_moeda__c=34,Name='CodigoEuro');
        insert new ConversaoOmnibees__c(Codigo_de_fator_de_moeda__c=6,Name='FatorConversaoDolar');
        insert new ConversaoOmnibees__c(Codigo_de_fator_de_moeda__c=7,Name='FatorConversaoEuro');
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
    }

 	@isTest
    public static void deveRetornarHoteisTest() {
        Administracao_Hotelaria__c cidadeSp = obterPrimeiraCidadeEncontrada();

        Administracao_Hotelaria__c hotel = criarHotel('Hotel Cert 1010', cidadeSp.Id, '1234');
        insert hotel;

        ObterDisponiblidadeHoteisOmnibeesUseCase.IRequisicao requisicao = new Requisicao(Integer.valueOf(cidadeSp.Id_da_cidade_Omnibees__c), CIDADE, true);

        List<ObterDisponiblidadeHoteisOmnibeesUseCase.DetalhesDoHotel> detalhesDosHoteis = new ObterDisponiblidadeHoteisOmnibeesUseCase(
            new DisponibilidadeHoteisOmnibeesCalloutStub(),
            new AdministracaoHotelariaRepository()
        ).executar(requisicao);
        //System.debug('FLEX' + detalhesDosHoteis[0].obterClassificacao());

        System.assertEquals('Hotel Cert 1010', detalhesDosHoteis[0].obterNomeDoHotel(), 'O nome do hotel deveria ser Hotel Cert 1010');
        System.assertEquals('Sao Paulo', detalhesDosHoteis[0].obterCidadeDoHotel(), 'A cidade do hotel deveria ser Sao Paulo');
        System.assertEquals('SP', detalhesDosHoteis[0].obterEstadoDoHotel(), 'O estado do hotel deveria ser SP');
        System.assertEquals('Brasil', detalhesDosHoteis[0].obterPaisDoHotel(), 'O país do hotel deveria ser Brasil');
        System.assertEquals('Este é um hotel qualquer', detalhesDosHoteis[0].obterDescricaoDoHotel(), 'A descrição do hotel deveria ser "Este é um hotel qualquer"');
        System.assertEquals('https://imagem.com/Images/1/Property/12.jpg', detalhesDosHoteis[0].obterUrlDaImagemDoHotel(), 'A URL da imagem do hotel deveria ser essa');
        System.assertEquals('Rua do Hotel 1054 Brooklin', detalhesDosHoteis[0].obterEnderecoDoHotel(), 'O endereço do hotel deveria ser esse');
        System.assertEquals('FLEX', detalhesDosHoteis[0].obterClassificacao()[0]);
        System.assertEquals(11760.00, detalhesDosHoteis[0].obterValoresDeTaxaDiaria()[0]);

        System.assertEquals(321, detalhesDosHoteis[0].obterRatePlanId()[0]);
        System.assertEquals(3555, detalhesDosHoteis[0].obterRoomID()[0]);
        System.assertEquals(1234, detalhesDosHoteis[0].obterHotelCode());
        System.assertEquals(1, detalhesDosHoteis[0].obterRoomTypes().size());

        System.assert(!detalhesDosHoteis[0].obterRoomTypes().isEmpty(),'A lista não deveria ser vazia');
        System.assert(!detalhesDosHoteis[0].obterRoomRates().isEmpty(),'A lista não deveria ser vazia');
        System.assert(!detalhesDosHoteis[0].obterRatePlans().isEmpty(),'A lista não deveria ser vazia');
        System.assertEquals('-23.5475', detalhesDosHoteis[0].obterLatitudeDoHotel(), 'A latitude devia ser -23.5475');
        System.assertEquals('-46.63611', detalhesDosHoteis[0].obterLongitudeDoHotel(), 'A latitude devia ser -46.63611');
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
        List<ObterDisponiblidadeHoteisOmnibeesUseCase.DetalhesDoHotel> detalhesDosHoteis = new ObterDisponiblidadeHoteisOmnibeesUseCase (
            new NenhumHotelDisponivelOmnibeesCalloutStub(),
            new AdministracaoHotelariaRepository()).executar(new Requisicao(10, CIDADE, true));

        System.assert(detalhesDosHoteis.isEmpty(), 'Deveria retornar uma lista vazia');
    }

    @isTest
    public static void maisDeUmHotelEncontradoTest() {
        Administracao_Hotelaria__c cidadeRioDeJaneiro = criarCidadeRioDeJaneiro();
        insert cidadeRioDeJaneiro;

        Administracao_Hotelaria__c hotelTangara = criarHotel('Palacio Tangara', cidadeRioDeJaneiro.Id, '9876');
        Administracao_Hotelaria__c hotelCopacabanaPalace = criarHotel('Copacabana Palace', cidadeRioDeJaneiro.Id, '5678');
        insert new List<Administracao_Hotelaria__c>{hotelTangara, hotelCopacabanaPalace};

        ObterDisponiblidadeHoteisOmnibeesUseCase.IRequisicao requisicao = new Requisicao(Integer.valueOf(cidadeRioDeJaneiro.Id_da_cidade_Omnibees__c), CIDADE, true);

        List<ObterDisponiblidadeHoteisOmnibeesUseCase.DetalhesDoHotel> detalhesDosHoteis = new ObterDisponiblidadeHoteisOmnibeesUseCase (
            new MaisDeUmHotelDisponivelOmnibeesCalloutStub(),
            new AdministracaoHotelariaRepository()).executar(requisicao);

        System.assertEquals(2, detalhesDosHoteis.size(), 'Deveria retornar dois hoteis');

        System.assertEquals('Copacabana Palace', detalhesDosHoteis[0].obterNomeDoHotel(), 'O nome do hotel deveria ser Copacabana Palace');
        System.assertEquals('Rio de Janeiro', detalhesDosHoteis[0].obterCidadeDoHotel(), 'A cidade do hotel deveria ser Rio de Janeiro');
        System.assertEquals('RJ', detalhesDosHoteis[0].obterEstadoDoHotel(), 'O estado do hotel deveria ser RJ');
        System.assertEquals('Brasil', detalhesDosHoteis[0].obterPaisDoHotel(), 'O país do hotel deveria ser Brasil');
        System.assertEquals('Este é um hotel qualquer', detalhesDosHoteis[0].obterDescricaoDoHotel(), 'A descrição do hotel deveria ser "Este é um hotel qualquer"');
        System.assertEquals('https://imagem.com/Images/1/Property/13.jpg', detalhesDosHoteis[0].obterUrlDaImagemDoHotel(), 'A URL da imagem do hotel deveria ser essa');
        System.assertEquals('Av. Atlântica, 1702 - Copacabana, Rio de Janeiro', detalhesDosHoteis[0].obterEnderecoDoHotel(), 'O endereço do hotel deveria ser esse');
        System.assert(!detalhesDosHoteis[0].obterRoomTypes().isEmpty(),'A lista não deveria ser vazia');
        System.assert(!detalhesDosHoteis[0].obterRoomRates().isEmpty(),'A lista não deveria ser vazia');
        System.assert(!detalhesDosHoteis[0].obterRatePlans().isEmpty(),'A lista não deveria ser vazia');
        System.assertEquals('-23.5475', detalhesDosHoteis[0].obterLatitudeDoHotel(), 'A latitude devia ser -23.5475');
        System.assertEquals('-46.63611', detalhesDosHoteis[0].obterLongitudeDoHotel(), 'A latitude devia ser -46.63611');

        System.assertEquals('Palacio Tangara', detalhesDosHoteis[1].obterNomeDoHotel(), 'O nome do hotel deveria ser Palacio Tangara');
        System.assertEquals('Rio de Janeiro', detalhesDosHoteis[1].obterCidadeDoHotel(), 'A cidade do hotel deveria ser Rio de Janeiro');
        System.assertEquals('RJ', detalhesDosHoteis[1].obterEstadoDoHotel(), 'O estado do hotel deveria ser RJ');
        System.assertEquals('Brasil', detalhesDosHoteis[1].obterPaisDoHotel(), 'O país do hotel deveria ser Brasil');
        System.assertEquals('Este é um hotel qualquer', detalhesDosHoteis[1].obterDescricaoDoHotel(), 'A descrição do hotel deveria ser "Este é um hotel qualquer"');
        System.assertEquals('https://imagem.com/Images/1/Property/14.jpg', detalhesDosHoteis[1].obterUrlDaImagemDoHotel(), 'A URL da imagem do hotel deveria ser essa');
        System.assertEquals('R. Dep. Laércio Corte, 1501 - Panamby, São Paulo', detalhesDosHoteis[1].obterEnderecoDoHotel(), 'O endereço do hotel deveria ser esse');
        System.assertEquals('-25.5475', detalhesDosHoteis[1].obterLatitudeDoHotel(), 'A latitude devia ser -25.5475');
        System.assertEquals('-49.63611', detalhesDosHoteis[1].obterLongitudeDoHotel(), 'A latitude devia ser -49.63611');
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

        List<ObterDisponiblidadeHoteisOmnibeesUseCase.DetalhesDoHotel> detalhesDosHoteis = new ObterDisponiblidadeHoteisOmnibeesUseCase (
            new MaisDeUmHotelDisponivelOmnibeesCalloutStub(),
            new AdministracaoHotelariaRepository()).executar(requisicao);

        System.assertEquals(hoteis.size(), detalhesDosHoteis.size(), 'As listas deveriam ter o mesmo tamanho');
    }

    @isTest
    public static void obterDisponibilidadeDeHoteisPeloCodigoDoHotelComSucessoTest() {
        Administracao_Hotelaria__c hotelCert = criarHotel('Hotel Cert 1054', obterPrimeiraCidadeEncontrada().Id, '1054');
        insert hotelCert;

        ObterDisponiblidadeHoteisOmnibeesUseCase.IRequisicao requisicao = new Requisicao(Integer.valueOf(hotelCert.Id_do_Hotel_Omnibees__c), HOTEL, true);

        List<ObterDisponiblidadeHoteisOmnibeesUseCase.DetalhesDoHotel> detalhesDosHoteis = new ObterDisponiblidadeHoteisOmnibeesUseCase(
            new HotelCertDisponivelOmnibeesCalloutStub(),
            new AdministracaoHotelariaRepository()
        ).executar(requisicao);

        System.assertEquals('Hotel Cert 1054', detalhesDosHoteis[0].obterNomeDoHotel(), 'O nome do hotel deveria ser Hotel Cert 1054');
        System.assertEquals('Sao Paulo', detalhesDosHoteis[0].obterCidadeDoHotel(), 'A cidade do hotel deveria ser Sao Paulo');
        System.assertEquals('SP', detalhesDosHoteis[0].obterEstadoDoHotel(), 'O estado do hotel deveria ser SP');
        System.assertEquals('Brasil', detalhesDosHoteis[0].obterPaisDoHotel(), 'O país do hotel deveria ser Brasil');
        System.assertEquals('Este é um hotel qualquer', detalhesDosHoteis[0].obterDescricaoDoHotel(), 'A descrição do hotel deveria ser "Este é um hotel qualquer"');
        System.assertEquals('https://imagem.com/Images/1054/Property/1054.jpg', detalhesDosHoteis[0].obterUrlDaImagemDoHotel(), 'A URL da imagem do hotel deveria ser essa');
        System.assertEquals('Endereco do Hotel Cert 1054', detalhesDosHoteis[0].obterEnderecoDoHotel(), 'O endereço do hotel deveria ser esse');
    }
	
    @isTest
    public static void deveFiltrarQuandoHotelNaoAceitarVoucher () {
        ObterDisponiblidadeHoteisOmnibeesUseCase obterDisponiblidadeHoteisOmnibeesUseCase = new ObterDisponiblidadeHoteisOmnibeesUseCase(
            new HotelNaoAceitaVoucherCalloutStub(),
            new AdministracaoHotelariaRepository()
        );

        List<ObterDisponiblidadeHoteisOmnibeesUseCase.DetalhesDoHotel> resposta = obterDisponiblidadeHoteisOmnibeesUseCase.executar(new Requisicao(9581, HOTEL, true));

        System.assert(resposta.isEmpty());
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
        return new Product2(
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
        public Boolean getTemPlanoDuplo(){
            return temPlanoDuplo;
        }
        public Boolean getIsModify(){
            return isModify;
        }

        public String getNumeroDaReserva() {
            return this.numeroDaReserva;
        }  
        public String getNumeroDoQuarto() {
            return this.numeroDoQuarto;
        }          
    }

    private class Quarto implements ObterDisponiblidadeHoteisOmnibeesUseCase.IQuarto {

        public Integer getAdultos() {
            return 2;
        }

        public List<Crianca> getCriancas() {
            return new List<Crianca>{new Crianca()};
        }
    }

    private class Crianca implements ObterDisponiblidadeHoteisOmnibeesUseCase.ICrianca {

        public Integer getIdade() {
            return 5;
        }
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

    private class RoomTypeStub implements ObterDisponiblidadeHoteisOmnibeesUseCase.IRoomType {

        public Integer obterRoomID() {return 3555;}
        public Integer obterMaxOccupancy() {return 3;}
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