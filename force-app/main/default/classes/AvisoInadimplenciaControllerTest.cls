@isTest
public class AvisoInadimplenciaControllerTest {
    @TestSetup
    public static void criarDadosTest() {
        Account conta = TestUtils.criarConta(true);
        Contact contato = TestUtils.criarContato(conta, true);
        Contrato_Pai__c contratoPai = TestUtils.criarContratoPai(conta, true);
        Entitlement direito = TestUtils.criarDireito(true, conta);
        Administracao_de_Assuntos__c assunto = TestUtils.criarAssunto(true, direito);
        Case caso = TestUtils.criarCaso(true, conta, contato, assunto);

        Request_Parameters__c request = new Request_Parameters__c();
        request.Name = 'ConsultaFaturaVindi';
        request.Endpoint__c = '/bills';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'GET';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'Vindi';

        insert request;
    }

    @isTest
    public static void isCommunityTest(){
        Boolean isCommunity = AvisoInadimplenciaController.isCommunity();
        System.assert(!isCommunity);
    }

    @isTest
    public static void obterIdContratoPaiTest(){
        Case caso = [SELECT Id FROM Case];
        Contrato_Pai__c contrato = [SELECT Id FROM Contrato_Pai__c];

        String idContrato = AvisoInadimplenciaController.obterIdContratoPai(caso.Id);

        System.assertEquals(contrato.Id, idContrato);
    }

    @isTest
    public static void consultarInadimplenciaUsuarioTest(){
        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('GetBillsResource');
        mock.setStatusCode(200);
        Test.setMock(HttpCalloutMock.class, mock);

        Test.startTest();
        Boolean inadimplencia = AvisoInadimplenciaController.consultarInadimplencia(null);
        Test.stopTest();

        System.assert(!inadimplencia);
    }

    @isTest
    public static void consultarInadimplenciaCasoTest(){
        Case caso = [SELECT Id FROM Case];

        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('GetBillsResource');
        mock.setStatusCode(200);
        Test.setMock(HttpCalloutMock.class, mock);

        Test.startTest();
        Boolean inadimplencia = AvisoInadimplenciaController.consultarInadimplencia(caso.Id);
        Test.stopTest();

        System.assert(!inadimplencia);
    }
}