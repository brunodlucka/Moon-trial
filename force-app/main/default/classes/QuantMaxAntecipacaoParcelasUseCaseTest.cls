@IsTest
public class QuantMaxAntecipacaoParcelasUseCaseTest {
    @IsTest
    public static void deveObterQuantidadeMaximaQuandoHouverItensDeProduto() {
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

        Account conta = QuantMaxAntecipParcelasUseCaseFixtures.criarConta();
        insert conta;

        Test.startTest();
        QuantMaxAntecipacaoParcelasUseCase useCase = new QuantMaxAntecipacaoParcelasUseCase(conta.Id);
        Integer quantidadeMaxima = useCase.executar();
        Test.stopTest();

        Assert.isTrue(quantidadeMaxima > 0);
    }

    @IsTest
    public static void deveObterQuantidadeMaximaComoZeroQuandoNaoHouverItemDeProduto () {
        Account conta = QuantMaxAntecipParcelasUseCaseFixtures.criarConta();
        insert conta;

        Test.startTest();
        QuantMaxAntecipacaoParcelasUseCase useCase = new QuantMaxAntecipacaoParcelasUseCase(conta.Id);
        Integer quantidadeMaxima = useCase.executar();
        Test.stopTest();

        System.assertEquals(0, quantidadeMaxima);
    }
}