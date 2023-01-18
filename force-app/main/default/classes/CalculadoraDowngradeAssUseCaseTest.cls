@isTest
public class CalculadoraDowngradeAssUseCaseTest {

    @testSetup
    public static void criarDadosTesteConsulta() {
        Account conta = TestUtils.criarConta(true);
        Opportunity opp = TestUtils.criarOportunidade(conta, OpportunityPickListsValues.CARTAO_CREDITO, true);
        SBQQ__Quote__c quote = TestUtils.criarCotacao(opp, OpportunityPickListsValues.CARTAO_CREDITO, QuotePickListsValues.DOWNGRADE, true);
        
        Contrato_Pai__c contratoPai = TestUtils.criarContratoPai(conta, true);

        Id bookPadraoId = Test.getStandardPricebookId();
        Contract contratoFilho = TestUtils.criarContratoFilho(true, conta, contratoPai, bookPadraoId);
        Product2 produto = TestUtils.criarProdutoBasicoDuplo();
        insert produto;
        
        PricebookEntry pricebookEntry = TestUtils.criarPricebookEntry(bookPadraoId, produto, 200);
        insert pricebookEntry;
        
        SBQQ__QuoteLine__c linhaBasico = TestUtils.criarLinhaDeCotacao(quote, produto, pricebookEntry, 7);
        linhaBasico.IdVindiItemAssinatura__c = '799523';
        insert linhaBasico;
        
        SBQQ__Subscription__c assinatura = TestUtils.criarAssinatura(true, conta, produto, contratoFilho, linhaBasico);
        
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
        CalculadoraDowngradeAssinaturaUseCase calculadoraDowngradeUseCase = new CalculadoraDowngradeAssinaturaUseCase(assinatura, 5, 12, 3, 300);
        CalculadoraValoresAssinaturaUseCase.Resultado resultado = calculadoraDowngradeUseCase.calcular();
        Test.stopTest();

        System.assertEquals(3, resultado.cicloAtual);
        System.assertEquals(12, resultado.totalCiclos);
        System.assertEquals(300.00, resultado.multaNaoCompensatoria.setScale(2));
        System.assertEquals(0, resultado.multaPermanenciaMinima);
        System.assertEquals(250.00, resultado.credito.setScale(2));
        System.assertEquals(166.67, resultado.mensalidadePlanoDowngrade.setScale(2));
        System.assertEquals(33.33, resultado.novaMensalidadePlanoAtual.setScale(2));
        System.assertEquals(205.56, resultado.novaMensalidade.setScale(2));
        System.assertEquals(1850.00, resultado.novoValorTotal.setScale(2));
        System.assertEquals(-378.70, resultado.saldoDevedor.setScale(2));   
    }
}