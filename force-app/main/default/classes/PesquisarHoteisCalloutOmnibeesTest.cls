@IsTest
public class PesquisarHoteisCalloutOmnibeesTest {
    @TestSetup
    static void configurar () {        
        insert PesquisarHoteisCalloutOmnibeesFixtures.criarConfiguracaoPesquisarHoteisOmnibees();
    }

    @IsTest
    public static void deveMontarRequisicaoComDadosValidos () {
        PesquisarHoteisCalloutOmnibees callout = new PesquisarHoteisCalloutOmnibees();

        PesquisarHoteisCalloutOmnibees.PesquisarHoteisRequisicaoOmnibees requisicao = callout.criarRequisicaoPeloCodigoDoEstado(25);

        System.assertEquals(true, requisicao.Criteria.AvailableOnlyIndicator);
        System.assertEquals(25, requisicao.Criteria.Criterion.Address.StateProvCode);
    }

    @IsTest
    public static void deveMontarRequisicaoDePesquisaPeloCodigoDoHotelComDadosValidos () {
        PesquisarHoteisCalloutOmnibees callout = new PesquisarHoteisCalloutOmnibees();

        PesquisarHoteisCalloutOmnibees.PesquisarHoteisRequisicaoOmnibees requisicao = callout.criarRequisicaoPeloCodigoDoHotel(12224);

        System.assertEquals(true, requisicao.Criteria.AvailableOnlyIndicator);
    }

    @IsTest
    public static void deveObterDadosValidosQuandoHouverSucesso () {
        Test.setMock(HttpCalloutMock.class, PesquisarHoteisCalloutOmnibeesFixtures.criarMockDeSucesso());

        PesquisarHoteisCalloutOmnibees callout = new PesquisarHoteisCalloutOmnibees();

        Test.startTest();

        PesquisarHoteisCalloutOmnibees.PesquisarHoteisRespostaOmnibees resposta = callout.pesquisarPorCodigoDoEstado(25);

        Test.stopTest();

        List<PesquisarHoteisCalloutOmnibees.Property> propriedades = resposta.obterPropriedades();

        System.assertEquals(2, propriedades.size());

        PesquisarHoteisCalloutOmnibees.Property propriedadeA = propriedades[0];

        System.assertEquals(12224, propriedadeA.obterCodigoDoHotel());
        System.assertEquals('Clever PMS', propriedadeA.obterNomeDoHotel());
        System.assertEquals(null, propriedadeA.obterDescricaoDoHotel());
        
        System.assertEquals('',propriedadeA.obterEnderecoHotel());
        
        System.assertEquals(2851556, propriedadeA.obterCodigoDaCidade());
        System.assertEquals('Sao Paulo', propriedadeA.obterNomeDaCidade());

        System.assertEquals(6362053, propriedadeA.obterCodigoDoEstado());
        System.assertEquals('Sao Paulo', propriedadeA.obterNomeDoEstado());

        System.assertEquals(40, propriedadeA.obterCodigoDoPais());
        System.assertEquals('Brasil', propriedadeA.obterNomeDoPais());

        PesquisarHoteisCalloutOmnibees.Property propriedadeB = propriedades[1];

        System.assertEquals(1000, propriedadeB.obterCodigoDoHotel());
        System.assertEquals('Hotel Cert 1000', propriedadeB.obterNomeDoHotel());
        System.assertEquals('Comfort, Modernity and Safety.', propriedadeB.obterDescricaoDoHotel());
        
        System.assertEquals('Rua do Hotel 1000 São Paulo',propriedadeB.obterEnderecoHotel());
        
        System.assertEquals(2851556, propriedadeB.obterCodigoDaCidade());
        System.assertEquals('Sao Paulo', propriedadeB.obterNomeDaCidade());

        System.assertEquals(6362053, propriedadeB.obterCodigoDoEstado());
        System.assertEquals('Sao Paulo', propriedadeB.obterNomeDoEstado());

        System.assertEquals(40, propriedadeB.obterCodigoDoPais());
        System.assertEquals('Brasil', propriedadeB.obterNomeDoPais());
    }

    @IsTest
    public static void deveObterDadosValidosQuandoHouverSucessoNaPesquisaPeloCodigoDoHotel () {
        Test.setMock(HttpCalloutMock.class, PesquisarHoteisCalloutOmnibeesFixtures.criarMockDeSucesso());

        PesquisarHoteisCalloutOmnibees callout = new PesquisarHoteisCalloutOmnibees(new Log());

        Test.startTest();
        PesquisarHoteisCalloutOmnibees.PesquisarHoteisRespostaOmnibees resposta = callout.pesquisarPorCodigoDoHotel(12224);
        callout.salvarLog();
        Test.stopTest();

        List<PesquisarHoteisCalloutOmnibees.Property> propriedades = resposta.obterPropriedades();

        System.assertEquals(2, propriedades.size());

        PesquisarHoteisCalloutOmnibees.Property propriedadeA = propriedades[0];

        System.assertEquals(12224, propriedadeA.obterCodigoDoHotel());
        System.assertEquals('Clever PMS', propriedadeA.obterNomeDoHotel());
        System.assertEquals(null, propriedadeA.obterDescricaoDoHotel());
        
        System.assertEquals(2851556, propriedadeA.obterCodigoDaCidade());
        System.assertEquals('Sao Paulo', propriedadeA.obterNomeDaCidade());

        System.assertEquals(6362053, propriedadeA.obterCodigoDoEstado());
        System.assertEquals('Sao Paulo', propriedadeA.obterNomeDoEstado());

        System.assertEquals(40, propriedadeA.obterCodigoDoPais());
        System.assertEquals('Brasil', propriedadeA.obterNomeDoPais());

        PesquisarHoteisCalloutOmnibees.Property propriedadeB = propriedades[1];

        System.assertEquals(1000, propriedadeB.obterCodigoDoHotel());
        System.assertEquals('Hotel Cert 1000', propriedadeB.obterNomeDoHotel());
        System.assertEquals('Comfort, Modernity and Safety.', propriedadeB.obterDescricaoDoHotel());
        
        System.assertEquals(2851556, propriedadeB.obterCodigoDaCidade());
        System.assertEquals('Sao Paulo', propriedadeB.obterNomeDaCidade());

        System.assertEquals(6362053, propriedadeB.obterCodigoDoEstado());
        System.assertEquals('Sao Paulo', propriedadeB.obterNomeDoEstado());

        System.assertEquals(40, propriedadeB.obterCodigoDoPais());
        System.assertEquals('Brasil', propriedadeB.obterNomeDoPais());

        System.assertEquals('02:00 PM', propriedadeB.obterPoliticas().obterHoraDeCheckIn());
        System.assertEquals('12:00 PM', propriedadeB.obterPoliticas().obterHoraDeCheckOut());
        System.assert(resposta.obterHorariosOmnibees() != null);
    }

    @IsTest
    public static void deveObterPropriedadesVaziaQuandoEstadoNaoForEncontrado () {
        Test.setMock(HttpCalloutMock.class, PesquisarHoteisCalloutOmnibeesFixtures.criarMockDeNaoEncontrado());

        PesquisarHoteisCalloutOmnibees callout = new PesquisarHoteisCalloutOmnibees();

        Test.startTest();

        PesquisarHoteisCalloutOmnibees.PesquisarHoteisRespostaOmnibees resposta = callout.pesquisarPorCodigoDoEstado(25);

        Test.stopTest();

        List<PesquisarHoteisCalloutOmnibees.Property> propriedades = resposta.obterPropriedades();

        System.assert(propriedades.isEmpty());
    }
}