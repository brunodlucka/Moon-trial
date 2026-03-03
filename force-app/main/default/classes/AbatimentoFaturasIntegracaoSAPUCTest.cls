@isTest
public class AbatimentoFaturasIntegracaoSAPUCTest {
    @TestSetup
    static void makeData(){
        Account conta = TestUtils.criarConta(true);
        Contact contato = TestUtils.criarContato(conta, true);

        Opportunity opp = TestUtils.criarOportunidade(conta, OpportunityPickListsValues.CARTAO_CREDITO, true);
        SBQQ__Quote__c quote = TestUtils.criarCotacao(opp, OpportunityPickListsValues.CARTAO_CREDITO, true);

        Product2 basico = TestUtils.criarProdutoBasicoDuplo();
        basico.Valor_Maximo__c = 161.37;
        Product2 completo = TestUtils.criarProdutoCompletoDuplo();
        completo.Valor_Maximo__c = 271.26;
        Product2 produtoConversao = TestUtils.criarProdutoTaxaDeConversao();
        List<Product2> listaProdutos = new List<Product2>{basico, completo, produtoConversao};
        insert listaProdutos;

        List<PricebookEntry> entradasPadrao = new List<PricebookEntry>();
        Id catalogoPadraoId = Test.getStandardPricebookId();
        PricebookEntry bookBasico = TestUtils.criarPricebookEntry(catalogoPadraoId, basico, 300.90);
        entradasPadrao.add(bookBasico);
        PricebookEntry bookCompleto = TestUtils.criarPricebookEntry(catalogoPadraoId, completo, 500.90);
        entradasPadrao.add(bookCompleto);
        insert entradasPadrao;

        List<SBQQ__QuoteLine__c> linhas = new List<SBQQ__QuoteLine__c>();
        SBQQ__QuoteLine__c linhaBasico = TestUtils.criarLinhaDeCotacao(quote, basico, bookBasico, 7);
        SBQQ__QuoteLine__c linhaCompleto = TestUtils.criarLinhaDeCotacao(quote, completo, bookCompleto, 10);
        linhas.add(linhaBasico);
        linhas.add(linhaCompleto);
        insert linhas;

        Contrato_Pai__c contratoPai = TestUtils.criarContratoPai(conta, true);
        Contract contratoFilho = TestUtils.criarContratoFilho(true, conta, contratoPai, Test.getStandardPricebookId(), quote.Id, opp.Id);

        List<SBQQ__Subscription__c> assinaturas = new List<SBQQ__Subscription__c>();
        SBQQ__Subscription__c assBasico = TestUtils.criarAssinatura(false, conta, basico, contratoFilho, linhaBasico);
        SBQQ__Subscription__c assCompleto = TestUtils.criarAssinatura(false, conta, completo, contratoFilho, linhaCompleto);
        assinaturas.add(assBasico);
        assinaturas.add(assCompleto);
        insert assinaturas;

        List<Asset> ativos = new List<Asset>();
        ativos.add(TestUtils.criarAtivo(false, conta, basico, assBasico));
        ativos.add(TestUtils.criarAtivo(false, conta, basico, assBasico));
        ativos.add(TestUtils.criarAtivo(false, conta, basico, assBasico));
        ativos.add(TestUtils.criarAtivo(false, conta, basico, assBasico));
        ativos.add(TestUtils.criarAtivo(false, conta, basico, assBasico));
        ativos.add(TestUtils.criarAtivo(false, conta, basico, assBasico));
        ativos.add(TestUtils.criarAtivo(false, conta, basico, assBasico));
        ativos.add(TestUtils.criarAtivo(false, conta, completo, assCompleto));
        ativos.add(TestUtils.criarAtivo(false, conta, completo, assCompleto));
        ativos.add(TestUtils.criarAtivo(false, conta, completo, assCompleto));
        ativos.add(TestUtils.criarAtivo(false, conta, completo, assCompleto));
        ativos.add(TestUtils.criarAtivo(false, conta, completo, assCompleto));
        ativos.add(TestUtils.criarAtivo(false, conta, completo, assCompleto));
        ativos.add(TestUtils.criarAtivo(false, conta, completo, assCompleto));
        ativos.add(TestUtils.criarAtivo(false, conta, completo, assCompleto));
        ativos.add(TestUtils.criarAtivo(false, conta, completo, assCompleto));
        ativos.add(TestUtils.criarAtivo(false, conta, completo, assCompleto));
        insert ativos;

        Entitlement direito = TestUtils.criarDireito(true, conta);
        Administracao_de_Assuntos__c assunto = TestUtils.criarAssunto(true, direito);

        Case caso = TestUtils.criarCaso(true, conta, contato, assunto);
        Resgate__c resgate = TestUtils.criarResgate(true, conta, caso);
        Item_de_resgate__c itemResgate = TestUtils.criarItemDeResgate(true, resgate);

        Carta_de_Credito__c carta = TestUtils.criarCartaDeCredito(caso, 300);
        carta.DocEntry_SAP__c = '45678';
        carta.TransNum_SAP__c = '97086';
        insert carta;

        insert FaturaVindiCalloutFixtures.criarParametroDeConsultaDeFatura();
        Request_Parameters__c parametroReconciliacaoSAP = ReconciliacaoSAPCallOutFixtures.criarParametroReconciliacaoSAP();
        insert parametroReconciliacaoSAP;

        Request_Parameters__c request = new Request_Parameters__c();
        request.name = 'ConsultarParcelinhasSAP';
        request.Endpoint__c = '/SQLQueries(\'sqlParcelas\')/List';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'GET';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'SAP';
        insert request;

        request = new Request_Parameters__c();
        request.Name = 'LoginSAP';
        request.Endpoint__c = 'https://hana.clubemontreal.com.br:50000/b1s/v1/Login';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'POST';
        request.TimeOut__c = 20000;
        request.UserName_Login_SAP__c = 'SBOMONTREAL';
        request.Password_Login_SAP__c = 'Jarvis';
        request.Company_DB_Login_SAP__c = 'J@rv15@GM';
        insert request;

        TestUtils.criarResgateDeCredito(resgate, carta, conta, 300, true);
    }

