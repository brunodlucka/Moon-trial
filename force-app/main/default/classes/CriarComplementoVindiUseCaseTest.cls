@isTest
public class CriarComplementoVindiUseCaseTest {
    
    @TestSetup
    static void makeData() {
        Account conta = TestUtils.criarConta(true);
        
        Resgate__c reserva = new Resgate__c();
        reserva.Conta__c = conta.Id;
        reserva.ValorComplemento__c = 100;
        reserva.QuantidadeParcelasComplemento__c = 2;
        reserva.RecordTypeId = ResgateTipoDeRegistro.RESERVA;
        insert reserva;

        Product2 produtoComplemento = TestUtils.criarProdutoComplemento();
        insert produtoComplemento;

        Request_Parameters__c request = new Request_Parameters__c();
        request.name = 'AdicionarProdutoNaAssinaturaVindi';
        request.Endpoint__c = '/product_items';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'POST';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'Vindi';
        insert request;
    }

    @isTest
    public static void deveCriarProdutoDeComplementoDeReservaNaVindiComSucessoTest() {
        Resgate__c reserva = TestUtils.obterPrimeiraReservaEncontrada();

        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();

        StaticResourceCalloutMock mockPostProductVindi = new StaticResourceCalloutMock();
        mockPostProductVindi.setStaticResource('PostProductItemsResource');
        multiStaticMock.addRequestMock('callout:Vindi/product_items', mockPostProductVindi);

        Test.setMock(HttpCalloutMock.class, multiStaticMock);

        Test.startTest();
        new CriarComplementoVindiUseCase.CriarComplementoVindi(reserva.Id).executar();
        Test.stopTest();

        Resgate__c reservaPosUpdate = [SELECT Id, IdVindiComplemento__c FROM Resgate__c LIMIT 1];

        System.assert(String.isNotEmpty(reservaPosUpdate.IdVindiComplemento__c));
    }
}