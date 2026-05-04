@isTest
public class UpgradeAssinaturaSAPUseCaseTest {
    public static final String FORMA_DE_PAGAMENTO = 'Cartão de Crédito';
    public static final Integer DIARIAS = 7;
    
    @TestSetup
    static void makeData() {
        Account conta = TestUtils.criarConta(false);
        conta.Id_Assinatura_Vindi__c = '585009';
        insert conta;

        Contact contato = TestUtils.criarContato(conta, true);

        Contrato_Pai__c contratoPai = TestUtils.criarContratoPai(conta, true);

        Id bookPadraoId = Test.getStandardPricebookId();

        Contract contratoFilho = TestUtils.criarContratoFilho(false, conta, contratoPai, bookPadraoId);
        contratoFilho.Id_Assinatura_SAP__c =  '999999';
        insert contratoFilho;

        Product2 produtoMulta = TestUtils.criarProdutoMulta();
        insert produtoMulta;
        
        Product2 produtoBasicoDuplo = TestUtils.criarProdutoBasicoDuplo();
        produtoBasicoDuplo.IdVindi__c = '160010';
        insert produtoBasicoDuplo;

        Product2 produtoCompletoDuplo = TestUtils.criarProdutoCompletoDuplo();
        produtoCompletoDuplo.IdVindi__c = '172758';
        insert produtoCompletoDuplo;

        Product2 produtoTaxaAdministrativo = TestUtils.criarProdutoTaxaAdministrativo();
        insert produtoTaxaAdministrativo;

        PricebookEntry pricebookEntryBasicoDuplo = TestUtils.criarPricebookEntry(bookPadraoId, produtoBasicoDuplo, 200);
        insert pricebookEntryBasicoDuplo;
        
        PricebookEntry pricebookEntryCompletoDuplo = TestUtils.criarPricebookEntry(bookPadraoId, produtoCompletoDuplo, 300);
        insert pricebookEntryCompletoDuplo;

        PricebookEntry pricebookEntryMulta = TestUtils.criarPricebookEntry(bookPadraoId, produtoMulta, 215);
        insert pricebookEntryMulta;
        
        SBQQ__Quote__c cotacaoAtual = TestUtils.criarCotacaoSemOpp(conta, OpportunityPickListsValues.CARTAO_CREDITO, false);
        cotacaoAtual.SBQQ__Status__c = QuotePickListsValues.APROVADA;
        cotacaoAtual.SBQQ__Type__c = QuotePickListsValues.ADESAO;
        insert cotacaoAtual;

        SBQQ__QuoteLine__c linhaCotacaoProdutoAtual = TestUtils.criarLinhaDeCotacao(cotacaoAtual, produtoBasicoDuplo, pricebookEntryBasicoDuplo, 7);
        linhaCotacaoProdutoAtual.IdVindiItemAssinatura__c = '813381';
        linhaCotacaoProdutoAtual.DocEntry__c = '123123';
        linhaCotacaoProdutoAtual.SBQQ__DefaultSubscriptionTerm__c = 12;
        linhaCotacaoProdutoAtual.SBQQ__Number__c = 3;
        insert linhaCotacaoProdutoAtual;

        SBQQ__Subscription__c assinaturaAtual = TestUtils.criarAssinatura(false, conta, produtoBasicoDuplo, contratoFilho);
        assinaturaAtual.SBQQ__QuoteLine__c = linhaCotacaoProdutoAtual.Id;
        assinaturaAtual.SBQQ__OriginalQuoteLine__c = linhaCotacaoProdutoAtual.Id;
        assinaturaAtual.QuoteLineAnterior__c = linhaCotacaoProdutoAtual.Id;
        assinaturaAtual.SBQQ__Quantity__c = 7;
        insert assinaturaAtual;

        SBQQ__Quote__c novaCotacao = TestUtils.criarCotacaoSemOpp(conta, OpportunityPickListsValues.CARTAO_CREDITO, false);
        novaCotacao.SBQQ__Status__c = QuotePickListsValues.DRAFT;
        novaCotacao.SBQQ__Type__c = QuotePickListsValues.UPGRADE;
        novaCotacao.SBQQ__LastCalculatedOn__c = Datetime.now();
        insert novaCotacao;

        List<SBQQ__QuoteLine__c> linhas = new List<SBQQ__QuoteLine__c>();

        SBQQ__QuoteLine__c linhaCotacaoProdutoAtualAtualizado = TestUtils.criarLinhaDeCotacao(novaCotacao, produtoBasicoDuplo, pricebookEntryBasicoDuplo, 3);
        linhaCotacaoProdutoAtualAtualizado.SBQQ__DefaultSubscriptionTerm__c = 12;
        linhaCotacaoProdutoAtualAtualizado.SBQQ__Number__c = 2;
        linhaCotacaoProdutoAtualAtualizado.DocEntry__c = '123123';
        linhas.add(linhaCotacaoProdutoAtualAtualizado);

        SBQQ__QuoteLine__c linhaCotacaoProdutoUpgrade = TestUtils.criarLinhaDeCotacao(novaCotacao, produtoCompletoDuplo, pricebookEntryCompletoDuplo, 4);
        linhaCotacaoProdutoUpgrade.SBQQ__DefaultSubscriptionTerm__c = 11;
        linhaCotacaoProdutoUpgrade.SBQQ__Number__c = 1;
        linhas.add(linhaCotacaoProdutoUpgrade);

        insert linhas;

        SBQQ__Subscription__c novaAssinaturaUpgrade = TestUtils.criarAssinatura(false, conta, produtoCompletoDuplo, contratoFilho);
        novaAssinaturaUpgrade.SBQQ__Quantity__c = 4;
        novaAssinaturaUpgrade.SBQQ__QuoteLine__c = linhaCotacaoProdutoUpgrade.Id;
        novaAssinaturaUpgrade.SBQQ__OriginalQuoteLine__c = linhaCotacaoProdutoUpgrade.Id;
        insert novaAssinaturaUpgrade;        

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
        caso.Assinatura_Gerada__c = novaAssinaturaUpgrade.Id;
        caso.DiariasAlteradas__c = 1;
        caso.Credito__c = 0;
        insert caso;

        Resgate__c resgate = TestUtils.criarResgate(false, conta, caso);
        resgate.IdVindiFatura__c = null;
        insert resgate;    
        
        Carta_de_Credito__c carta1 = TestUtils.criarCartaDeCredito(caso, 200);
        carta1.DocEntry_SAP__c = '123123';
        insert carta1;
        
        Resgate_de_Credito__c resgateCred = TestUtils.criarResgateDeCredito(resgate, carta1, conta, 200, false);
        resgateCred.RecordTypeId = ResgateDeCreditoTipoDeRegistro.ABATIMENTO_MENSALIDADE_ATUAL;
        insert resgateCred;

        Item_de_manutencao__c itemValorPago = new ItemDeManutencaoFactory(assinaturaAtual, caso).definirItemValoresPagos(800, 1, 7, 200);
        itemValorPago.CartaDeCredito__c = carta1.Id;
        insert itemValorPago;

        Item_de_manutencao__c itemDiariasReduzidas = new ItemDeManutencaoFactory(assinaturaAtual, caso).definirItemDiariasReduzidas(200, 4, 2, 12);
        itemDiariasReduzidas.DocEntry__c = '123123';
        itemDiariasReduzidas.TransNum__c = '321321';
        insert itemDiariasReduzidas;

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

        request = new Request_Parameters__c();
        request.Name = 'ConsultarParcelaSAP';
        request.Endpoint__c = '/Invoices';
        request.Method__c = 'GET';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'SAP';
        request.Content_Type__c = 'application/json';
        requests.add(request);

        request = new Request_Parameters__c();
        request.name = 'ConsultarParcelinhasSAP';
        request.Endpoint__c = '/SQLQueries(\'sqlParcelas\')/List';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'GET';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'SAP';
        requests.add(request);

        request = new Request_Parameters__c();
        request.Name = 'CriarCartaDeCreditoSAP';
        request.Method__c = 'POST';
        request.Endpoint__c = '/CreditNotes';
        request.Named_Credential__c = 'SAP';
        request.Content_Type__c = 'application/json';
        request.TimeOut__c = 20000;
        requests.add(request);

        request = new Request_Parameters__c();
        request.Name = 'CriarReconciliacaoSAP';
        request.Method__c = 'POST';
        request.Endpoint__c = '/InternalReconciliations';
        request.Named_Credential__c = 'SAP';
        request.Content_Type__c = 'application/json';
        request.TimeOut__c = 20000;
        requests.add(request);

        request = new Request_Parameters__c();
        request.Name = 'CriarPagamentosRecebidosSAP';
        request.Endpoint__c = '/IncomingPayments';
        request.Method__c = 'POST';
        request.TimeOut__c = 120000;
        request.Named_Credential__c = 'SAP';
        request.Content_Type__c = 'application/json';
        requests.add(request);

        request = new Request_Parameters__c();
        request.Name = 'ConsultarPagamentosRecebidosSAP';
        request.Endpoint__c = '/IncomingPayments';
        request.Method__c = 'GET';
        request.TimeOut__c = 120000;
        request.Named_Credential__c = 'SAP';
        request.Content_Type__c = 'application/json';
        requests.add(request);

        request = new Request_Parameters__c();
        request.Name = 'CancelarPagamentosRecebidosSAP';
        request.Endpoint__c = '/IncomingPayments({id})/CancelbyCurrentSystemDate';
        request.Method__c = 'POST';
        request.TimeOut__c = 120000;
        request.Named_Credential__c = 'SAP';
        request.Content_Type__c = 'application/json';
        requests.add(request);

        request = new Request_Parameters__c ();
        request.Name = 'ConsultarPeriodosVindi';
        request.Endpoint__c = '/periods';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'GET';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'Vindi';
        requests.add(request);

        insert requests;
    }

