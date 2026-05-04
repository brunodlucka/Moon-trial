/**
 * Classe de teste única para cobrir o processo completo de cancelamento involuntário (batch e useCase).
 * Essa classe deve ser executada para cobertura das classes: 
 * CancelamentoInvoluntarioScheduler 
 * CancelamentoInvoluntarioUseCase -> CancelamentoAssinaturasAbstract
 * Autor: Leonardo Barão
 * Data: 19/06/2023
 */

@isTest
public class CancelamentoInvoluntarioTest {

    @TestSetup
    static void makeData() {
        Account conta = TestUtils.criarConta(false);
        conta.Id_Vindi__c = '1406511';
        insert conta;

        Opportunity opp = TestUtils.criarOportunidade(conta, OpportunityPickListsValues.CARTAO_CREDITO, true);
        SBQQ__Quote__c quote = TestUtils.criarCotacao(opp, OpportunityPickListsValues.CARTAO_CREDITO, true);

        Contact contato = TestUtils.criarContato(conta, true);
        Contrato_Pai__c contratoPai = TestUtils.criarContratoPai(conta, false);
        contratoPai.Contador_de_casos_de_inadimplencia__c = 4;
        contratoPai.Conta__c = conta.Id;
        insert contratoPai;

        Contract filho = TestUtils.criarContratoFilho(false, conta, contratoPai, Test.getStandardPricebookId());
        filho.ID_Assinatura_SAP__c = '999999';
        filho.SBQQ__Quote__c = quote.id;
        insert filho;

        Entitlement direito = TestUtils.criarDireito(true, conta);

        Administracao_de_Assuntos__c assunto = TestUtils.criarAssunto(false, direito);
        assunto.Id_externo__c = 'AS-0083';
        insert assunto;
 
        List<Case> casosInadimplentes = new List<Case>();

        Case caso1 = TestUtils.criarCaso(false, conta, contato, assunto);
        caso1.Vencimento_da_fatura__c = Date.newInstance(2022, 5, 10);
        caso1.Status = 'Novo';
        caso1.Assunto__c = assunto.Id;
        casosInadimplentes.add(caso1);

        Case caso2 = TestUtils.criarCaso(false, conta, contato, assunto);
        caso2.AccountId = contratoPai.Conta__c;
        caso2.Vencimento_da_fatura__c = Date.newInstance(2022, 8, 10);
        caso2.Status = 'Novo';
        caso2.Assunto__c = assunto.Id;
        casosInadimplentes.add(caso2);

        Case caso3 = TestUtils.criarCaso(false, conta, contato, assunto);
        caso3.AccountId = contratoPai.Conta__c;
        caso3.Vencimento_da_fatura__c = Date.newInstance(2021, 5, 10);
        caso3.Status = 'Novo';
        caso3.Assunto__c = assunto.Id;
        casosInadimplentes.add(caso3);

        Case caso4 = TestUtils.criarCaso(false, conta, contato, assunto);
        caso4.AccountId = contratoPai.Conta__c;
        caso4.Vencimento_da_fatura__c = Date.newInstance(2021, 1, 1);
        caso4.Status = 'Novo';
        caso4.Assunto__c = assunto.Id;
        casosInadimplentes.add(caso4);

        insert casosInadimplentes;

        Product2 prod = TestUtils.criarProdutoBasicoDuplo();
        insert prod;

        PricebookEntry pbe = TestUtils.criarPricebookEntry(Test.getStandardPricebookId(), prod, 200);
        insert pbe;

        SBQQ__QuoteLine__c quoteLine = TestUtils.criarLinhaDeCotacao(quote, prod, pbe, 4);
		quoteLine.IdVindiItemAssinatura__c = '813384';
        insert quoteLine;

        Product2 produto = TestUtils.criarProdutoCompletoDuplo();
        insert produto;

        produto = TestUtils.criarProdutoMulta();
        insert produto;

        SBQQ__Subscription__c assinatura = new SBQQ__Subscription__c();
        assinatura.SBQQ__Account__c = conta.Id;
        assinatura.SBQQ__Contract__c = filho.Id;
        assinatura.DiariasNaoUtilizadas__c = 5;
        assinatura.DiariasUtilizadas__c = 1;
        assinatura.SBQQ__Quantity__c = 7;
        assinatura.SBQQ__Product__c = produto.Id;
        assinatura.Status__c = 'Ativo';
        assinatura.SBQQ__ListPrice__c = 200;
        assinatura.SBQQ__NetPrice__c = 200;
        assinatura.SBQQ__OriginalQuoteLine__c = quoteLine.Id;
        assinatura.SBQQ__QuoteLine__c = quoteLine.Id;
        insert assinatura;

		List<Request_Parameters__c> requests = new List<Request_Parameters__c>();
        Request_Parameters__c request = new Request_Parameters__c();
        request.Name = 'VerificarAdimplenciaVindi';
        request.Named_Credential__c = 'Vindi';
        request.Endpoint__c = '/charges';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'GET';
        request.TimeOut__c = 20000;
        requests.add(request);
               
        request = new Request_Parameters__c();
        request.name = 'ConsultaProductItemAssinaturaVindi';
        request.Endpoint__c = '/subscriptions/{id}/product_items';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'GET';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'Vindi';
        requests.add(request);
        
        request = new Request_Parameters__c();
        request.Name = 'ConsultaFaturaVindi';
        request.Endpoint__c = '/bills';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'GET';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'Vindi';
        requests.add(request);
        
        request = new Request_Parameters__c();
        request.Name = 'CriaFaturaVindi';
        request.Endpoint__c = '/bills';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'POST';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'Vindi';
        requests.add(request);
        
        request = new Request_Parameters__c();
        request.Name = 'DeletarProdutosNaAssinaturaVindi';
        request.Endpoint__c = '/product_items';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'DELETE';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'Vindi';
        requests.add(request);
        
        request = new Request_Parameters__c();
        request.name = 'ConsultaPedidosVendaSap';
        request.Endpoint__c = '/Orders';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'GET';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'SAP';
        requests.add(request);

        request = new Request_Parameters__c();
        request.Name = 'LoginSAP';
        request.Endpoint__c = 'https://hana.clubemontreal.com.br:50000/b1s/v1/Login';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'POST';
        request.TimeOut__c = 20000;
        request.UserName_Login_SAP__c = 'SBOMONTREAL';
        request.Password_Login_SAP__c = 'Jarvis';
        request.Company_DB_Login_SAP__c = 'J@rv15@GM';
        requests.add(request);

        request = new Request_Parameters__c();
        request.name = 'AtualizarAssinaturaSap';
        request.Endpoint__c = '/BlanketAgreements';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'PATCH';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'SAP';
        requests.add(request);
        
        request = new Request_Parameters__c();
        request.name = 'ConsultaAssinaturaSap';
        request.Endpoint__c = '/BlanketAgreements';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'GET';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'SAP';
        requests.add(request);
        
        request = new Request_Parameters__c();
        request.Name = 'DeletaAssinaturaVindi';
        request.Endpoint__c = '/subscriptions/';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'DELETE';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'Vindi';
        requests.add(request);
        
        request = new Request_Parameters__c();
        request.Name = 'CriarParcelaSAP';
        request.Endpoint__c = '/Invoices';
        request.Method__c = 'POST';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'SAP';
        request.Content_Type__c = 'application/json';
        requests.add(request);

        insert requests;
        
        List<Empresa__c> configs = new List<Empresa__c>();
        Empresa__c config = new Empresa__c();
        config.Name = 'LimiteDeCasosDeCobrancaAberto';
        config.Valor__c = '4';
        configs.add(config);
        
        config = new Empresa__c();
        config.Name = 'LimiteDeVencimentoDaFaturaMaisAntiga';
        config.Valor__c = '105';
        configs.add(config);

        config = new Empresa__c();
        config.Name = 'PercentualMultaNaoCompensatoria';
        config.Valor__c = '0.3';
        configs.add(config);
<<<<<<<< HEAD:force-app/main/default/classes/CancelamentoInvoluntarioTest.cls
	
        insert configs;
    }

