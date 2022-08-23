@IsTest
public class ExecutarSincronizacaoHotelariaTest {
    @TestSetup
    private static void configurar () {       
        insert ObterEstadosCalloutOmnibeesFixtures.criarConfiguracaoObterEstadosOmnibees();
        insert PesquisarHoteisCalloutOmnibeesFixtures.criarConfiguracaoPesquisarHoteisOmnibees();
    }

    private static MultiHttpCalloutMock criarMocksDeSucesso () {
        MultiHttpCalloutMock mock = new MultiHttpCalloutMock();

        mock.addRequestMock('callout:Omnibees/api/Pull/GetStateList', ObterEstadosCalloutOmnibeesFixtures.criarMockDeSucesso());
        mock.addRequestMock('callout:Omnibees/api/Pull/HotelSearch', PesquisarHoteisCalloutOmnibeesFixtures.criarMockDeSucesso());

        return mock;
    }

    @IsTest
    public static void deveObterUmaRespostaDeSucesso () {
        Test.setMock(HttpCalloutMock.class, criarMocksDeSucesso());

        Test.startTest();

        List<ExecutarSincronizacaoHotelaria.Resposta> respostas = ExecutarSincronizacaoHotelaria.executar();

        Test.stopTest();

        System.assertEquals(1, respostas.size());

        for (ExecutarSincronizacaoHotelaria.Resposta resposta : respostas) {
            System.assertEquals('Os hotéis e cidades foram sincronizados sucesso.', resposta.mensagem);
        }
    }
}