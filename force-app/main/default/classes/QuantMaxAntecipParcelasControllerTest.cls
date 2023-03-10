@IsTest
public class QuantMaxAntecipParcelasControllerTest {
    public static Account criarConta () {
        Account conta = TestUtils.criarConta(false);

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

    @IsTest
    public static void deveObterSucesso () {
        insert criarParametroConsultaItensAssinaturaVindi();

        HttpCalloutMock mock = criarMockItensDeProduto();

        Test.setMock(HttpCalloutMock.class, mock);

        Account conta = criarConta();

        insert conta;

        List<Id> idsDeConta = new List<Id> {
            conta.id
        };

        Test.startTest();

        List<Integer> quantidadesMaximas = QuantMaxAntecipacaoParcelasController.executar(idsDeConta);

        Test.stopTest();

        System.assertEquals(1, quantidadesMaximas.size());

        for (Integer quantidadeMaxima : quantidadesMaximas) {
            System.assertEquals(10, quantidadeMaxima);
        }
    }
}