	@isTest 
    public static void chamarCancelamentoInvoluntarioUseCaseCenarioDebitoFaturaAvulsaVindiSucessoTest() {
		Account conta = TestUtils.obterPrimeiraContaEncontrada();
========
        insert configs;
    }

	@isTest 
    static void trabalhoAgendadoSucessoTest() {

		Account conta = TestUtils.obterPrimeiraContaEncontrada();

        Opportunity opp = TestUtils.criarOportunidade(conta, OpportunityPickListsValues.CARTAO_CREDITO, true);
        SBQQ__Quote__c quote = TestUtils.criarCotacao(opp, OpportunityPickListsValues.CARTAO_CREDITO, true);

        Contact contato = TestUtils.criarContato(conta, true);
        Contrato_Pai__c contratoPai = TestUtils.criarContratoPai(conta, false);
        contratoPai.Contador_de_casos_de_inadimplencia__c = 4;
        contratoPai.Conta__c = conta.Id;
        insert contratoPai;

        Contract filho = TestUtils.criarContratoFilho(false, conta, contratoPai, Test.getStandardPricebookId());
        filho.ID_Assinatura_SAP__c = '999999';
        filho.SBQQ__Quote__c = quote.id;
        insert filho;

        Entitlement direito = TestUtils.criarDireito(true, conta);

        Administracao_de_Assuntos__c assunto = TestUtils.criarAssunto(false, direito);
        assunto.Id_externo__c = 'AS-0083';
        insert assunto;
 
        List<Case> casosInadimplentes = new List<Case>();
        Case caso1 = TestUtils.criarCaso(false, conta, contato, assunto);
        caso1.Vencimento_da_fatura__c = Date.newInstance(2022, 5, 10);
        caso1.Status = 'Novo';
        caso1.Assunto__c = assunto.Id;
        insert caso1;
        casosInadimplentes.add(caso1);
        Case caso2 = TestUtils.criarCaso(false, conta, contato, assunto);
        caso2.AccountId = contratoPai.Conta__c;
        caso2.Vencimento_da_fatura__c = Date.newInstance(2022, 8, 10);
        caso2.Status = 'Novo';
        caso2.Assunto__c = assunto.Id;
        insert caso2;
        casosInadimplentes.add(caso2);
        Case caso3 = TestUtils.criarCaso(false, conta, contato, assunto);
        caso3.AccountId = contratoPai.Conta__c;
        caso3.Vencimento_da_fatura__c = Date.newInstance(2021, 5, 10);
        caso3.Status = 'Novo';
        caso3.Assunto__c = assunto.Id;
        insert caso3;
        casosInadimplentes.add(caso3);
        Case caso4 = TestUtils.criarCaso(false, conta, contato, assunto);
        caso4.AccountId = contratoPai.Conta__c;
        caso4.Vencimento_da_fatura__c = Date.newInstance(2021, 1, 1);
        caso4.Status = 'Novo';
        caso4.Assunto__c = assunto.Id;
        insert caso4;
        casosInadimplentes.add(caso4);
        Product2 prod = TestUtils.criarProdutoBasicoDuplo();
        insert prod;
        PricebookEntry pbe = TestUtils.criarPricebookEntry(Test.getStandardPricebookId(), prod, 200);
        insert pbe;

        SBQQ__QuoteLine__c quoteLine = TestUtils.criarLinhaDeCotacao(quote, prod, pbe, 4);
		quoteLine.IdVindiItemAssinatura__c = '844033';
        insert quoteLine;
>>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65:force-app/main/default/classes/CancelamentoInvoluntarioSchedulerTest.cls

        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();

        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('GetCobrancaInadimplentesResource');
        mock.setStatusCode(200);
<<<<<<<< HEAD:force-app/main/default/classes/CancelamentoInvoluntarioTest.cls
        multiStaticMock.addRequestMock('callout:Vindi/charges?query=customer_id='+ conta.Id_Vindi__c +'+AND+due_at%20%3E%3D%202021-01-01', mock);
========
        multiStaticMock.addRequestMock('callout:Vindi/charges?query=customer_id='+ conta.Id_Vindi__c +'+AND+status!=paid', mock);
>>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65:force-app/main/default/classes/CancelamentoInvoluntarioSchedulerTest.cls

        StaticResourceCalloutMock mock2 = new StaticResourceCalloutMock();
        mock2.setStaticResource('GetProductItemSubscriptionResource');
		mock2.setStatusCode(200); 
<<<<<<<< HEAD:force-app/main/default/classes/CancelamentoInvoluntarioTest.cls
        multiStaticMock.addRequestMock('callout:Vindi/subscriptions/566857/product_items?per_page=50', mock2);
========
        multiStaticMock.addRequestMock('callout:Vindi/subscriptions/566857', mock2);
>>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65:force-app/main/default/classes/CancelamentoInvoluntarioSchedulerTest.cls

        StaticResourceCalloutMock mock3 = new StaticResourceCalloutMock();
        mock3.setStaticResource('GetBillsResource');
		mock3.setStatusCode(200); 
<<<<<<<< HEAD:force-app/main/default/classes/CancelamentoInvoluntarioTest.cls
        multiStaticMock.addRequestMock('callout:Vindi/bills?sort_by=created_at&sort_order=desc&query=status=paid+AND+subscription_id=566857&per_page=50', mock3);
========
        multiStaticMock.addRequestMock('callout:Vindi/bills?query=status=paid+AND+created_at%3E='+Date.today().format()+'+AND+subscription_id=566857', mock3);
>>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65:force-app/main/default/classes/CancelamentoInvoluntarioSchedulerTest.cls

		StaticResourceCalloutMock mock4 = new StaticResourceCalloutMock();
        mock4.setStaticResource('PostBillsResource');
        multiStaticMock.addRequestMock('callout:Vindi/bills', mock4);

        StaticResourceCalloutMock mock5 = new StaticResourceCalloutMock();
        mock5.setStaticResource('DeleteAssinaturaVindiResource');
        multiStaticMock.addRequestMock('callout:Vindi/subscriptions/' + conta.Id_Assinatura_Vindi__c + '?cancel_bills=true', mock5);

        StaticResourceCalloutMock mockLoginSap = new StaticResourceCalloutMock();
        mockLoginSap.setStaticResource('LoginSapSucesso');
        multiStaticMock.addRequestMock('https://hana.clubemontreal.com.br:50000/b1s/v1/Login', mockLoginSap);

        StaticResourceCalloutMock mockConsultaPedidoSap = new StaticResourceCalloutMock();
        mockConsultaPedidoSap.setStaticResource('GetPedidosVendaSapVazioResource');
        multiStaticMock.addRequestMock('callout:SAP/Orders?$filter=DocumentStatus+ne+\'bost_Close\'+and+CardCode+eq+\''+conta.Id_SAP__c+'\'', mockConsultaPedidoSap);

        StaticResourceCalloutMock mockConsultaAssinaturaSap = new StaticResourceCalloutMock();
        mockConsultaAssinaturaSap.setStaticResource('GetAssinaturaSapResource');
        multiStaticMock.addRequestMock('callout:SAP/BlanketAgreements(999999)', mockConsultaAssinaturaSap);
        
        StaticResourceCalloutMock mockParcela = new StaticResourceCalloutMock();
        mockParcela.setStaticResource('PostParcelaSAPResource');
        multiStaticMock.addRequestMock('callout:SAP/Invoices', mockParcela);
        Test.setMock(HttpCalloutMock.class, multiStaticMock);
<<<<<<<< HEAD:force-app/main/default/classes/CancelamentoInvoluntarioTest.cls

========
                       
        Product2 produto = TestUtils.criarProdutoCompletoDuplo();
        insert produto;

        produto = TestUtils.criarProdutoMulta();
        insert produto;

        SBQQ__Subscription__c assinatura = new SBQQ__Subscription__c();
        assinatura.SBQQ__Account__c = conta.Id;
        assinatura.SBQQ__Contract__c = filho.Id;
        assinatura.DiariasNaoUtilizadas__c = 5;
        assinatura.DiariasUtilizadas__c = 1;
        assinatura.SBQQ__Quantity__c = 7;
        assinatura.SBQQ__Product__c = produto.Id;
        assinatura.Status__c = 'Ativo';
        assinatura.SBQQ__ListPrice__c = 200;
        assinatura.SBQQ__NetPrice__c = 200;
        assinatura.SBQQ__QuoteLine__c = quoteLine.Id;
        insert assinatura;

>>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65:force-app/main/default/classes/CancelamentoInvoluntarioSchedulerTest.cls
		Test.startTest();
		SchedulableContext sc = null;
		CancelamentoInvoluntarioScheduler cancelamentoVoluntario = new CancelamentoInvoluntarioScheduler();
		cancelamentoVoluntario.execute(sc);
		Test.stopTest();

        Account contaEncontrada = [SELECT Id, Type FROM Account];
        Contrato_Pai__c contratoEncontrado = [SELECT Id, Status__c, Contador_de_casos_de_inadimplencia__c FROM Contrato_Pai__c];
        SBQQ__Subscription__c assinaturaEncontrada = [SELECT Id, Status__c, SBQQ__Account__r.Id_Assinatura_Vindi__c, SBQQ__Product__r.IdVindi__c FROM SBQQ__Subscription__c];
        Case casoInvoluntario = obterCasoInvoluntario();
        
        System.assertEquals('Ex-Cliente', contaEncontrada.Type);
        System.assertEquals('Cancelado', contratoEncontrado.Status__c);
        System.assertEquals('Cancelamento involuntário débito', assinaturaEncontrada.Status__c);
<<<<<<<< HEAD:force-app/main/default/classes/CancelamentoInvoluntarioTest.cls
	}