    @isTest
    public static void deveRealizarOperacoesNoSAPNoUpgradeParcialDeAssinaturaTest() {
        mockServices();

        Case casoUpgrade = TestUtils.obterPrimeiroCasoEncontrado();
        SBQQ__Subscription__c assinaturaAtual = obterAssinatura(3);
        SBQQ__Subscription__c assinaturaUpgrade = obterAssinatura(1);
        SBQQ__QuoteLine__c quoteLineAtual = obterQuoteLineAtual();
        SBQQ__QuoteLine__c quoteLineUpgrade = obterQuoteLineUpgrade();
        Item_de_manutencao__c imVp = new ItemDeManutencaoRepository().obterItemDeManutencaoValoresPagosMaisRecente(assinaturaAtual.Id);
        Item_de_manutencao__c imDr = [SELECT Id, 
                                            Conta__c, 
                                            Quantidade__c, 
                                            ValorProporcional__c, 
                                            Assinatura__r.Name, 
                                            Assunto__r.Name,
                                            Conta__r.Id_SAP_txt__c,
                                            Conta__r.Id_SAP__c,
                                            Valor__c,
                                            DocEntry__c,
                                            TransNum__c,
<<<<<<< HEAD
                                            ReconNum__c
=======
                                            ReconNum__c,
                                            CiclosUtilizados__c
>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65
                                    FROM Item_de_manutencao__c 
                                    WHERE RecordTypeId =: ItemDeManutencaoTipoDeRegistro.DIARIAS_REDUZIDAS LIMIT 1];
        System.debug('IM Diaria Reduzida::: ' + imDr);
        
        Carta_de_Credito__c carta = new CartaDeCreditoRepository().obterPorId(imVp.CartaDeCredito__c);
        System.debug('Carta::: ' + carta);
        List<Resgate_de_Credito__c> resgatesCredito = new ResgateDeCreditoRepository().obterResgatesDeCreditoParaReconciliacao(carta.Id);
        System.debug('Resgates::: ' + resgatesCredito);
        Log log = new Log();

        Item_de_manutencao__c descRetencao = new ItemDeManutencaoFactory(assinaturaAtual, casoUpgrade).definirItemDeDesconto(ItemDeManutencaoTipoDeRegistro.DESCONTO_RETENCAO, 5, 200, 6, 40);
        descRetencao.DocEntry__c = '123123';
        insert descRetencao;

        Test.startTest();
        new UpgradeAssinaturaSAPUseCase(assinaturaAtual, assinaturaUpgrade, quoteLineAtual, quoteLineUpgrade, imVp, imDr, carta, resgatesCredito, log).executar();
        Test.stopTest();

        Assert.isNotNull(quoteLineUpgrade.DocEntry__c, 'O DocEntry da criação do parcelão deve estar preenchido');
        Assert.isNotNull(quoteLineUpgrade.DocNum__c, 'O DocNum da criação do parcelão deve estar preenchido');
        Assert.isNotNull(quoteLineUpgrade.TransNum__c, 'O TransNum da criação do parcelão deve estar preenchido');
    }

