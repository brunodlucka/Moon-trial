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
        
        Empresa__c diasParaCompensacaoBoleto = new Empresa__c();
        diasParaCompensacaoBoleto.Name = 'DiasParaCompensacaoBoleto';
        diasParaCompensacaoBoleto.Valor__c = '5';
        insert diasParaCompensacaoBoleto;

        Empresa__c diasParaConsultaBoleto = new Empresa__c();
        diasParaConsultaBoleto.Name = 'DiasParaConsultaBoleto';
        diasParaConsultaBoleto.Valor__c = '30';
        insert diasParaConsultaBoleto;
        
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
		ConsultaAdimplenciaVindiScheduler.executeAsync();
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
        ConsultaAdimplenciaVindiScheduler.executeAsync();		
		Test.stopTest();
        
        List<Case> casosCriados = [SELECT Id FROM Case];
        System.assertEquals(0, casosCriados.size(), 'Não deveria ter criado casos');        
	}   

    @isTest
    static void deveVincularOMesmoProtocoloDoCasoDeCobrancaManualAberto() {
        Account acc = TestUtils.obterPrimeiraContaEncontrada();
        Contact contato = TestUtils.obterPrimeiroContatoEncontrado();
        Entitlement direito = TestUtils.criarDireito(true, acc);
        
        Administracao_de_Assuntos__c assunto = TestUtils.criarAssunto(true, direito);
        assunto.Id_externo__c = 'AS-0083';
        update assunto;

        Case caso = TestUtils.criarCaso(true, acc, contato, assunto);

        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('GetBillsResource');
        mock.setStatusCode(200);
        Test.setMock(HttpCalloutMock.class, mock);
		
		Test.startTest();        
		ConsultaAdimplenciaVindiScheduler.executeAsync();
		Test.stopTest();
        
        List<Case> casosCriados = [SELECT Id, Protocolo__c FROM Case];
        System.assertEquals(2, casosCriados.size());
        System.assertEquals(casosCriados[0].Protocolo__c, casosCriados[1].Protocolo__c);         
    }
}