@isTest
public without sharing class Balde9339Teste {

    @TestSetup
    static void makeData() {

        Account conta = TestUtils.criarConta(false);
        conta.DevePassarPorBalde__c = true;
        conta.JaPassouPorBalde__c = false;
        insert conta;

        Contact contato = TestUtils.criarContato(conta, true);

        Entitlement direito = TestUtils.criarDireito(true, conta);
        Administracao_de_Assuntos__c assunto = TestUtils.criarAssunto(false, direito);
        assunto.Id_externo__c = 'AS-0083';
        insert assunto;
        
        Case casoAbertoDeCobranca = TestUtils.criarCaso(false, conta, contato, assunto);
        casoAbertoDeCobranca.Status = CasePickListsValues.NOVO;
        casoAbertoDeCobranca.RecordTypeId = CasoTipoDeRegistro.COBRANCA;
        casoAbertoDeCobranca.QuantidadeDeFaturas__c = 1;
        casoAbertoDeCobranca.ValorTotalEmAtraso__c = 100;
        casoAbertoDeCobranca.VencimentoDaFaturaMaisAntiga__c = System.today().addDays(-10);
        casoAbertoDeCobranca.Ids_Faturas_Inadimplentes_Vindi__c = '12345678#2025-02-17,';
        insert casoAbertoDeCobranca;

        Request_Parameters__c request = new Request_Parameters__c();
        request = new Request_Parameters__c();
        request.Name = 'ConsultaFaturaVindi';
        request.Endpoint__c = '/bills';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'GET';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'Vindi';
        insert request;
    }

    @isTest
    public static void scriptTest() {
        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('GetBillsResource');
        mock.setStatusCode(200);
        Test.setMock(HttpCalloutMock.class, mock);

        Test.startTest();
        System.enqueueJob(new Balde9339());
        Test.stopTest();
    }
}