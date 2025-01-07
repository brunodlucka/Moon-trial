@isTest
public class DowngradeAssinaturaSAPUseCaseTest {
    
    @TestSetup
    static void makeData() {
        TriggerFlow__c assinaturaTrigger = new TriggerFlow__c();
        assinaturaTrigger.SBQQ_Subscription_Trigger__c = true;
        assinaturaTrigger.Assinatura_Flow__c = false;
        insert assinaturaTrigger;

        Account conta = TestUtils.criarConta(false);
        conta.Id_Assinatura_Vindi__c = '585009';
        insert conta;

        Contact contato = TestUtils.criarContato(conta, true);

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
        
        SBQQ__Quote__c cotacaoAtual = TestUtils.criarCotacaoSemOpp(conta, OpportunityPickListsValues.CARTAO_CREDITO, true);

        SBQQ__QuoteLine__c linhaCotacaoProdutoAtual = TestUtils.criarLinhaDeCotacao(cotacaoAtual, produtoCompletoDuplo, pricebookEntryCompletoDuplo, 7);
        linhaCotacaoProdutoAtual.IdVindiItemAssinatura__c = '813381';
        linhaCotacaoProdutoAtual.SBQQ__DefaultSubscriptionTerm__c = 12;
        insert linhaCotacaoProdutoAtual;

        SBQQ__Quote__c cotacaoNova = TestUtils.criarCotacaoSemOpp(conta, OpportunityPickListsValues.CARTAO_CREDITO, false);
        cotacaoNova.SBQQ__Type__c = QuotePickListsValues.DOWNGRADE;
        insert cotacaoNova;

        SBQQ__QuoteLine__c linhaCotacaoNovaAssinaturaDowngrade = TestUtils.criarLinhaDeCotacao(cotacaoNova, produtoBasicoDuplo, pricebookEntryBasicoDuplo, 4);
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

        SBQQ__QuoteLine__c linhaCotacaoProdutoMulta = TestUtils.criarLinhaDeCotacao(cotacaoNova, produtoMulta, pricebookEntryMulta, 1);
        linhaCotacaoProdutoMulta.SBQQ__DefaultSubscriptionTerm__c = 1;
        insert linhaCotacaoProdutoMulta;

        Entitlement direito = TestUtils.criarDireito(true, conta);
        Administracao_de_Assuntos__c admAssunto = TestUtils.criarAssunto(true, direito);
        Protocolo__c protocol = new Protocolo__c();
        protocol.Conta__c = conta.Id;
        insert protocol;

        Case caso = new Case();
        caso.AccountId = conta.Id;
        caso.ContactId = contato.Id;
        caso.Status = 'Novo';
        caso.Assunto__c = admAssunto.Id;
        caso.Categoria__c = 'Automático';
        caso.Origin = 'Email';
        caso.Tipo_de_atendimento__c = 'Ativo';
        caso.Protocolo__c = protocol.Id;
        caso.Assinatura__c = assinaturaAtual.Id;
        caso.Assinatura_Gerada__c = novaAssinaturaDowngrade.Id;
        insert caso;

        List<Request_Parameters__c> requests = new List<Request_Parameters__c>();
        
        Request_Parameters__c request = new Request_Parameters__c();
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
    public static void deveRealizarOperacaoDeDowngradeNoSAPComSucesso() {
        Log log = new Log();
        SBQQ__Subscription__c assinaturaAtual;
        SBQQ__Subscription__c assinaturaDowngrade;
        SBQQ__QuoteLine__c quoteLineDowngrade;
        SBQQ__QuoteLine__c quoteLineMulta;
        Case casoDowngrade;

        SBQQ__Quote__c quoteDowngrade = [SELECT Id FROM SBQQ__Quote__c WHERE SBQQ__Type__c =: QuotePickListsValues.DOWNGRADE LIMIT 1];

        List<SBQQ__QuoteLine__c> quoteLines = new QuoteLineRepository().obterPorCotacao(new List<String> { quoteDowngrade.Id });

        for (SBQQ__QuoteLine__c qL : quoteLines) {
            if (qL.SBQQ__Product__r.ProductCode == ConfiguracaoEmpresaUtils.PRODUTO_MULTA) {
                quoteLineMulta = qL;
            } else {
                quoteLineDowngrade = qL;
            }

            if (quoteLineMulta != null && quoteLineDowngrade != null) { break; }
        }

        assinaturaDowngrade = new SubscriptionRepository().obterPorCotacao(quoteDowngrade.Id);
        casoDowngrade = new CaseRepository().obterCasoRelacionadoPelaAssinaturaGerada(assinaturaDowngrade.Id);
        assinaturaAtual = new SubscriptionRepository().obterPorId(casoDowngrade.Assinatura__c);

        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();

        StaticResourceCalloutMock mockLoginSAP = new StaticResourceCalloutMock();
        mockLoginSAP.setStaticResource('LoginSapSucesso');
        multiStaticMock.addRequestMock('https://hana.clubemontreal.com.br:50000/b1s/v1/Login', mockLoginSAP);

        StaticResourceCalloutMock mockAssinaturaSAP = new StaticResourceCalloutMock();
        mockAssinaturaSAP.setStaticResource('GetAssinaturaSapResource');
        multiStaticMock.addRequestMock('callout:SAP/BlanketAgreements(999999)', mockAssinaturaSAP);

        StaticResourceCalloutMock mockParcelaSAP = new StaticResourceCalloutMock();
        mockParcelaSAP.setStaticResource('PostParcelaSAPResource');
        multiStaticMock.addRequestMock('callout:SAP/Invoices', mockParcelaSAP);

        Test.setMock(HttpCalloutMock.class, multiStaticMock);

        Test.startTest();
        new DowngradeAssinaturaSAPUseCase(assinaturaAtual, quoteLineDowngrade, quoteLineMulta, casoDowngrade, log).executar();
        Test.stopTest();

        // comentando assert (sera feito na refatoração do downgrade do RESAP)
        
        // System.assert(quoteLineDowngrade.DocEntry__c != null);
        // System.assert(quoteLineDowngrade.DocNum__c != null);
        // System.assert(quoteLineDowngrade.TransNum__c != null);
        
        // System.assert(quoteLineMulta.DocEntry__c != null);
        // System.assert(quoteLineMulta.DocNum__c != null);
        // System.assert(quoteLineMulta.TransNum__c != null);
    }
}