    @isTest
    public static void deveRealizarOperacoesNoSAPNoUpgradeTotalDeAssinaturaTest() {
        mockServices();

        SBQQ__Subscription__c assinaturaAtual = obterAssinatura(3);
        assinaturaAtual.SBQQ__Quantity__c = 0;
        update assinaturaAtual;

        SBQQ__Subscription__c assinaturaUpgrade = obterAssinatura(1);
        SBQQ__QuoteLine__c quoteLineAtual = obterQuoteLineAtual();
        SBQQ__QuoteLine__c quoteLineUpgrade = obterQuoteLineUpgrade();
        Log log = new Log();

        Test.startTest();
        new UpgradeAssinaturaSAPUseCase(assinaturaAtual, assinaturaUpgrade, quoteLineAtual, quoteLineUpgrade, null, null, null, null, log).executar();
        Test.stopTest();

        Assert.isNotNull(quoteLineUpgrade.DocEntry__c, 'O DocEntry da criação do parcelão deve estar preenchido');
        Assert.isNotNull(quoteLineUpgrade.DocNum__c, 'O DocNum da criação do parcelão deve estar preenchido');
        Assert.isNotNull(quoteLineUpgrade.TransNum__c, 'O TransNum da criação do parcelão deve estar preenchido');
    }

