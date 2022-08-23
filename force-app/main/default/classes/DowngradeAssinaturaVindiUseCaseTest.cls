/**
 * @Author: Gabriel Oliveira
 * @Descrição: Classe de Teste da DowngradeAssinaturaVindiUseCase
 * @Data: 23/12/2021
 */

@isTest
public class DowngradeAssinaturaVindiUseCaseTest {

    @testSetup
    public static void criarDadosTesteConsulta() {

        Account conta = TestUtils.criarConta(false);
        conta.Id_Assinatura_Vindi__c = '585009';
        insert conta;

        Contrato_Pai__c contratoPai = TestUtils.criarContratoPai(conta, true);

        Id bookPadraoId = Test.getStandardPricebookId();

        Contract contratoFilho = TestUtils.criarContratoFilho(false, conta, contratoPai, bookPadraoId);
        contratoFilho.Id_Assinatura_SAP__c =  '999999';
        insert contratoFilho;

        Product2 produtoBasicoDuplo = TestUtils.criarProdutoBasicoDuplo();
        produtoBasicoDuplo.IdVindi__c = '160010';
        insert produtoBasicoDuplo;

        Product2 produtoCompletoDuplo = TestUtils.criarProdutoCompletoDuplo();
        produtoCompletoDuplo.IdVindi__c = '172758';
        insert produtoCompletoDuplo;

        Product2 produtoMulta = TestUtils.criarProdutoMulta();
        insert produtoMulta;

        Product2 produtoTaxaAdministrativo = TestUtils.criarProdutoTaxaAdministrativo();
        insert produtoTaxaAdministrativo;

        PricebookEntry pricebookEntryBasicoDuplo = TestUtils.criarPricebookEntry(bookPadraoId, produtoBasicoDuplo, 200);
        insert pricebookEntryBasicoDuplo;
        
        PricebookEntry pricebookEntryCompletoDuplo = TestUtils.criarPricebookEntry(bookPadraoId, produtoCompletoDuplo, 300);
        insert pricebookEntryCompletoDuplo;
        
        PricebookEntry pricebookEntryMulta = TestUtils.criarPricebookEntry(bookPadraoId, produtoMulta, 215);
        insert pricebookEntryMulta;
        
        SBQQ__Quote__c cotacao = TestUtils.criarCotacaoSemOpp(conta, OpportunityPickListsValues.CARTAO_CREDITO, true);

        SBQQ__QuoteLine__c linhaCotacaoProdutoAtual = TestUtils.criarLinhaDeCotacao(cotacao, produtoCompletoDuplo, pricebookEntryCompletoDuplo, 7);
        linhaCotacaoProdutoAtual.IdVindiItemAssinatura__c = '813381';
        linhaCotacaoProdutoAtual.SBQQ__DefaultSubscriptionTerm__c = 12;
        insert linhaCotacaoProdutoAtual;

        SBQQ__QuoteLine__c linhaCotacaoNovaAssinaturaDowngrade = TestUtils.criarLinhaDeCotacao(cotacao, produtoBasicoDuplo, pricebookEntryBasicoDuplo, 4);
        linhaCotacaoNovaAssinaturaDowngrade.SBQQ__DefaultSubscriptionTerm__c = 8;
        insert linhaCotacaoNovaAssinaturaDowngrade;

        SBQQ__Subscription__c assinaturaAtual = TestUtils.criarAssinatura(false, conta, produtoCompletoDuplo, contratoFilho);
        assinaturaAtual.SBQQ__QuoteLine__c = linhaCotacaoProdutoAtual.Id;
        assinaturaAtual.SBQQ__Quantity__c = 8;
        insert assinaturaAtual;

        SBQQ__Subscription__c novaAssinaturaDowngrade = TestUtils.criarAssinatura(false, conta, produtoBasicoDuplo, contratoFilho);
        novaAssinaturaDowngrade.SBQQ__QuoteLine__c = linhaCotacaoNovaAssinaturaDowngrade.Id;
        novaAssinaturaDowngrade.SBQQ__Quantity__c = 2;
        insert novaAssinaturaDowngrade;

        SBQQ__QuoteLine__c linhaCotacaoProdutoMulta = TestUtils.criarLinhaDeCotacao(cotacao, produtoMulta, pricebookEntryMulta, 1);
        linhaCotacaoProdutoMulta.SBQQ__DefaultSubscriptionTerm__c = 1;
        insert linhaCotacaoProdutoMulta;

        List<Request_Parameters__c> requests = new List<Request_Parameters__c>();
        Request_Parameters__c request = new Request_Parameters__c();
        request.name = 'AtualizarProdutoNaAssinaturaVindi';
        request.Endpoint__c = '/product_items';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'PUT';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'Vindi';
        requests.add(request);

        request = new Request_Parameters__c();
        request.name = 'AdicionarProdutoNaAssinaturaVindi';
        request.Endpoint__c = '/product_items';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'POST';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'Vindi';
        requests.add(request);

        request = new Request_Parameters__c();
        request.name = 'AdicionarDescontoNaAssinaturaVindi';
        request.Endpoint__c = '/discounts';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'POST';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'Vindi';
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
        request.name = 'AtualizarAssinaturaSap';
        request.Endpoint__c = '/BlanketAgreements';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'PATCH';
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
        request.Name = 'CriarParcelaSAP';
        request.Endpoint__c = '/Invoices';
        request.Method__c = 'POST';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'SAP';
        request.Content_Type__c = 'application/json';
        requests.add(request);

        insert requests;
    }

