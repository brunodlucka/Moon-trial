@IsTest
public class ReemissaoDeCobrancaAbertaVindiFacadeTest {
    public static void inserirParametrosDeConsultaDeCobranca () {
        Request_Parameters__c request = new Request_Parameters__c();

        request.Name = 'ConsultaCobrancaVindi';
        request.Endpoint__c = '/charges/';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'GET';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'Vindi';

        insert request;
    }

    public static void inserirParametrosDeReemissaoDeCobranca () {
        Request_Parameters__c request = new Request_Parameters__c();

        request.Name = 'ReemiteCobrancaVindi';
        request.Endpoint__c = '/charges/';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'POST';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'Vindi';

        insert request;
    }

    public static void inserirParametroConsultaAdimplenciaDias () {
        Empresa__c empresa = new Empresa__c();

        empresa.Name = 'ConsultaAdimplenciaDias';
        empresa.Valor__c = '3';

        insert empresa;
    }

    public static void falsificarRespostaDeCallouts (
        String idVindi, String idDeCobranca
    ) {
        MultiHttpCalloutMock mock = new MultiHttpCalloutMock();

        StaticResourceCalloutMock getChargesMock = new StaticResourceCalloutMock();
        StaticResourceCalloutMock chargeReissueMock = new StaticResourceCalloutMock();

        getChargesMock.setStatusCode(200);
        getChargesMock.setStaticResource('GetConsultaInadimplenciaVindi');

        chargeReissueMock.setStatusCode(200);
        chargeReissueMock.setStaticResource('PostReissueResource');

        mock.addRequestMock('callout:Vindi/charges/?query=' + CobrancaVindiCallout.montarQueryDeCobrancasAbertas(idVindi), getChargesMock);

        mock.addRequestMock('callout:Vindi/charges/' + idDeCobranca + '/reissue', chargeReissueMock);

        Test.setMock(HttpCalloutMock.class, mock);
    }

    public static void falsificarRespostaDeCobrancasComoErro () {
        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();

        mock.setStaticResource('GetChargesInternalServerError');
        mock.setStatusCode(500);

        Test.setMock(HttpCalloutMock.class, mock);
    }

    private static Account criarConta (String idVindi) {
        Account conta = TestUtils.criarConta(false);
        
        conta.Name = 'João da Silva';
        conta.Celular__c = '11988776655';

        conta.Id_Vindi__c = idVindi;
        
        return conta;
    }

    @TestSetup
    public static void setUp () {
        inserirParametrosDeConsultaDeCobranca();
        inserirParametrosDeReemissaoDeCobranca();
        inserirParametroConsultaAdimplenciaDias();
    }

    @IsTest
    public static void deveReemitirCobrancaAberta () {
        String idVindi = '1145125';
        String idDeCobranca = '5849059';

        Account conta = criarConta(idVindi);

        insert conta;

        falsificarRespostaDeCallouts(idVindi, idDeCobranca);

        ReemissaoDeCobrancaAbertaVindiFacade facade = new ReemissaoDeCobrancaAbertaVindiFacade();

        Test.startTest();

        List<CobrancaVindiCallout.Charge> cobrancas = facade.reemitirPeloIdDoCliente(conta.Id_Vindi__c);

        Test.stopTest();

        System.assertEquals(1, cobrancas.size());

        for (CobrancaVindiCallout.Charge cobranca : cobrancas) {
            System.assert(cobranca.isBoleto());
        }
    }
}