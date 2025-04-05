@isTest
public class CalculadoraUpgradeAssinaturaUseCaseTest {
    @testSetup
    public static void criarDadosTesteConsulta() {
        Account conta = TestUtils.criarConta(true);
        Contact contato = TestUtils.criarContato(conta, true);
        Opportunity opp = TestUtils.criarOportunidade(conta, OpportunityPickListsValues.CARTAO_CREDITO, true);
        SBQQ__Quote__c quote = TestUtils.criarCotacao(opp, OpportunityPickListsValues.CARTAO_CREDITO, QuotePickListsValues.UPGRADE, true);
        
        Contrato_Pai__c contratoPai = TestUtils.criarContratoPai(conta, true);
        Id bookPadraoId = Test.getStandardPricebookId();
        Contract contratoFilho = TestUtils.criarContratoFilho(true, conta, contratoPai, bookPadraoId);
        Product2 produto = TestUtils.criarProdutoBasicoDuplo();
        insert produto;
        PricebookEntry pricebookEntry = TestUtils.criarPricebookEntry(bookPadraoId, produto, 400);
        insert pricebookEntry;
        
        SBQQ__QuoteLine__c linhaBasico = TestUtils.criarLinhaDeCotacao(quote, produto, pricebookEntry, 7);
        linhaBasico.IdVindiItemAssinatura__c = '799523';
        linhaBasico.SBQQ__DefaultSubscriptionTerm__c = 12;
        insert linhaBasico;
        
        SBQQ__Subscription__c assinatura = TestUtils.criarAssinatura(false, conta, produto, contratoFilho, linhaBasico);
        assinatura.SBQQ__OriginalQuoteLine__c = linhaBasico.Id;
        insert assinatura;

        Entitlement direito = TestUtils.criarDireito(true, conta);
        Administracao_de_Assuntos__c assunto = TestUtils.criarAssunto(true, direito);
        Case caso = TestUtils.criarCaso(true, conta, contato, assunto);
        
        Carta_de_Credito__c carta = TestUtils.criarCartaDeCredito(caso, 400);
        insert carta;

        ItemDeManutencaoFactory factoryItem = new ItemDeManutencaoFactory(assinatura, caso);
        Item_de_manutencao__c imVp1 = factoryItem.definirItemValoresPagos(500, 1, 10, 200);
        imVp1.CartaDeCredito__c = carta.Id;
        insert imVp1;
        Item_de_manutencao__c imVp2 = factoryItem.definirItemValoresPagos(1000, 2, 9, 200);
        imVp2.CartaDeCredito__c = carta.Id;
        insert imVp2;
        
		Request_Parameters__c request = new Request_Parameters__c();
        request.Name = 'ConsultaFaturaVindi';
        request.Endpoint__c = '/bills';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'GET';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'Vindi';
        insert request;

        Empresa__c empresa = new Empresa__c();
        empresa.Name = 'PercentualMultaNaoCompensatoria';
        empresa.Valor__c = '0.3';
        insert empresa;            
    }

    @isTest
    public static void calcularTest() {

        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('GetBillsResource');
        Test.setMock(HttpCalloutMock.class, mock);

        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        SBQQ__Subscription__c assinatura = TestUtils.obterPrimeiraAssinaturaEncontrada();
        Product2 produto = [SELECT Id, Name, IdVindi__c FROM Product2 LIMIT 1];

        Test.startTest();
        CalculadoraUpgradeAssinaturaUseCase calculadoraUpgradeUseCase = new CalculadoraUpgradeAssinaturaUseCase(assinatura, 5, 12, 3, 300);
        CalculadoraValoresAssinaturaUseCase.Resultado resultado = calculadoraUpgradeUseCase.calcular();
        Test.stopTest();

        System.assert(resultado.novoValorTotal > 0);
    }
}