    private static void mockServices() {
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

        StaticResourceCalloutMock mockGetParcelaSAP = new StaticResourceCalloutMock();
        mockGetParcelaSAP.setStaticResource('GetParcelaoComParcelinhasSAPResource');
        multiStaticMock.addRequestMock('callout:SAP/Invoices(123123)', mockGetParcelaSAP);

        StaticResourceCalloutMock mockParcelinhas = new StaticResourceCalloutMock();
        mockParcelinhas.setStaticResource('GetParcelinhasSAPResource');
        multiStaticMock.addRequestMock('callout:SAP/SQLQueries(\'sqlParcelas\')/List?docEntry=123123', mockParcelinhas);

        StaticResourceCalloutMock mockCreditNotesSAP = new StaticResourceCalloutMock();
        mockCreditNotesSAP.setStatusCode(201);
        mockCreditNotesSAP.setStaticResource('CriarCartaDeCreditoSAPSucesso');
        multiStaticMock.addRequestMock('callout:SAP/CreditNotes', mockCreditNotesSAP);

        StaticResourceCalloutMock mockReconciliacaoSAP = new StaticResourceCalloutMock();
        mockReconciliacaoSAP.setStaticResource('PostReconciliacaoSAPResource');
        multiStaticMock.addRequestMock('callout:SAP/InternalReconciliations', mockReconciliacaoSAP);

        StaticResourceCalloutMock mockIncomingPaymentsSAP = new StaticResourceCalloutMock();
        mockIncomingPaymentsSAP.setStaticResource('PostDescontoRetencaoSAPResource');
        multiStaticMock.addRequestMock('callout:SAP/IncomingPayments', mockIncomingPaymentsSAP);

        StaticResourceCalloutMock mockGetIncomingPaymentsSAP = new StaticResourceCalloutMock();
        mockGetIncomingPaymentsSAP.setStaticResource('PostDescontoRetencaoSAPResource');
        multiStaticMock.addRequestMock('callout:SAP/IncomingPayments(123123)', mockGetIncomingPaymentsSAP);

        StaticResourceCalloutMock mockCancelIncomingPaymentsSAP = new StaticResourceCalloutMock();
        mockCancelIncomingPaymentsSAP.setStaticResource('PostDescontoRetencaoSAPResource');
        mockCancelIncomingPaymentsSAP.setStatusCode(200);
        multiStaticMock.addRequestMock('callout:SAP/IncomingPayments(123123)/CancelbyCurrentSystemDate', mockCancelIncomingPaymentsSAP);

<<<<<<< HEAD
=======
        StaticResourceCalloutMock mockGetPeriodosVindi = new StaticResourceCalloutMock();
        mockGetPeriodosVindi.setStaticResource('GetConsultaPeriodosVindi');
        mockGetPeriodosVindi.setStatusCode(200);
        multiStaticMock.addRequestMock('callout:Vindi/periods?query=subscription_id%3A585009+AND+billing_at%3C%3D' + String.valueOf(System.today()) + '&sort_by=cycle&sort_order=desc&per_page=1', mockGetPeriodosVindi);

>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65
        String idVindi = [SELECT Id_Assinatura_Vindi__c FROM Account LIMIT 1].Id_Assinatura_Vindi__c;

        PeriodoVindiCalloutTest.MockPeriodGetListRequest mockPeriodo = new PeriodoVindiCalloutTest.MockPeriodGetListRequest(Date.today().addMonths(-15), 200);
        multiStaticMock.addRequestMock('callout:Vindi/periods?query=subscription_id=' + idVindi + '&sort_by=cycle&sort_order=desc&per_page=1', mockPeriodo);

        Test.setMock(HttpCalloutMock.class, multiStaticMock);
    }

