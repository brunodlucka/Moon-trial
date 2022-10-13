@isTest
public class DisponibilidadeHoteisOmnibeesCalloutTest {
    private static final String CIDADE = 'Cidade';
    private static final String HOTEL = 'Hotel';
    
    @TestSetup
    public static void setUp () {
        insert DispHoteisOmnibeesCalloutFixtures.criarConfiguracaoObterDisponibilidadeDeHoteisOmnibees();
        insert DispHoteisOmnibeesCalloutFixtures.criarConfiguracaoEmpresaQuantidadeMaximaDeHoteisPorPagina();
    }

    public static HospedesOmnibees criarHospedesDoQuartoComDoisAdultosDuasCriancas () {
        HospedesOmnibees hospedesDoQuarto = new HospedesOmnibees();

        hospedesDoQuarto.definirAdultos(2);

        CriancaOmnibees crianca1 = new CriancaOmnibees();
        CriancaOmnibees crianca2 = new CriancaOmnibees();

        crianca1.definirIdade(8);
        crianca2.definirIdade(12);

        hospedesDoQuarto.definirCriancas(new List<CriancaOmnibees> {
            crianca1,
            crianca2
        });
        
        return hospedesDoQuarto;
    }

    @isTest
    public static void obterDisponibilidadeDeHoteisPeloCodigoDaCidadeComSucessoTest() {
        Test.setMock(HttpCalloutMock.class, DispHoteisOmnibeesCalloutFixtures.criarMockDeSucesso());

        DisponibilidadeHoteisOmnibeesCallout callout = new DisponibilidadeHoteisOmnibeesCallout();

        Test.startTest();
        DisponibilidadeHoteisOmnibeesCallout.HotelAvailResponse response = callout.obter(new Requisicao(2851556, CIDADE));
        Integer quantidadeDeCalloutsEnviados = Limits.getCallouts();
        Test.stopTest();

        callout.salvarLog();
	
        OmnibeesData.RoomStay estadia = response.obterEstadiaEmQuartos()[0];

        String urlDaImagem = 'https://imageserviceV1-cert.omnibees.com/Images/1054/Property/12592.jpg';
        String endereco = 'Rua do Hotel 1054\r\nBrooklin';

        System.assert(response.EchoToken != null, 'O EchoToken não deveria ser nulo');
        System.assert(response.TimeStamp != null, 'O TimeStamp não deveria ser nulo');
        System.assert(response.RoomStaysType != null, 'O RoomStaysType não deveria ser nulo');
        System.assertEquals(1, response.obterEstadiaEmQuartos().size(), 'Deveria ter encontrado uma estadia');
        System.assertEquals(urlDaImagem, estadia.obterUrlDaImagemDoHotel(), 'Deveria ter encontrado uma estadia com essa url de imagem');
        System.assertEquals(endereco, estadia.obterEnderecoDoHotel(), 'Deveria ter encontrado uma estadia com esse endereco');
        System.assertEquals(1054, estadia.obterCodigoDoHotel(), 'Deveria ter encontrado uma estadia com esse código');

        System.assertEquals(1, quantidadeDeCalloutsEnviados, 'Deveria ter enviado somente um callout');
    }

    @isTest
    public static void cidadeNaoEncontradaTest() {
        Test.setMock(HttpCalloutMock.class, DispHoteisOmnibeesCalloutFixtures.criarMockDeCidadeNaoEncontrada());

        Test.startTest();
        DisponibilidadeHoteisOmnibeesCallout.HotelAvailResponse response = new DisponibilidadeHoteisOmnibeesCallout().obter(new Requisicao(12, CIDADE));
        Test.stopTest();

        System.assert(response.RoomStaysType == null, 'O RoomStaysType deveria ser nulo');
        System.assert(response.obterEstadiaEmQuartos().isEmpty(), 'Deveria retornar uma lista vazia');
    }