    private static Case obterCasoInvoluntario() {
        return [SELECT Id, Id_Fatura_Vindi__c FROM Case WHERE RecordTypeId =: CasoTipoDeRegistro.CANCELAMENTO_ASSINATURA LIMIT 1];
    }
========

	}

    @isTest 
    static void deveFecharCasoDeCobrancaAbertoComFaturaPagaNaVindiTest() {

		Account conta = TestUtils.obterPrimeiraContaEncontrada();

        Contact contato = TestUtils.criarContato(conta, true);
        Contrato_Pai__c contratoPai = TestUtils.criarContratoPai(conta, false);
        contratoPai.Contador_de_casos_de_inadimplencia__c = 4;
        contratoPai.Conta__c = conta.Id;
        insert contratoPai;

        Contract filho = TestUtils.criarContratoFilho(false, conta, contratoPai, Test.getStandardPricebookId());
        filho.ID_Assinatura_SAP__c = '999999';
        insert filho;

        Entitlement direito = TestUtils.criarDireito(true, conta);

        Administracao_de_Assuntos__c assunto = TestUtils.criarAssunto(false, direito);
        assunto.Id_externo__c = 'AS-0083';
        insert assunto;
 
        List<Case> casosInadimplentes = new List<Case>();
        Case caso1 = TestUtils.criarCaso(false, conta, contato, assunto);
        caso1.Vencimento_da_fatura__c = Date.newInstance(2022, 5, 10);
        caso1.Status = 'Novo';
        caso1.Assunto__c = assunto.Id;
        insert caso1;
        casosInadimplentes.add(caso1);
        Case caso2 = TestUtils.criarCaso(false, conta, contato, assunto);
        caso2.AccountId = contratoPai.Conta__c;
        caso2.Vencimento_da_fatura__c = Date.newInstance(2022, 8, 10);
        caso2.Status = 'Novo';
        caso2.Assunto__c = assunto.Id;
        insert caso2;
        casosInadimplentes.add(caso2);
        Case caso3 = TestUtils.criarCaso(false, conta, contato, assunto);
        caso3.AccountId = contratoPai.Conta__c;
        caso3.Vencimento_da_fatura__c = Date.newInstance(2021, 5, 10);
        caso3.Status = 'Novo';
        caso3.Assunto__c = assunto.Id;
        insert caso3;
        casosInadimplentes.add(caso3);
        Case caso4 = TestUtils.criarCaso(false, conta, contato, assunto);
        caso4.AccountId = contratoPai.Conta__c;
        caso4.Vencimento_da_fatura__c = Date.newInstance(2021, 1, 1);
        caso4.Status = 'Novo';
        caso4.Assunto__c = assunto.Id;
        insert caso4;
        casosInadimplentes.add(caso4);

        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();

        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('GetCobrancaPagaResource');
        mock.setStatusCode(200);
        multiStaticMock.addRequestMock('callout:Vindi/charges?query=customer_id='+ conta.Id_Vindi__c +'+AND+status!=paid', mock);

        StaticResourceCalloutMock mock2 = new StaticResourceCalloutMock();
        mock2.setStaticResource('GetAssinaturaResource');
		mock2.setStatusCode(200); 
        multiStaticMock.addRequestMock('callout:Vindi/subscriptions/566857', mock2);

        StaticResourceCalloutMock mock3 = new StaticResourceCalloutMock();
        mock3.setStaticResource('GetBillsResource');
		mock3.setStatusCode(200); 
        multiStaticMock.addRequestMock('callout:Vindi/bills?query=status=paid+AND+created_at%3E='+Date.today().format()+'+AND+subscription_id=566857', mock3);


        Test.setMock(HttpCalloutMock.class, multiStaticMock);

        Product2 produto = TestUtils.criarProdutoCompletoDuplo();
        insert produto;

        produto = TestUtils.criarProdutoMulta();
        insert produto;

        SBQQ__Subscription__c assinatura = new SBQQ__Subscription__c();
        assinatura.SBQQ__Account__c = conta.Id;
        assinatura.SBQQ__Contract__c = filho.Id;
        assinatura.DiariasNaoUtilizadas__c = 5;
        assinatura.DiariasUtilizadas__c = 1;
        assinatura.SBQQ__Quantity__c = 7;
        assinatura.SBQQ__Product__c = produto.Id;
        assinatura.Status__c = 'Ativo';
        assinatura.SBQQ__ListPrice__c = 200;
        assinatura.SBQQ__NetPrice__c = 200;
        insert assinatura;

		Test.startTest();
		SchedulableContext sc = null;
		CancelamentoInvoluntarioScheduler cancelamentoVoluntario = new CancelamentoInvoluntarioScheduler();
		cancelamentoVoluntario.execute(sc);
		Test.stopTest();

        List<Case> casosEncontrado = [SELECT Id, Status FROM Case];

        System.assertEquals('Finalizado' , casosEncontrado[0].Status);
        System.assertEquals('Finalizado' , casosEncontrado[1].Status);
        System.assertEquals('Finalizado' , casosEncontrado[2].Status);

	}

   
    static void naoAtingiuLimiteDeCasosDeCobrancaEmAbertoTest() {

		Account conta = TestUtils.obterPrimeiraContaEncontrada();

        Contact contato = TestUtils.criarContato(conta, true);
        Contrato_Pai__c contratoPai = TestUtils.criarContratoPai(conta, false);
        contratoPai.Contador_de_casos_de_inadimplencia__c = 4;
        contratoPai.Conta__c = conta.Id;
        insert contratoPai;

        Contract filho = TestUtils.criarContratoFilho(false, conta, contratoPai, Test.getStandardPricebookId());
        filho.ID_Assinatura_SAP__c = '999999';
        insert filho;

        Entitlement direito = TestUtils.criarDireito(true, conta);

        Administracao_de_Assuntos__c assunto = TestUtils.criarAssunto(false, direito);
        assunto.Id_externo__c = 'AS-0083';
        insert assunto;


        List<Case> casosInadimplentes = new List<Case>();
        Case caso1 = TestUtils.criarCaso(false, conta, contato, assunto);
        caso1.Vencimento_da_fatura__c = Date.newInstance(2022, 5, 10);
        caso1.Status = 'Novo';
        caso1.Assunto__c = assunto.Id;
        insert caso1;
        casosInadimplentes.add(caso1);
        Case caso2 = TestUtils.criarCaso(false, conta, contato, assunto);
        caso2.AccountId = contratoPai.Conta__c;
        caso2.Vencimento_da_fatura__c = Date.newInstance(2022, 8, 10);
        caso2.Status = 'Novo';
        caso2.Assunto__c = assunto.Id;
        insert caso2;
        casosInadimplentes.add(caso2);
        Case caso3 = TestUtils.criarCaso(false, conta, contato, assunto);
        caso3.AccountId = contratoPai.Conta__c;
        caso3.Vencimento_da_fatura__c = Date.newInstance(2021, 5, 10);
        caso3.Status = 'Novo';
        caso3.Assunto__c = assunto.Id;
        insert caso3;
        casosInadimplentes.add(caso3);

		Test.startTest();
		SchedulableContext sc = null;
		CancelamentoInvoluntarioScheduler cancelamentoVoluntario = new CancelamentoInvoluntarioScheduler();
		cancelamentoVoluntario.execute(sc);
		Test.stopTest();

        List<Case> casosEncontrado = [SELECT Id FROM Case];

        System.assertEquals(4, casosEncontrado.size());

	}


    static void naoAtingiuLimiteVencimentoPrimeiraCobrancaTest() {

		Account conta = TestUtils.obterPrimeiraContaEncontrada();

        Contact contato = TestUtils.criarContato(conta, true);
        Contrato_Pai__c contratoPai = TestUtils.criarContratoPai(conta, false);
        contratoPai.Contador_de_casos_de_inadimplencia__c = 4;
        contratoPai.Conta__c = conta.Id;
        insert contratoPai;

        Contract filho = TestUtils.criarContratoFilho(false, conta, contratoPai, Test.getStandardPricebookId());
        filho.ID_Assinatura_SAP__c = '999999';
        insert filho;

        Entitlement direito = TestUtils.criarDireito(true, conta);

        Administracao_de_Assuntos__c assunto = TestUtils.criarAssunto(false, direito);
        assunto.Id_externo__c = 'AS-0083';
        insert assunto;

        List<Case> casosInadimplentes = new List<Case>();
        Case caso1 = TestUtils.criarCaso(false, conta, contato, assunto);
        caso1.Vencimento_da_fatura__c = Date.today();
        caso1.Status = 'Novo';
        caso1.Assunto__c = assunto.Id;
        insert caso1;
        casosInadimplentes.add(caso1);
        Case caso2 = TestUtils.criarCaso(false, conta, contato, assunto);
        caso2.AccountId = contratoPai.Conta__c;
        caso2.Vencimento_da_fatura__c = Date.today();
        caso2.Status = 'Novo';
        caso2.Assunto__c = assunto.Id;
        insert caso2;
        casosInadimplentes.add(caso2);
        Case caso3 = TestUtils.criarCaso(false, conta, contato, assunto);
        caso3.AccountId = contratoPai.Conta__c;
        caso3.Vencimento_da_fatura__c = Date.today();
        caso3.Status = 'Novo';
        caso3.Assunto__c = assunto.Id;
        insert caso3;
        casosInadimplentes.add(caso3); 
        Case caso4 = TestUtils.criarCaso(false, conta, contato, assunto);
        caso4.AccountId = contratoPai.Conta__c;
        caso4.Vencimento_da_fatura__c = Date.today().addDays(-1);
        caso4.Status = 'Novo';
        caso4.Assunto__c = assunto.Id;
        insert caso4;
        casosInadimplentes.add(caso4);

		Test.startTest();
		SchedulableContext sc = null;
		CancelamentoInvoluntarioScheduler cancelamentoVoluntario = new CancelamentoInvoluntarioScheduler();
		cancelamentoVoluntario.execute(sc);
		Test.stopTest();

        List<Case> casosEncontrado = [SELECT Id, Vencimento_da_fatura__c FROM Case ORDER BY Vencimento_da_fatura__c];

        System.assertEquals(5, casosEncontrado.size());
        System.assertEquals(1, casosEncontrado[0].Vencimento_da_fatura__c.daysBetween(Date.today()));

	}

    @isTest
    static void exceptionTest() {

		Test.startTest();
		SchedulableContext sc;
		CancelamentoInvoluntarioScheduler cancelamentoVoluntario = new CancelamentoInvoluntarioScheduler();
		cancelamentoVoluntario.execute(sc);
		Test.stopTest();

	}
>>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65:force-app/main/default/classes/CancelamentoInvoluntarioSchedulerTest.cls
}