    private static SBQQ__QuoteLine__c obterQuoteLineUpgrade() {
        return [SELECT Id,
                        SBQQ__Quote__c,
                        SBQQ__Quote__r.Cliente_deseja_ser_fidelizado__c,
                        SBQQ__Quote__r.SBQQ__Account__r.Id_Assinatura_Vindi__c,
                        SBQQ__Quote__r.SBQQ__Account__r.Id_SAP__c,
                        SBQQ__Quote__r.SBQQ__Account__c,
                        SBQQ__Product__r.ProductCode,
                        SBQQ__ListTotal__c,
                        SBQQ__ProductSubscriptionType__c,
                        SBQQ__SubscriptionType__c,
                        SBQQ__TotalDiscountAmount__c,
                        SBQQ__ProductName__c,
                        SBQQ__ListPrice__c, //preco sem desconto unitario
                        SBQQ__ProductCode__c,
                        SBQQ__Quantity__c,
                        SBQQ__NetTotal__c,
                        SBQQ__NetPrice__c, //preco com desconto
                        SBQQ__AdditionalDiscountAmount__c,
                        Valor_Mensal__c,
                        DocEntry__c,
                        DocEntry_Parcela_Unica_Diaria_Utilizada__c,
                        TransNum_Parcela_Unica_Diaria_Utilizada__c,
                        DocNum__c,
                        TransNum__c,
                        SBQQ__Discount__c,
                        SBQQ__AdditionalDiscount__c,
                        SBQQ__Product__r.IdVindi__c,
                        SBQQ__Product__r.SBQQ__SubscriptionType__c,
                        SBQQ__Product__r.Control_Account__c,
                        SBQQ__Product__r.Categoria_SAP__c,
                        IdVindiItemAssinaturaDesconto__c,
                        SBQQ__Product__r.IdSAP__c,
                        SBQQ__DefaultSubscriptionTerm__c,
                        SBQQ__EffectiveQuantity__c,
                        IdVindiItemAssinatura__c,
                        SBQQ__Quote__r.SBQQ__Opportunity2__r.Tipo_da_Oportunidade__c,
                        SBQQ__Quote__r.Recorrencia__c,
                        SBQQ__Quote__r.Parcelamento__c,
                        CiclosDePagamento__c
                FROM SBQQ__QuoteLine__c
                WHERE SBQQ__Number__c = 1];
    }

