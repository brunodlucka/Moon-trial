@isTest
public class ExtratoDiariasPdfControllerTest {

    @TestSetup
    public static void criarDadosTesteConsulta() {
        TriggerFlow__c triggerFlow = new TriggerFlow__c();
        triggerFlow.Assinatura_Flow__c = true;
        triggerFlow.Contrato_Flow__c = false;
        insert triggerFlow;

        Account conta = TestUtils.criarConta(true);
        Contact contato = TestUtils.criarContato(conta, true);

        Opportunity opp = TestUtils.criarOportunidade(conta, OpportunityPickListsValues.CARTAO_CREDITO, true);
        SBQQ__Quote__c quote = TestUtils.criarCotacao(opp, OpportunityPickListsValues.CARTAO_CREDITO, QuotePickListsValues.ADESAO, true);

        Product2 basico = TestUtils.criarProdutoBasicoDuplo();
        insert basico;

        PricebookEntry bookBasico = TestUtils.criarPricebookEntry(Test.getStandardPricebookId(), basico, 300.90);
        insert bookBasico;

        SBQQ__QuoteLine__c linhaBasico = TestUtils.criarLinhaDeCotacao(quote, basico, bookBasico, 7);
        insert linhaBasico;

        Contrato_Pai__c contratoPai = TestUtils.criarContratoPai(conta, false);
        contratoPai.Isento_Taxa_Adesao__c = true;
        insert contratoPai;

        Contract contratoFilho = TestUtils.criarContratoFilho(true, conta, contratoPai, Test.getStandardPricebookId(), quote.Id, opp.Id);

        SBQQ__Subscription__c assBasico = TestUtils.criarAssinatura(true, conta, basico, contratoFilho, linhaBasico);
    }

    @isTest
    public static void gerarExtratoDaContaTest() {
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        List<Asset> assets = [SELECT Id,
                                    Name,
                                    CreatedDate,
                                    Data_Validade_Fim__c,
                                    Status,
                                    Utilizacao__c,
                                    Data_de_Utilizacao__c,
                                    AccountId,
                                    SBQQ__CurrentSubscription__r.Name,
                                    Account.Name,
                                    Account.Numero_do_Documento_2__c 
                                FROM Asset];

        PageReference pageRef = Page.ExtratoDiariasPdf;
        pageRef.setRedirect(true);
        pageRef.getParameters().put('recordsIds', JSON.serialize(new List<Id>{conta.Id}));
        pageRef.getParameters().put('dataInicio', String.valueOf(Date.today().addYears(-1)));
        pageRef.getParameters().put('dataFim', String.valueOf(Date.today().addYears(1)));
        pageRef.getParameters().put('tipoOperacao', ExtratoDiariasPdfController.DIARIAS_DA_CONTA);
        Test.setCurrentPage(pageRef);

        ExtratoDiariasPdfController controller = new ExtratoDiariasPdfController();
        System.assertEquals(assets.size(), controller.assets.size());
        System.assertEquals(assets[0].Account.Name, controller.nome);
        System.assertEquals(assets[0].Account.Numero_do_Documento_2__c, controller.cpf);
        System.assertEquals(Datetime.now().format(), controller.hoje);
        System.assertEquals(Date.today().addYears(-1).format() + ' a ' + Date.today().addYears(1).format(), controller.periodo);
        System.assertEquals(true, controller.renderizar);
    }

