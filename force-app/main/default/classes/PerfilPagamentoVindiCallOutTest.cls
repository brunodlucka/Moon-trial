@isTest
public class PerfilPagamentoVindiCallOutTest {

    @isTest
    public static void tokenizarTeste() {

        Boolean isSandbox = [SELECT IsSandbox FROM Organization LIMIT 1].IsSandbox;

        String endpointSandbox = 'https://sandbox-app.vindi.com.br/api/v1/public/payment_profiles';
        String endpointPrd = 'https://app.vindi.com.br/api/v1/public/payment_profiles';


        Empresa__c configuracaoDaEmpresa = new Empresa__c();
        configuracaoDaEmpresa.Name = 'EnpointTokenizacaoVindi';
        configuracaoDaEmpresa.Valor__c = isSandbox ? endpointSandbox : endpointPrd;
        insert configuracaoDaEmpresa;

        String AUTHORIZATION = 'Authorization';
        String APPLICATION_JSON = 'application/json';
        String CONTENT_TYPE = 'Content-Type';

        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('TokenizacaoResponse');
        mock.setStatusCode(200);
        mock.setHeader(CONTENT_TYPE, APPLICATION_JSON);
        mock.setHeader(AUTHORIZATION, '1');
        Test.setMock(HttpCalloutMock.class, mock);

        StaticResource sr = [
            SELECT Body
            FROM StaticResource
            WHERE Name = 'TokenizacaoResource'
            LIMIT 1
        ];

        String jsonBody = sr.Body.toString();

        Test.startTest();
            PerfilPagamentoVindiCallOut.ResultadoTokenizacao resultado = new PerfilPagamentoVindiCallOut().tokenizar(jsonBody);
        Test.stopTest();

    }
}