@isTest
public class AplicarDescontoAssinaturaVindiUCaseTest {

    @TestSetup
    static void makeData() {
        TriggerFlow__c tf = new TriggerFlow__c();
        tf.Assinatura_Flow__c = true;
        insert tf;
        
        Account conta = TestUtils.criarConta(true);
        
        Contact contato = TestUtils.criarContato(conta, true);
        
        Product2 produto = TestUtils.criarProdutoBasicoDuplo();
        insert produto;
        
        Pricebook2 pricebook = TestUtils.criarPriceBookVazio();
        insert pricebook;
        
        SBQQ__Quote__c quote = TestUtils.criarCotacaoSemOpp(conta, OpportunityPickListsValues.CARTAO_CREDITO, false);
        quote.SBQQ__Type__c = 'Renewal';
        insert quote;
        
        PricebookEntry entradaTabelaPreco2 = TestUtils.criarPricebookEntry(Test.getStandardPricebookId(), produto, 200);
        insert entradaTabelaPreco2;

        SBQQ__QuoteLine__c linha = TestUtils.criarLinhaDeCotacao(quote, produto, entradaTabelaPreco2, 7);
        linha.IdVindiItemAssinatura__c = '799523';
        insert linha;

        Contrato_Pai__c contratoPai = TestUtils.criarContratoPai(conta, true);
        Contract contratoFilho = TestUtils.criarContratoFilho(true, conta, contratoPai, pricebook.Id, quote.Id);
        
        SBQQ__Subscription__c assinatura = TestUtils.criarAssinatura(true, conta, produto, contratoFilho, linha);

        Entitlement direito = TestUtils.criarDireito(true, conta);
        Administracao_de_Assuntos__c assunto = TestUtils.criarAssunto(true, direito);

        Case caso = TestUtils.criarCaso(true, conta, contato, assunto);

        List<Request_Parameters__c> requests = new List<Request_Parameters__c>();

        Request_Parameters__c request = new Request_Parameters__c();
        request.name = 'AdicionarDescontoNaAssinaturaVindi';
        request.Endpoint__c = '/discounts';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'POST';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'Vindi';
        requests.add(request);

        insert requests;
    }

    @isTest
    public static void deveLancarAbatimentoNasMensalidadesFuturasENaMultaComSucessoTest() {
        mockCalloutServices();
        
        SBQQ__Subscription__c assinatura = TestUtils.obterPrimeiraAssinaturaEncontrada();
        Case caso = TestUtils.obterPrimeiroCasoEncontrado();
        Log log = new Log();

        ItemDeManutencaoFactory factoryItem = new ItemDeManutencaoFactory(assinatura, caso);

        Item_de_manutencao__c itemDeManutencaoMulta = factoryItem.definirItemDeMulta(11, 1600, 4);
        itemDeManutencaoMulta.IdVindi__c = '123123';
        insert itemDeManutencaoMulta;

        Item_de_manutencao__c itemDeManutencaoAbatimentoMensalidade = factoryItem.definirItemDeAbatimento(ItemDeManutencaoTipoDeRegistro.ABATIMENTO_MENSALIDADE, 11, 500, 45.45);
        insert itemDeManutencaoAbatimentoMensalidade;

        Item_de_manutencao__c itemDeManutencaoAbatimentoMulta = factoryItem.definirItemDeAbatimento(ItemDeManutencaoTipoDeRegistro.ABATIMENTO_MULTA, 11, 500, 45.45);
        insert itemDeManutencaoAbatimentoMulta;

        Test.startTest();
        AplicarDescontoAssinaturaVindiUseCase useCase = new AplicarDescontoAssinaturaVindiUseCase(assinatura, log, itemDeManutencaoMulta, itemDeManutencaoAbatimentoMensalidade, itemDeManutencaoAbatimentoMulta);
        useCase.executar();
        Test.stopTest();

        System.assertNotEquals(null, itemDeManutencaoAbatimentoMensalidade.IdVindi__c);
        System.assertNotEquals(null, itemDeManutencaoAbatimentoMulta.IdVindi__c);
    }

    private static void mockCalloutServices() {
        MultiHttpCalloutMock multiMock = new MultiHttpCalloutMock();

        StaticResourceCalloutMock mockDiscount = new StaticResourceCalloutMock();
        mockDiscount.setStaticResource('PostDiscountResource');
        mockDiscount.setStatusCode(201);
        multiMock.addRequestMock('callout:Vindi/discounts', mockDiscount);

        StaticResourceCalloutMock mockDiscount2 = new StaticResourceCalloutMock();
        mockDiscount2.setStaticResource('PostDiscountResource');
        mockDiscount2.setStatusCode(201);
        multiMock.addRequestMock('callout:Vindi/discounts', mockDiscount2);

        Test.setMock(HttpCalloutMock.class, multiMock);
    }
}