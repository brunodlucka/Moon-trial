@IsTest
public class CalcAntecipacaoParcelasControllerTest {
    public static Account criarConta () {
        Account conta = new Account();

        conta.Name = 'João da Silva';
        conta.Celular__c = '11999887766';
        conta.Id_Assinatura_Vindi__c = '123456';

        return conta;
    }

    public static Request_Parameters__c criarParametroConsultaItensAssinaturaVindi () {        
        Request_Parameters__c request = new Request_Parameters__c();

        request.name = 'ConsultaItensAssinaturaVindi';
        request.Endpoint__c = '/subscriptions';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'GET';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'Vindi';

        return request;
    }

    public static HttpCalloutMock criarMockItensDeProduto () {
        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();

        mock.setStatusCode(200);
        mock.setStaticResource('GetProductItemsResource');

        return mock;
    }

    private static CalculadoraAntecipacaoParcelasController.CalculadoraAntecipacaoDeParcelasInput criarEntrada (Id idDaConta) {
        CalculadoraAntecipacaoParcelasController.CalculadoraAntecipacaoDeParcelasInput entrada = new CalculadoraAntecipacaoParcelasController.CalculadoraAntecipacaoDeParcelasInput();

        entrada.definirIdDaConta(idDaConta);
        entrada.definirQuantidadeDeParcelas(2);

        return entrada;
    }

    @IsTest
    public static void deveObterSucesso () {
        insert criarParametroConsultaItensAssinaturaVindi();

        HttpCalloutMock mock = criarMockItensDeProduto();

        Test.setMock(HttpCalloutMock.class, mock);

        Account conta = criarConta();

        insert conta;

        List<CalculadoraAntecipacaoParcelasController.CalculadoraAntecipacaoDeParcelasInput> entradas = new List<CalculadoraAntecipacaoParcelasController.CalculadoraAntecipacaoDeParcelasInput> {
            criarEntrada(conta.Id)
        };

        Test.startTest();

        List<CalculadoraAntecipacaoParcelasController.CalculadoraAntecipacaoDeParcelasOutput> saidas = CalculadoraAntecipacaoParcelasController.executar(entradas);

        Test.stopTest();

        System.assertEquals(1, saidas.size());

        for (CalculadoraAntecipacaoParcelasController.CalculadoraAntecipacaoDeParcelasOutput saida : saidas) {
            System.assertEquals(null, saida.obterMensagemDeErro());
            System.assertEquals(664.20, saida.obterValorTotalDaProximaParcela());
            System.assertEquals(1328.40, saida.obterValorTotalDaAntecipacao());
        }
    }
}