@isTest
public class CalculadoraValoresAssinaturaUseCaseTest extends CalculadoraValoresAssinaturaUseCase {
    public static final String FORMA_DE_PAGAMENTO = 'Cartão de Crédito';
    public static final Integer DIARIAS = 7;

    @TestSetup
    static void makeData(){
        Account conta = TestUtils.criarConta(true);
        
        Contrato_Pai__c contratoPai = TestUtils.criarContratoPai(conta, true);
        
        Id bookPadraoId = Test.getStandardPricebookId();
        
        Contract contratoFilho = TestUtils.criarContratoFilho(true, conta, contratoPai, bookPadraoId);
       
        Product2 produto = TestUtils.criarProdutoBasicoDuplo();
        insert produto;
       
        PricebookEntry pricebookEntry = TestUtils.criarPricebookEntry(bookPadraoId, produto, 200);
        insert pricebookEntry;
        
        Opportunity oportunidade = TestUtils.criarOportunidade(conta, FORMA_DE_PAGAMENTO, true);
        SBQQ__Quote__c cotacao = TestUtils.criarCotacaoComPricebookId(oportunidade, bookPadraoId, true);
        
        SBQQ__QuoteLine__c linhaCotacao = TestUtils.criarLinhaDeCotacao(cotacao, produto, pricebookEntry, DIARIAS);
        insert linhaCotacao;
        
        SBQQ__Subscription__c assinatura = TestUtils.criarAssinatura(true, conta, produto, contratoFilho);
        
        Empresa__c empresa = new Empresa__c();
        empresa.Name = 'PercentualMultaNaoCompensatoria';
        empresa.Valor__c = '0.3';
        insert empresa;
        
    }

    @isTest
    static void isentarMultaNaoCompensatoriaTest(){
        CalculadoraValoresAssinaturaUseCase handler = new CalculadoraValoresAssinaturaUseCase();
        Test.startTest();
        handler.isentarMultaNaoCompensatoria();
        Test.stopTest();
        System.assertEquals(true, handler.isentarMultaNaoCompensatoria);
    }
    @isTest
    static void isentarMultaPermanenciaMinimaTest(){
        CalculadoraValoresAssinaturaUseCase handler = new CalculadoraValoresAssinaturaUseCase();
        Test.startTest();
        handler.isentarMultaPermanenciaMinima();
        Test.stopTest();
        System.assertEquals(true, handler.isentarMultaPermanenciaMinima);
    }
    @isTest
    static void valorDiariaTest(){
        CalculadoraValoresAssinaturaUseCase handler = new CalculadoraValoresAssinaturaUseCase();
        handler.assinatura = TestUtils.obterPrimeiraAssinaturaEncontrada();
        Test.startTest();
        Decimal diariaTeste = handler.valorDiaria();
        Test.stopTest();
        System.assertEquals(handler.assinatura.SBQQ__ListPrice__c, diariaTeste);
    }
    @isTest
    static void valorDiariaMensalTest(){
        CalculadoraValoresAssinaturaUseCase handler = new CalculadoraValoresAssinaturaUseCase();
        handler.assinatura = TestUtils.obterPrimeiraAssinaturaEncontrada();
        Test.startTest();
        Decimal diariaTeste = handler.valorDiariaMensal();
        Test.stopTest();
        System.assertEquals(handler.assinatura.SBQQ__ListPrice__c/12, diariaTeste);
    }
    @isTest
    static void diariasContratadasTest(){
        CalculadoraValoresAssinaturaUseCase handler = new CalculadoraValoresAssinaturaUseCase();
        handler.assinatura = TestUtils.obterPrimeiraAssinaturaEncontrada();
        Test.startTest();
        Decimal diariasContratadasTeste = handler.diariasContratadas();
        Test.stopTest();
        System.assertEquals(handler.assinatura.SBQQ__Quantity__c, diariasContratadasTeste);
    }
    @isTest
    static void calcularCreditoTest(){
        CalculadoraValoresAssinaturaUseCase handler = new CalculadoraValoresAssinaturaUseCase();
        handler.assinatura = TestUtils.obterPrimeiraAssinaturaEncontrada();
        handler.resultado = new Resultado(12, 1);
        handler.diariasAlteradas = 3;
        Test.startTest();
        handler.calcularCredito();
        Test.stopTest();
        System.assertEquals(50.00, handler.resultado.credito);
    }
    @isTest
    static void calcularNovoValorTotalTest(){
        CalculadoraValoresAssinaturaUseCase handler = new CalculadoraValoresAssinaturaUseCase();
        handler.assinatura = TestUtils.obterPrimeiraAssinaturaEncontrada();
        handler.resultado = new Resultado(12, 1);
        handler.resultado.novaMensalidade = 50.00;
        Test.startTest();
        handler.calcularNovoValorTotal();
        Test.stopTest();
        System.assertEquals(550.00, handler.resultado.novoValorTotal);
    }
    @isTest
    static void calcularMultaNaoCompensatoriaTest(){
        CalculadoraValoresAssinaturaUseCase handler = new CalculadoraValoresAssinaturaUseCase();
        handler.assinatura = TestUtils.obterPrimeiraAssinaturaEncontrada();
        handler.resultado = new Resultado(12, 1);
        handler.diariasAlteradas = 1;
        Test.startTest();
        handler.calcularMultaNaoCompensatoria();
        Test.stopTest();
        System.assertEquals(60.00, handler.resultado.multaNaoCompensatoria);
    }
    @isTest
    static void calcularMultaDePermanenciaMinimaTest(){
        CalculadoraValoresAssinaturaUseCase handler = new CalculadoraValoresAssinaturaUseCase();
        handler.assinatura = TestUtils.obterPrimeiraAssinaturaEncontrada();
        handler.diariasAlteradas = 1;
        handler.resultado = new Resultado(12, 1);
        Test.startTest();
        handler.calcularMultaDePermanenciaMinima( handler.assinatura.Valor_do_desconto_por_diaria__c);
        Test.stopTest();
        System.assertEquals(0, handler.resultado.multaPermanenciaMinima);
    }

    @isTest
    static void atualizaCicloAtualETotalMigracaoTest() {
        CalculadoraValoresAssinaturaUseCase handler = new CalculadoraValoresAssinaturaUseCase();
        SBQQ__Subscription__c assinatura = TestUtils.obterPrimeiraAssinaturaEncontrada();

        SBQQ__QuoteLine__c linhaCotacao = TestUtils.obterPrimeiraQuoteLineEncontrada();
        linhaCotacao.Ciclos_totais_Legado__c = 12;
        linhaCotacao.Ciclos_passado_Legado__c = 6;
        linhaCotacao.Ciclos_criados_Vindi__c = 2;
        update linhaCotacao;

        assinatura.SBQQ__OriginalQuoteLine__c = linhaCotacao.Id;
        update assinatura;

        handler.assinatura = TestUtils.obterPrimeiraAssinaturaEncontrada();
        handler.resultado = new Resultado(12, 1);

        Test.startTest();
        handler.atualizaCicloAtualETotalMigracao(handler.assinatura, 2);
        Test.stopTest();

        System.assertEquals(12, handler.resultado.totalCiclos);
        System.assertEquals(6, handler.resultado.cicloAtual);
    }
}