    private static SBQQ__QuoteLine__c obterQuoteLineAtual() {
        return [SELECT Id,
                        SBQQ__Quote__c,
                        SBQQ__Quote__r.Cliente_deseja_ser_fidelizado__c,
                        SBQQ__Quote__r.SBQQ__Account__r.Id_Assinatura_Vindi__c,
                        SBQQ__Quote__r.SBQQ__Account__r.Id_SAP__c,
                        SBQQ__Quote__r.SBQQ__Account__c,
                        SBQQ__Product__r.ProductCode,
                        SBQQ__ListTotal__c,
                        SBQQ__ProductSubscriptionType__c,
                        SBQQ__SubscriptionType__c,
                        SBQQ__TotalDiscountAmount__c,
                        SBQQ__ProductName__c,
                        SBQQ__ListPrice__c, //preco sem desconto unitario
                        SBQQ__ProductCode__c,
                        SBQQ__Quantity__c,
                        SBQQ__NetTotal__c,
                        SBQQ__NetPrice__c, //preco com desconto
                        SBQQ__AdditionalDiscountAmount__c,
                        Valor_Mensal__c,
                        DocEntry__c,
                        DocEntry_Parcela_Unica_Diaria_Utilizada__c,
                        TransNum_Parcela_Unica_Diaria_Utilizada__c,
                        DocNum__c,
                        TransNum__c,
                        SBQQ__Discount__c,
                        SBQQ__AdditionalDiscount__c,
                        SBQQ__Product__r.IdVindi__c,
                        SBQQ__Product__r.SBQQ__SubscriptionType__c,
                        SBQQ__Product__r.Control_Account__c,
                        SBQQ__Product__r.Categoria_SAP__c,
                        IdVindiItemAssinaturaDesconto__c,
                        SBQQ__Product__r.IdSAP__c,
                        SBQQ__DefaultSubscriptionTerm__c,
                        SBQQ__EffectiveQuantity__c,
                        IdVindiItemAssinatura__c,
                        SBQQ__Quote__r.SBQQ__Opportunity2__r.Tipo_da_Oportunidade__c,
                        SBQQ__Quote__r.Recorrencia__c,
                        SBQQ__Quote__r.Parcelamento__c,
                        CiclosDePagamento__c
                FROM SBQQ__QuoteLine__c
                WHERE SBQQ__Number__c = 2];
    }

