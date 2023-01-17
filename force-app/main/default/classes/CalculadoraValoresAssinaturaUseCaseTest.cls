@isTest
public class CalculadoraValoresAssinaturaUseCaseTest extends CalculadoraValoresAssinaturaUseCase {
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
}