    @isTest
    public static void iniciarTest() {
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        Product2 produtoBasicoDuplo = [SELECT Id, Name, ProductCode FROM Product2 WHERE ProductCode =: 'BASICODUPLO'];
        Product2 produtoCompletoDuplo = [SELECT Id, Name, ProductCode FROM Product2 WHERE ProductCode =: 'COMPLETODUPLO'];
        SBQQ__Subscription__c assinaturaAtual = [SELECT Id, Name, SBQQ__Account__c, SBQQ__Quantity__c, SBQQ__Product__c, SBQQ__Product__r.IdVindi__c, SBQQ__ListPrice__c, SBQQ__QuoteLine__r.Id, SBQQ__QuoteLine__r.IdVindiItemAssinatura__c FROM SBQQ__Subscription__c WHERE SBQQ__Product__c =: produtoCompletoDuplo.Id];
        SBQQ__Subscription__c novaAssinaturaDowngrade = [SELECT Id, Name, SBQQ__Account__c, SBQQ__Quantity__c, SBQQ__Product__c, SBQQ__Product__r.IdVindi__c, SBQQ__ListPrice__c, SBQQ__QuoteLine__r.Id, SBQQ__QuoteLine__r.IdVindiItemAssinatura__c, SBQQ__QuoteLine__r.SBQQ__DefaultSubscriptionTerm__c FROM SBQQ__Subscription__c WHERE SBQQ__Product__c =: produtoBasicoDuplo.Id];
        Product2 produtoMulta = [SELECT Id, Name, ProductCode FROM Product2 WHERE ProductCode =:'MULTA'];
        SBQQ__QuoteLine__c linhaCotacaoProdutoMulta = [SELECT Id, Name, SBQQ__Quote__c, SBQQ__Product__c, SBQQ__DefaultSubscriptionTerm__c, IdVindiItemAssinatura__c FROM SBQQ__QuoteLine__c WHERE SBQQ__Product__c =: produtoMulta.Id];
        SBQQ__QuoteLine__c linhaCotacaoNovaAssinaturaDowngrade = [SELECT Id, Name, SBQQ__Quote__c, SBQQ__Product__c, SBQQ__DefaultSubscriptionTerm__c, IdVindiItemAssinatura__c FROM SBQQ__QuoteLine__c WHERE SBQQ__Product__c =: produtoBasicoDuplo.Id];

        DowngradeAssinaturaVindiUseCase.ParametrosProcesso parametros = new DowngradeAssinaturaVindiUseCase.ParametrosProcesso();
        parametros.assinaturaId = assinaturaAtual.Id;
        parametros.idNovaAssinaturaDowngrade = novaAssinaturaDowngrade.Id;
        parametros.mensalidadePlanoDowngrade = 300;
        parametros.idLinhaCotacaoProdutoMulta = linhaCotacaoProdutoMulta.Id;
        parametros.multaNaoCompensatoria = 100;
        parametros.multaPermanenciaMinima = 10;
        parametros.cicloAtual = 4;
        parametros.totalCiclos = 12;
        parametros.credito = 30;
        parametros.diariasAlteradas = 2;
        parametros.valorListaProduto = 126.0;

        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();

        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('PutProductItemsResource');
        multiStaticMock.addRequestMock('callout:Vindi/product_items/813381', mock);

        StaticResourceCalloutMock mock2 = new StaticResourceCalloutMock();
        mock2.setStaticResource('PostProductItemsResource');
        multiStaticMock.addRequestMock('callout:Vindi/product_items', mock2);
        
        StaticResourceCalloutMock mock3 = new StaticResourceCalloutMock();
        mock3.setStaticResource('PostDiscountResource');
        multiStaticMock.addRequestMock('callout:Vindi/discounts', mock3);

        StaticResourceCalloutMock mock4 = new StaticResourceCalloutMock();
        mock4.setStaticResource('GetAssinaturaSapResource');
        multiStaticMock.addRequestMock('callout:SAP/BlanketAgreements(999999)', mock4);
        
        StaticResourceCalloutMock mock5 = new StaticResourceCalloutMock();
        mock5.setStaticResource('LoginSapSucesso');
        multiStaticMock.addRequestMock('https://hana.clubemontreal.com.br:50000/b1s/v1/Login', mock5);
        
        StaticResourceCalloutMock mockParcela = new StaticResourceCalloutMock();
        mockParcela.setStaticResource('PostParcelaSAPResource');
        multiStaticMock.addRequestMock('callout:SAP/Invoices', mockParcela);

        Test.setMock(HttpCalloutMock.class, multiStaticMock);

        System.assertEquals(null, linhaCotacaoNovaAssinaturaDowngrade.IdVindiItemAssinatura__c);
        System.assertEquals(null, linhaCotacaoProdutoMulta.IdVindiItemAssinatura__c);

        Test.startTest();
        new DowngradeAssinaturaVindiUseCase(parametros).iniciar();
        Test.stopTest();

        SBQQ__Subscription__c subAtualizada = TestUtils.obterPrimeiraAssinaturaEncontrada();
        SBQQ__QuoteLine__c linhaCotacaoNovaAssinaturaDowngradeAposUpdate = [SELECT Id, TransNum__c, DocNum__c, DocEntry__c, Name, SBQQ__Quote__c, SBQQ__Product__c, SBQQ__DefaultSubscriptionTerm__c, IdVindiItemAssinatura__c FROM SBQQ__QuoteLine__c WHERE SBQQ__Product__c =: produtoBasicoDuplo.Id];
        SBQQ__QuoteLine__c linhaCotacaoProdutoMultaAposUpdate = [SELECT Id, Name,DocEntry__c, SBQQ__Quote__c, SBQQ__Product__c, SBQQ__DefaultSubscriptionTerm__c, IdVindiItemAssinatura__c FROM SBQQ__QuoteLine__c WHERE SBQQ__Product__c =: produtoMulta.Id];
		
        System.assertEquals('5015660', linhaCotacaoNovaAssinaturaDowngradeAposUpdate.DocEntry__c);
    	System.assertEquals('4319244', linhaCotacaoNovaAssinaturaDowngradeAposUpdate.DocNum__c);
    	System.assertEquals('7245385', linhaCotacaoNovaAssinaturaDowngradeAposUpdate.TransNum__c);
        System.assertEquals('813532', subAtualizada.Id_Multa_Vindi__c);

        System.assertEquals('813532', linhaCotacaoNovaAssinaturaDowngradeAposUpdate.IdVindiItemAssinatura__c);
        System.assertEquals('813532', linhaCotacaoProdutoMultaAposUpdate.IdVindiItemAssinatura__c);
        System.assert(linhaCotacaoProdutoMultaAposUpdate.DocEntry__c != null);


        Log__c log = [SELECT Id, Name, Tipo__c FROM Log__c WHERE Tipo__c =: LogTipo.INTEGRACAO_VINDI LIMIT 1];

        System.assert(log != null);
    }

