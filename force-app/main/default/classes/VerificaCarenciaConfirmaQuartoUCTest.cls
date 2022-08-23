@isTest
public  class VerificaCarenciaConfirmaQuartoUCTest {
    
    @isTest
    static void consultarCarenciaDeContratoInativoDeveRetornarEmCarenciaTest() {
		Account conta = TestUtils.criarConta(true);
        Contrato_Pai__c contratoPai = TestUtils.criarContratoPai(conta, false);
		contratoPai.Status__c = ContratoPaiPickListsValues.INATIVO;
        insert contratoPai;
        
        String dataCheckin = '2022-08-16';
        Boolean emCarencia = new VerificaCarenciaConfirmaQuartoUseCase().estaEmCarencia(conta.Id, dataCheckin);
        
        System.assert(emCarencia, 'Deveria retornar True(Está em carência)');
           
    }
    
     @isTest
    static void contratoAtivoQueJaCumpriuCarenciaNaoDeveRetornarEmCarenciaTest() {
		Account conta = TestUtils.criarConta(true);
        Contrato_Pai__c contratoPai = TestUtils.criarContratoPai(conta, false);
		contratoPai.Status__c = ContratoPaiPickListsValues.ATIVO;
        contratoPai.Em_Carencia_Contratual__c = false;
        insert contratoPai;
        
        String dataCheckin = '2022-08-16';
        Boolean emCarencia = new VerificaCarenciaConfirmaQuartoUseCase().estaEmCarencia(conta.Id, dataCheckin);
        
        System.assert(!emCarencia, 'Deveria retornar False(Não está em carência)');
           
    }
    
    @isTest
    static void contratoAtivoComCarenciaCumpridaNaVindiNaoDeveRetornarEmCarenciaTest() {
		Account conta = TestUtils.criarConta(false);
        conta.Id_Assinatura_Vindi__c = '566857';
        insert conta;
        
        Contrato_Pai__c contratoPai = TestUtils.criarContratoPai(conta, false);
		contratoPai.Status__c = ContratoPaiPickListsValues.ATIVO;
        contratoPai.Em_Carencia_Contratual__c = true;
        contratoPai.Carencia__c = ContratoPaiPickListsValues.UMA_PARCELA;
        insert contratoPai;
        
        mockarVindi();
        Test.startTest();
        String dataCheckin = '2022-08-16';
        Boolean emCarencia = new VerificaCarenciaConfirmaQuartoUseCase().estaEmCarencia(conta.Id, dataCheckin);
        Test.stopTest();
        System.assert(!emCarencia, 'Deveria retornar False(Não está em carência)');
           
    }
    
     @isTest
    static void contratoAtivoComCarenciaNaoCumpridaNaVindiECheckinMenorQueLiberacaoPrevisaoCarenciaDeveRetornarEmCarenciaTest() {
		Account conta = TestUtils.criarConta(false);
        conta.Id_Assinatura_Vindi__c = '566857';
        insert conta;
        
        Contrato_Pai__c contratoPai = TestUtils.criarContratoPai(conta, false);
		contratoPai.Status__c = ContratoPaiPickListsValues.ATIVO;
        contratoPai.Em_Carencia_Contratual__c = true;
        contratoPai.Carencia__c = ContratoPaiPickListsValues.TRES_PARCELA;
        insert contratoPai;
        
        mockarVindi();
        Test.startTest();
        String dataCheckin = '2022-08-16';
        Boolean emCarencia = new VerificaCarenciaConfirmaQuartoUseCase().estaEmCarencia(conta.Id, dataCheckin);
        Test.stopTest();
        System.assert(emCarencia, 'Deveria retornar TRUE(Está em carência)');
           
    }
    
    private static void mockarVindi() {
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
}