    @isTest
    public static void gerarExtratoDaAssinaturaTest() {
        SBQQ__Subscription__c assinatura = TestUtils.obterPrimeiraAssinaturaEncontrada();
        List<Asset> assets = [SELECT Id,
                                    Name,
                                    CreatedDate,
                                    Data_Validade_Fim__c,
                                    Status,
                                    Utilizacao__c,
                                    Data_de_Utilizacao__c,
                                    AccountId,
                                    SBQQ__CurrentSubscription__r.Name,
                                    Account.Name,
                                    Account.Numero_do_Documento_2__c 
                                FROM Asset WHERE SBQQ__CurrentSubscription__c =: assinatura.Id];

        PageReference pageRef = Page.ExtratoDiariasPdf;
        pageRef.setRedirect(true);
        pageRef.getParameters().put('recordsIds', JSON.serialize(new List<Id>{assinatura.Id}));
        pageRef.getParameters().put('dataInicio', String.valueOf(Date.today().addYears(-1)));
        pageRef.getParameters().put('dataFim', String.valueOf(Date.today().addYears(1)));
        pageRef.getParameters().put('tipoOperacao', ExtratoDiariasPdfController.ASSINATURA);
        Test.setCurrentPage(pageRef);

        ExtratoDiariasPdfController controller = new ExtratoDiariasPdfController();
        System.assertEquals(assets.size(), controller.assets.size());
        System.assertEquals(assets[0].Account.Name, controller.nome);
        System.assertEquals(assets[0].Account.Numero_do_Documento_2__c, controller.cpf);
        System.assertEquals(Datetime.now().format(), controller.hoje);
        System.assertEquals(Date.today().addYears(-1).format() + ' a ' + Date.today().addYears(1).format(), controller.periodo);
        System.assertEquals(true, controller.renderizar);
    }

    @isTest
    public static void gerarExtratoDeTodasAssinaturasAtivasDaContaTest() {
        List<Id> subsIds = new List<Id>();
        SBQQ__Subscription__c assinatura = TestUtils.obterPrimeiraAssinaturaEncontrada();
        subsIds.add(assinatura.Id);

<<<<<<< HEAD
        Product2 completo = TestUtils.criarProdutoCompletoDuplo();
        insert completo;

        PricebookEntry bookCompleto = TestUtils.criarPricebookEntry(Test.getStandardPricebookId(), completo, 500.90);
        insert bookCompleto;

        Opportunity opp = TestUtils.criarOportunidade(conta, OpportunityPickListsValues.CARTAO_CREDITO, false);
        SBQQ__Quote__c quote = TestUtils.criarCotacao(opp, OpportunityPickListsValues.CARTAO_CREDITO, QuotePickListsValues.ADESAO, true);

        SBQQ__QuoteLine__c linhaCompleto = TestUtils.criarLinhaDeCotacao(quote, completo, bookCompleto, 15);
        insert linhaCompleto;

        Contrato_Pai__c contratoPai = TestUtils.criarContratoPai(conta, false);
        contratoPai.Isento_Taxa_Adesao__c = true;
        insert contratoPai;

        Contract contratoFilho = TestUtils.criarContratoFilho(true, conta, contratoPai, Test.getStandardPricebookId(), quote.Id, opp.Id);

        assinatura = TestUtils.criarAssinatura(true, conta, completo, contratoFilho, linhaCompleto);
        subsIds.add(assinatura.Id);

=======
>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65
        List<Asset> assets = [SELECT Id,
                                    Name,
                                    CreatedDate,
                                    Data_Validade_Fim__c,
                                    Status,
                                    Utilizacao__c,
                                    Data_de_Utilizacao__c,
                                    AccountId,
                                    SBQQ__CurrentSubscription__r.Name,
                                    Account.Name,
                                    Account.Numero_do_Documento_2__c 
                                FROM Asset WHERE SBQQ__CurrentSubscription__c IN: subsIds];

        PageReference pageRef = Page.ExtratoDiariasPdf;
        pageRef.setRedirect(true);
        pageRef.getParameters().put('recordsIds', JSON.serialize(subsIds));
        pageRef.getParameters().put('tipoOperacao', ExtratoDiariasPdfController.ASSINATURAS_ATIVAS);
        Test.setCurrentPage(pageRef);

        ExtratoDiariasPdfController controller = new ExtratoDiariasPdfController();
        System.assertEquals(assets.size(), controller.assets.size());
        System.assertEquals(assets[0].Account.Name, controller.nome);
        System.assertEquals(assets[0].Account.Numero_do_Documento_2__c, controller.cpf);
        System.assertEquals(Datetime.now().format(), controller.hoje);
        System.assertEquals('-', controller.periodo);
        System.assertEquals(true, controller.renderizar);
    }
}