@IsTest
public class CalcAntecipacaoParcelasControllerTest {
    @TestSetup
    static void makeData() {
        TestUtils.criarConta(true);

        Request_Parameters__c request = new Request_Parameters__c();
        request.name = 'ConsultaItensAssinaturaVindi';
        request.Endpoint__c = '/subscriptions';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'GET';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'Vindi';
        insert request;
    }

    @IsTest
    public static void deveObterSucessoNoCalculoDeAntecipacaoDeParcelasTest() {
        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStatusCode(200);
        mock.setStaticResource('GetProductItemsResource');
        Test.setMock(HttpCalloutMock.class, mock);

        Account conta = TestUtils.obterPrimeiraContaEncontrada();

        CalculadoraAntecipacaoParcelasController.CalculadoraAntecipacaoDeParcelasInput input = new CalculadoraAntecipacaoParcelasController.CalculadoraAntecipacaoDeParcelasInput();
        input.idDaConta = conta.Id;

        Test.startTest();
        CalculadoraAntecipacaoParcelasController.CalculadoraAntecipacaoDeParcelasOutput saida = 
            CalculadoraAntecipacaoParcelasController.executar(new List<CalculadoraAntecipacaoParcelasController.CalculadoraAntecipacaoDeParcelasInput> { input })[0];
        Test.stopTest();

        Assert.isNotNull(saida);
        Assert.isNull(saida.mensagemDeErro);
        Assert.isTrue(saida.valorTotalDaProximaParcela > 0);
    }

    @isTest
    public static void deveFalharOCalculoDeAntecipacaoDeParcelasTest() {
        Account conta = TestUtils.obterPrimeiraContaEncontrada();

        CalculadoraAntecipacaoParcelasController.CalculadoraAntecipacaoDeParcelasInput input = new CalculadoraAntecipacaoParcelasController.CalculadoraAntecipacaoDeParcelasInput();
        input.idDaConta = conta.Id;

        Test.startTest();
        CalculadoraAntecipacaoParcelasController.CalculadoraAntecipacaoDeParcelasOutput saida = 
            CalculadoraAntecipacaoParcelasController.executar(new List<CalculadoraAntecipacaoParcelasController.CalculadoraAntecipacaoDeParcelasInput> { input })[0];
        Test.stopTest();

        Assert.isNotNull(saida);
        Assert.isNotNull(saida.mensagemDeErro);
    }
}