    @isTest
    public static void obterDisponibilidadeDeEntrada() {
        Test.setMock(HttpCalloutMock.class, DispHoteisOmnibeesCalloutFixtures.criarMockDeCidadeNaoEncontrada());

        DisponibilidadeHoteisOmnibeesCallout.Entrada entrada = new DisponibilidadeHoteisOmnibeesCallout.Entrada();
        entrada.setHospedes(new List<HospedesOmnibees> { criarHospedesDoQuartoComDoisAdultosDuasCriancas() });
        entrada.setCodigoDoHotel(2851556);
        entrada.setNumeroDoQuarto('1234');
        entrada.setNumeroDaReserva('RES040878-1054');
        entrada.setDataCheckIn(Date.today().addDays(5));
        entrada.setDataCheckOut(Date.today().addDays(10));

        Test.startTest();
        DisponibilidadeHoteisOmnibeesCallout.HotelAvailResponse response = new DisponibilidadeHoteisOmnibeesCallout().obter(entrada);
        Test.stopTest();

        System.assert(response.RoomStaysType == null);
    }

    @isTest
    public static void obterDisponibilidadeDeHoteisPeloCodigoDoHotelComSucessoTest() {
        Test.setMock(HttpCalloutMock.class, DispHoteisOmnibeesCalloutFixtures.criarMockDeSucesso());

        DisponibilidadeHoteisOmnibeesCallout callout = new DisponibilidadeHoteisOmnibeesCallout();

        Test.startTest();
        DisponibilidadeHoteisOmnibeesCallout.HotelAvailResponse response = callout.obter(new Requisicao(1054, HOTEL));
        Integer quantidadeDeCalloutsEnviados = Limits.getCallouts();
        Test.stopTest();

        callout.salvarLog();

        OmnibeesData.RoomStay estadia = response.obterEstadiaEmQuartos()[0];

        String urlDaImagem = 'https://imageserviceV1-cert.omnibees.com/Images/1054/Property/12592.jpg';
        String endereco = 'Rua do Hotel 1054\r\nBrooklin';

        System.assert(response.EchoToken != null, 'O EchoToken não deveria ser nulo');
        System.assert(response.TimeStamp != null, 'O TimeStamp não deveria ser nulo');
        System.assert(response.RoomStaysType != null, 'O RoomStaysType não deveria ser nulo');
        System.assertEquals(1, response.obterEstadiaEmQuartos().size(), 'Deveria ter encontrado uma estadia');
        System.assertEquals(urlDaImagem, estadia.obterUrlDaImagemDoHotel(), 'Deveria ter encontrado uma estadia com essa url de imagem');
        System.assertEquals(endereco, estadia.obterEnderecoDoHotel(), 'Deveria ter encontrado uma estadia com esse endereco');
        System.assertEquals(1054, estadia.obterCodigoDoHotel(), 'Deveria ter encontrado uma estadia com esse código');

        System.assertEquals(1, quantidadeDeCalloutsEnviados, 'Deveria ter enviado somente um callout');
    }
    
    @isTest
    static void paymentPoliciesTest() {
        DisponibilidadeHoteisOmnibeesCallout.AcceptedPayment ap = new DisponibilidadeHoteisOmnibeesCallout.AcceptedPayment();
        ap.GuaranteeTypeCode = 16;
        
        System.assertEquals(16, ap.obterFormaDePagamento());
        
        DisponibilidadeHoteisOmnibeesCallout.PaymentPolicies pp = new DisponibilidadeHoteisOmnibeesCallout.PaymentPolicies();
        pp.AcceptedPayments = new List<DisponibilidadeHoteisOmnibeesCallout.AcceptedPayment>{ap};
            
        System.assertEquals(1, pp.obterFormasDePagamentos().size());
    }
    
    @isTest
    static void tpaExtensionTest() {
        DisponibilidadeHoteisOmnibeesCallout.TpaExtensions tpa = new DisponibilidadeHoteisOmnibeesCallout.TpaExtensions();
        System.assertEquals(tpa.AmountIncludingMarkup, false);
        System.assertEquals(tpa.AmountNotIncludingMarkup, true);
    }


    private class Requisicao implements ObterDisponiblidadeHoteisOmnibeesUseCase.IRequisicao {
        private Integer codigo;
        private String pesquisarPor;

        public Requisicao(Integer codigo, String pesquisarPor) {
            this.codigo = codigo;
            this.pesquisarPor = pesquisarPor;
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
            return true;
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
}