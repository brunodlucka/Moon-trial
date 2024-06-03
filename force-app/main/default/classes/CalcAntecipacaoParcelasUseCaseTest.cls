@IsTest
public class CalcAntecipacaoParcelasUseCaseTest {
    @IsTest
    public static void deveAnteciparParcelas () {
        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('GetProductItemsResource'); 
        Test.setMock(HttpCalloutMock.class, mock);
        
        Request_Parameters__c request = new Request_Parameters__c();
        request.name = 'ConsultaItensAssinaturaVindi';
        request.Endpoint__c = '/subscriptions';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'GET';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'Vindi';
        insert request;

        Account conta = TestUtils.criarConta(true);
        Log log = new Log();

        Test.startTest();
        CalculadoraAntecipacaoDeParcelasUseCase useCase = new CalculadoraAntecipacaoDeParcelasUseCase(log, conta.Id);
        CalculadoraAntecipacaoDeParcelasUseCase.CalculadoraAntecipacaoDeParcelasOutput saida = useCase.executar();
        Test.stopTest();

        Assert.isNotNull(saida.obterValorTotalDaProximaParcela());
        Assert.isTrue(saida.obterValorTotalDaProximaParcela() > 0);
    }
}