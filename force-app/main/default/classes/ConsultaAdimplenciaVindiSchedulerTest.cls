@isTest
public class ConsultaAdimplenciaVindiSchedulerTest {
    
    @testSetup
    public static void consultarAdimplenciaVindi() {
        Account conta = TestUtils.criarConta(false);
        conta.Id_Vindi__c = '1270757';
        insert conta;
        Contact contato = TestUtils.criarContato(conta, true);

        Request_Parameters__c request = new Request_Parameters__c();
        request.Name = 'ConsultaFaturaVindi';
        request.Named_Credential__c = 'Vindi';
        request.Endpoint__c = '/bills';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'GET';
        request.TimeOut__c = 20000;
        insert request;
        
        Empresa__c valorParametrizado = new Empresa__c();
        valorParametrizado.Name = 'DiasParaCompensacaoBoleto';
        valorParametrizado.Valor__c = '5';
        insert valorParametrizado;
        
        Empresa__c valorIdMetodoPagamento = new Empresa__c();
        valorIdMetodoPagamento.Name = 'IdMetodoPagamento';
        valorIdMetodoPagamento.Valor__c = '6236';
        insert valorIdMetodoPagamento;
    }
    
	@isTest 
    static void trabalhoAgendadoSucessoCriaCasoTest() {
        
		Account acc = TestUtils.obterPrimeiraContaEncontrada();
        
        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('GetBillsResource');
        mock.setStatusCode(200);
        Test.setMock(HttpCalloutMock.class, mock);
		
		Test.startTest();        
		ConsultaAdimplenciaBoletoVindiScheduler.executeAsync();
		Test.stopTest();
        
        List<Case> casosCriados = [SELECT Id FROM Case];
        /*O Mock possui somente uma fatura que contém cobrança do tipo bank_slip(charges.payment_method.code)*/
        System.assertEquals(1, casosCriados.size(), 'Deveria ter criado 6 casos');        
	}
    
    @isTest 
    static void trabalhoAgendadoSucessoNaoCriaCasoTest() {
        
		Account acc = TestUtils.obterPrimeiraContaEncontrada();
        
        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('GetBillsEmpty');
        mock.setStatusCode(200);
        Test.setMock(HttpCalloutMock.class, mock);

		Test.startTest();
        ConsultaAdimplenciaBoletoVindiScheduler.executeAsync();		
		Test.stopTest();
        
        List<Case> casosCriados = [SELECT Id FROM Case];
        System.assertEquals(0, casosCriados.size(), 'Não deveria ter criado casos');        
	}   
}