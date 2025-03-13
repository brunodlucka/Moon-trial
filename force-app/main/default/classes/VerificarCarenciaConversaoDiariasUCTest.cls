@isTest
public with sharing class VerificarCarenciaConversaoDiariasUCTest {

    @TestSetup
    static void makeData() {

        TriggerFlow__c caseTrigger = new TriggerFlow__c();
        caseTrigger.Caso_Trigger__c = true;        
        insert caseTrigger;

        Account conta = TestUtils.criarConta(true);

        Contrato_Pai__c contratoPai = TestUtils.criarContratoPai(conta, false);
		contratoPai.Status__c = ContratoPaiPickListsValues.ATIVO;
        contratoPai.Em_Carencia_Contratual__c = true;
        contratoPai.Carencia__c = ContratoPaiPickListsValues.UMA_PARCELA;
        insert contratoPai; 

        Contact contato = TestUtils.criarContato(conta, true);

        Entitlement direito = TestUtils.criarDireito(true, conta);
        
        Administracao_de_Assuntos__c assuntoConversaoDeDiaria = TestUtils.criarAssunto(false, direito);
        assuntoConversaoDeDiaria.Id_externo__c = 'AS-0023';
        insert assuntoConversaoDeDiaria;

        Case casoAbertoDeConversao = TestUtils.criarCaso(false, conta, contato, assuntoConversaoDeDiaria);
        casoAbertoDeConversao.Status = CasePickListsValues.NOVO;
        casoAbertoDeConversao.RecordTypeId = CasoTipoDeRegistro.GERAL;
        insert casoAbertoDeConversao;
    }

    static void mockarVindi() {        

		Request_Parameters__c request = new Request_Parameters__c();
        request.Name = 'ConsultaFaturaVindi';
        request.Endpoint__c = '/bills';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'GET';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'Vindi';
        insert request;
        
        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('GetBillsResource');
        mock.setStatusCode(200);
        Test.setMock(HttpCalloutMock.class, mock);        
    }
    
    @isTest
    public static void verificarCarenciaContratualCarenciaCumpridaTest() {

        List<Case> casoAbertoDeConversao = [SELECT Id, AccountId FROM Case LIMIT 1];

        List<VerificarCarenciaConversaoDiariasUseCase.FlowOutput> flowOutputs = new List<VerificarCarenciaConversaoDiariasUseCase.FlowOutput>();

        mockarVindi();

        test.startTest();
        flowOutputs = VerificarCarenciaConversaoDiariasUseCase.verificarCarenciaContratual(casoAbertoDeConversao);
        test.stopTest();
        
        Assert.areEqual(true, flowOutputs[0].cumpriuCarenciaContratual, 'Carência deveria estar marcando como cumprida');
    }

    @isTest
    public static void verificarCarenciaContratualEmCarenciaTest() {

        Contrato_Pai__c contratoPai = [SELECT Id FROM Contrato_Pai__c LIMIT 1];
        contratoPai.Carencia__c = ContratoPaiPickListsValues.TRES_PARCELA;
        update contratoPai;

        List<Case> casoAbertoDeConversao = [SELECT Id, AccountId FROM Case LIMIT 1];

        List<VerificarCarenciaConversaoDiariasUseCase.FlowOutput> flowOutputs = new List<VerificarCarenciaConversaoDiariasUseCase.FlowOutput>();

        mockarVindi();

        test.startTest();
        flowOutputs = VerificarCarenciaConversaoDiariasUseCase.verificarCarenciaContratual(casoAbertoDeConversao);
        test.stopTest();
        
        Assert.areEqual(false, flowOutputs[0].cumpriuCarenciaContratual, 'Contrato Pai deveria ainda estar em carência');
    }
}