    @isTest 
    public static void iniciarTestes(){
        Carta_de_Credito__c carta = [SELECT Id FROM Carta_de_Credito__c LIMIT 1];
        Resgate__c resgate = TestUtils.obterPrimeiroResgateEncontrado();
        SBQQ__QuoteLine__c quoteLine = TestUtils.obterPrimeiraQuoteLineEncontrada();
        quoteLine.IdVindiItemAssinatura__c = '123456';
        quoteLine.DocEntry__c = '123123';
        quoteLine.TransNum__c = '98764';
        update quoteLine;

        Resgate_de_Credito__c resgateDeCredito = [SELECT Id, QuoteLine__c FROM Resgate_de_Credito__c LIMIT 1];
        resgateDeCredito.QuoteLine__c = quoteLine.Id;
        update resgateDeCredito;

        Map<String, List<AbatimentoFaturasIntegracaoSAPUseCase.DetalhesAbatimentoDTO>> productIdDetalhesAbatimentoMap = new Map<String, List<AbatimentoFaturasIntegracaoSAPUseCase.DetalhesAbatimentoDTO>>();

        AbatimentoFaturasIntegracaoSAPUseCase.DetalhesAbatimentoDTO detalhes = new AbatimentoFaturasIntegracaoSAPUseCase.DetalhesAbatimentoDTO();
                                                                    detalhes.idFatura = '1319106';
                                                                    detalhes.idProductItem = quoteLine.IdVindiItemAssinatura__c;
                                                                    detalhes.ciclo = 1;
                                                                    detalhes.abatimentoTotal = true;
                                                                    detalhes.valorAbatido = 300;

        productIdDetalhesAbatimentoMap.put(quoteLine.IdVindiItemAssinatura__c, new List<AbatimentoFaturasIntegracaoSAPUseCase.DetalhesAbatimentoDTO>{detalhes});

        AbatimentoFaturasIntegracaoSAPUseCase.AbatimentoFaturasDTO abatimentoFaturasDTO = new AbatimentoFaturasIntegracaoSAPUseCase.AbatimentoFaturasDTO();
        abatimentoFaturasDTO.resgateId = resgate.Id;
        abatimentoFaturasDTO.cartaCredito = carta;
        abatimentoFaturasDTO.productIdDetalhesAbatimentoMap = productIdDetalhesAbatimentoMap;

        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();

        StaticResourceCalloutMock mockLogin = new StaticResourceCalloutMock();
        mockLogin.setStaticResource('LoginSapSucesso');
        multiStaticMock.addRequestMock('https://hana.clubemontreal.com.br:50000/b1s/v1/Login', mockLogin);

        StaticResourceCalloutMock mockParcelinhas = new StaticResourceCalloutMock();
        mockParcelinhas.setStaticResource('GetParcelinhasSAPResource');
        multiStaticMock.addRequestMock('callout:SAP/SQLQueries(\'sqlParcelas\')/List?docEntry=123123', mockParcelinhas);

        StaticResourceCalloutMock mockReconciliacao = new StaticResourceCalloutMock();
        mockReconciliacao.setStaticResource('PostReconciliacaoSAPResource');
        multiStaticMock.addRequestMock('callout:SAP/InternalReconciliations', mockReconciliacao);

        Test.setMock(HttpCalloutMock.class, multiStaticMock);

        Test.startTest();
            Id jobId = System.enqueueJob(new AbatimentoFaturasIntegracaoSAPUseCase.IntegrarAbatimentoQueueable(abatimentoFaturasDTO));
            new AbatimentoFaturasIntegracaoSAPUseCase().enfileirarIntegracao(abatimentoFaturasDTO);
        Test.stopTest();

        System.assertNotEquals(null, jobId);

    }
}