    private static SBQQ__Subscription__c obterAssinatura(Integer numberQuoteLine) {
        return [SELECT  Id,
                        Name,
                        SBQQ__Account__c,
                        SBQQ__Contract__c,
                        SBQQ__RenewedDate__c,
                        SBQQ__Product__c,
                        SBQQ__ProductName__c,
                        SBQQ__StartDate__c,
                        SBQQ__EndDate__c,
                        SBQQ__SubscriptionEndDate__c,
                        SBQQ__SubscriptionStartDate__c,
                        SBQQ__Quantity__c,
                        SBQQ__RenewalQuantity__c,
                        CreatedDate,
                        UnitPrice_SAP__c,
                        Valor_Total_Bruto_da_Assinatura__c,
                        Valor_Total_Liquido_da_Assinatura__c,
                        SBQQ__QuoteLine__r.IdVindiItemAssinatura__c,
                        SBQQ__Product__r.Name,
                        SBQQ__Product__r.Categoria_SAP__c,
                        SBQQ__Product__r.Control_Account__c,
                        SBQQ__Product__r.IdSAP__c,
                        Status__c,
                        Multa__c,
                        SBQQ__ListPrice__c,
                        SBQQ__NetPrice__c,
                        DiariasNaoUtilizadas__c,
                        DiariasUtilizadas__c,
                        SBQQ__SpecialPrice__c,
                        SBQQ__RegularPrice__c,
                        SBQQ__CustomerPrice__c,
                        SBQQ__SubscriptionType__c,
                        SBQQ__AdditionalDiscountAmount__c,
                        SBQQ__Product__r.IdVindi__c,
                        Motivo_do_cancelamento__c,
                        SBQQ__Account__r.Id_Assinatura_Vindi__c,
                        SBQQ__Account__r.Id_SAP__c,
                        SBQQ__Account__r.Id_SAP_txt__c,
                        SBQQ__Account__r.Id_Vindi__c,
                        SBQQ__QuoteLine__r.SBQQ__PricebookEntryId__c,
                        SBQQ__QuoteLine__r.SBQQ__TotalDiscountAmount__c,
                        SBQQ__QuoteLine__r.SBQQ__NetTotal__c,
                        SBQQ__QuoteLine__r.Valor_Mensal__c,
                        SBQQ__QuoteLine__r.DocEntry__c,
                        SBQQ__QuoteLine__r.TransNum__c,
                        SBQQ__QuoteLine__r.CiclosDePagamento__c,
                        Valor_do_desconto_por_diaria__c,
                        Valor_Mensal_da_Assinatura__c,
                        Id_Multa_Vindi__c,
                        SBQQ__Discount__c,
                        SBQQ__OriginalQuoteLine__r.Ciclos_criados_Vindi__c,
                        SBQQ__OriginalQuoteLine__r.Ciclos_passado_Legado__c,
                        SBQQ__OriginalQuoteLine__r.Ciclos_totais_Legado__c,
                        SBQQ__Contract__r.Meses_de_congelamento__c,
                        SBQQ__Contract__r.Data_do_ultimo_vencimento__c,
                        SBQQ__Contract__r.ID_Assinatura_SAP__c,
                        SBQQ__Contract__r.ContractNumber,
                        SBQQ__Contract__r.StartDate,
                        SBQQ__Contract__r.EndDate,
                        SBQQ__OriginalQuoteLine__r.IdVindiItemAssinatura__c,
                        SBQQ__OriginalQuoteLine__r.CiclosDePagamento__c,
                        SBQQ__ProductSubscriptionType__c,
                        QuoteLineAnterior__r.SBQQ__DefaultSubscriptionTerm__c,
                        QuoteLineAnterior__r.SBQQ__Quantity__c,
                        QuoteLineAnterior__r.Valor_Mensal__c,
                        QuoteLineAnterior__r.DocEntry__c,
                        QuoteLineAnterior__r.TransNum__c,
                        (
                            SELECT Id, Status, Resgate__c, Valor_de_resgate__c
                            FROM SBQQ__CoveredAssets__r
                            WHERE Status IN ('Reservado', 'Em conversão')
                        )
                FROM SBQQ__Subscription__c 
                WHERE SBQQ__QuoteLine__r.SBQQ__Number__c =: numberQuoteLine
                LIMIT 1];
    }
}