@IsTest
public class AnteciparParcelasUseCaseTest {
    @TestSetup
    static void makeData() {
        Account conta = TestUtils.criarConta(true);

        List<Request_Parameters__c> requests = new List<Request_Parameters__c>();

        Request_Parameters__c request = new Request_Parameters__c();
        request.name = 'GerarPeriodoNaAssinaturaVindi';
        request.Endpoint__c = '/subscriptions/{id}/renew';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'POST';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'Vindi';
        requests.add(request);

        request = new Request_Parameters__c();
        request.Name = 'CriarFaturaNoPeriodoVindi';
        request.Endpoint__c = '/periods/{id}/bills';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'POST';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'Vindi';
        requests.add(request);

        insert requests;
    }

    @IsTest
    public static void deveAnteciparParcelas() {
        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();

        StaticResourceCalloutMock mockGerarPeriodo = new StaticResourceCalloutMock();
        mockGerarPeriodo.setStaticResource('CriarPeriodoNaAssinaturaVindiResource');
        mockGerarPeriodo.setStatusCode(201);
        multiStaticMock.addRequestMock('callout:Vindi/subscriptions/566857/renew', mockGerarPeriodo);

        StaticResourceCalloutMock mockEmitirFatura = new StaticResourceCalloutMock();
        mockEmitirFatura.setStaticResource('FaturaEmitidaNoPeriodoVindi');
        mockEmitirFatura.setStatusCode(201);
        multiStaticMock.addRequestMock('callout:Vindi/periods/7515203/bills', mockEmitirFatura);

        Test.setMock(HttpCalloutMock.class, multiStaticMock);

        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        Integer quantidadeDeParcelas = 3;

        Test.startTest();
        AnteciparParcelasUseCase useCase = new AnteciparParcelasUseCase(conta.Id, conta.Id_Assinatura_Vindi__c, quantidadeDeParcelas);
        Boolean retorno = useCase.executar();
        Test.stopTest();

        Assert.isTrue(retorno);
    }
}