    @isTest
    public static void assinaturaAtualcomQuantidadeZeroDeveZerarPrecoNaVindi_Test() {
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        Product2 produtoBasicoDuplo = [SELECT Id, Name, ProductCode FROM Product2 WHERE ProductCode =: 'BASICODUPLO'];
        Product2 produtoCompletoDuplo = [SELECT Id, Name, ProductCode FROM Product2 WHERE ProductCode =: 'COMPLETODUPLO'];
        SBQQ__Subscription__c assinaturaAtual = [SELECT Id, Name, SBQQ__Account__c, SBQQ__Quantity__c, SBQQ__Product__c, SBQQ__Product__r.IdVindi__c, SBQQ__ListPrice__c, SBQQ__QuoteLine__r.Id, SBQQ__QuoteLine__r.IdVindiItemAssinatura__c FROM SBQQ__Subscription__c WHERE SBQQ__Product__c =: produtoCompletoDuplo.Id];
        assinaturaAtual.SBQQ__Quantity__c = 0;
        update assinaturaAtual;
        SBQQ__Subscription__c novaAssinaturaDowngrade = [SELECT Id, Name, SBQQ__Account__c, SBQQ__Quantity__c, SBQQ__Product__c, SBQQ__Product__r.IdVindi__c, SBQQ__ListPrice__c, SBQQ__QuoteLine__r.Id, SBQQ__QuoteLine__r.IdVindiItemAssinatura__c, SBQQ__QuoteLine__r.SBQQ__DefaultSubscriptionTerm__c FROM SBQQ__Subscription__c WHERE SBQQ__Product__c =: produtoBasicoDuplo.Id];
        Product2 produtoMulta = [SELECT Id, Name, ProductCode FROM Product2 WHERE ProductCode =:'MULTA'];
        SBQQ__QuoteLine__c linhaCotacaoProdutoMulta = [SELECT Id, Name, SBQQ__Quote__c, SBQQ__ListPrice__c, SBQQ__Product__c, SBQQ__DefaultSubscriptionTerm__c FROM SBQQ__QuoteLine__c WHERE SBQQ__Product__c =: produtoMulta.Id];

        DowngradeAssinaturaVindiUseCase.ParametrosProcesso parametros = new DowngradeAssinaturaVindiUseCase.ParametrosProcesso();
        parametros.assinaturaId = assinaturaAtual.Id;
        parametros.idNovaAssinaturaDowngrade = novaAssinaturaDowngrade.Id;
        parametros.mensalidadePlanoDowngrade = 300;
        parametros.idLinhaCotacaoProdutoMulta = linhaCotacaoProdutoMulta.Id;
        parametros.multaNaoCompensatoria = 100;
        parametros.multaPermanenciaMinima = 10;
        parametros.cicloAtual = 4;
        parametros.totalCiclos = 12;
        parametros.credito = 30;
        parametros.diariasAlteradas = 2;
        parametros.valorListaProduto = linhaCotacaoProdutoMulta.SBQQ__ListPrice__c;

        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();

        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('PutProductItemEmptyResource');
        multiStaticMock.addRequestMock('callout:Vindi/product_items/813381', mock);

        StaticResourceCalloutMock mock2 = new StaticResourceCalloutMock();
        mock2.setStaticResource('PostProductItemsResource');
        multiStaticMock.addRequestMock('callout:Vindi/product_items', mock2);
        
        StaticResourceCalloutMock mock3 = new StaticResourceCalloutMock();
        mock3.setStaticResource('PostDiscountResource');
        multiStaticMock.addRequestMock('callout:Vindi/discounts', mock3);

        StaticResourceCalloutMock mock4 = new StaticResourceCalloutMock();
        mock4.setStaticResource('GetAssinaturaSapResource');
        multiStaticMock.addRequestMock('callout:SAP/BlanketAgreements(999999)', mock4);
        
        StaticResourceCalloutMock mock5 = new StaticResourceCalloutMock();
        mock5.setStaticResource('LoginSapSucesso');
        multiStaticMock.addRequestMock('https://hana.clubemontreal.com.br:50000/b1s/v1/Login', mock5);
        
        StaticResourceCalloutMock mockParcela = new StaticResourceCalloutMock();
        mockParcela.setStaticResource('PostParcelaSAPResource');
        multiStaticMock.addRequestMock('callout:SAP/Invoices', mockParcela);

        Test.setMock(HttpCalloutMock.class, multiStaticMock);

        Test.startTest();
        new DowngradeAssinaturaVindiUseCase(parametros).iniciar();
        Test.stopTest();

        SBQQ__Subscription__c subAtualizada = TestUtils.obterPrimeiraAssinaturaEncontrada();
        SBQQ__QuoteLine__c linhaCotacaoNovaAssinaturaDowngradeAposUpdate = [SELECT Id, TransNum__c, DocNum__c, DocEntry__c, Name, SBQQ__Quote__c, SBQQ__Product__c, SBQQ__DefaultSubscriptionTerm__c, IdVindiItemAssinatura__c FROM SBQQ__QuoteLine__c WHERE SBQQ__Product__c =: produtoBasicoDuplo.Id];
        SBQQ__QuoteLine__c linhaCotacaoProdutoMultaAposUpdate = [SELECT Id, Name, SBQQ__Quote__c, SBQQ__Product__c,DocEntry__c, SBQQ__DefaultSubscriptionTerm__c, IdVindiItemAssinatura__c FROM SBQQ__QuoteLine__c WHERE SBQQ__Product__c =: produtoMulta.Id];
		
        
        System.assertEquals('5015660', linhaCotacaoNovaAssinaturaDowngradeAposUpdate.DocEntry__c);
    	System.assertEquals('4319244', linhaCotacaoNovaAssinaturaDowngradeAposUpdate.DocNum__c);
    	System.assertEquals('7245385', linhaCotacaoNovaAssinaturaDowngradeAposUpdate.TransNum__c);
        System.assertEquals('813532', subAtualizada.Id_Multa_Vindi__c);
        System.assert(linhaCotacaoProdutoMultaAposUpdate.DocEntry__c != null);
        System.assertEquals('813532', linhaCotacaoNovaAssinaturaDowngradeAposUpdate.IdVindiItemAssinatura__c);
        System.assertEquals('813532', linhaCotacaoProdutoMultaAposUpdate.IdVindiItemAssinatura__c);

        Log__c log = [SELECT Id, Name, Tipo__c FROM Log__c WHERE Tipo__c =: LogTipo.INTEGRACAO_VINDI LIMIT 1];

        System.assert(log != null);
    }
}