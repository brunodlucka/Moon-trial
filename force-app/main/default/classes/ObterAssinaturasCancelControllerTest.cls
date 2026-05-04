/**
 * Classe de teste responsável por cobrir o código da classe ObterAssinaturasCancelamentoController.
 * Autor: Leonardo Barão
 * Data: 14/09/2023
 */
@isTest
public class ObterAssinaturasCancelControllerTest {

    @TestSetup
    static void makeData() {
        Account conta = TestUtils.criarConta(true);
        Contact contato = TestUtils.criarContato(conta, true);

        Product2 produto = TestUtils.criarProdutoBasicoDuplo();
        produto.Valor_Maximo__c = 9999;
        produto.Valor_Minimo__c = 0;
        insert produto;

        Pricebook2 pricebook = TestUtils.criarPriceBookVazio();
        insert pricebook;
        
        SBQQ__Quote__c quote = TestUtils.criarCotacaoSemOpp(conta, OpportunityPickListsValues.CARTAO_CREDITO, true);
        
        PricebookEntry entradaTabelaPreco2 = TestUtils.criarPricebookEntry(Test.getStandardPricebookId(), produto, 200);
        insert entradaTabelaPreco2;

        SBQQ__QuoteLine__c linha = TestUtils.criarLinhaDeCotacao(quote, produto, entradaTabelaPreco2, 7);
        insert linha;

        Contrato_Pai__c contratoPai = TestUtils.criarContratoPai(conta, true);
        Contract contratoFilho = TestUtils.criarContratoFilho(true, conta, contratoPai, pricebook.Id);
        
        SBQQ__Subscription__c assinatura = TestUtils.criarAssinatura(true, conta, produto, contratoFilho, linha);
<<<<<<< HEAD
=======

        SBQQ__Subscription__c assinaturaBonificada = TestUtils.criarAssinatura(false, conta, produto, contratoFilho, linha);
        assinaturaBonificada.AssinaturaBonificada__c = true;
        insert assinaturaBonificada;
>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65
    }

    @isTest
    public static void deveExecutarControllerComRetornoSucessoTest() {
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        SBQQ__Subscription__c assinatura = TestUtils.obterPrimeiraAssinaturaEncontrada();

        Test.startTest();
        List<ObterAssinaturasCancelamentoController.FlowInputs> inputs = new List<ObterAssinaturasCancelamentoController.FlowInputs>();
        ObterAssinaturasCancelamentoController.FlowInputs input = new ObterAssinaturasCancelamentoController.FlowInputs();
        input.accountId = conta.Id;
        inputs.add(input);
        List<ObterAssinaturasCancelamentoController.FlowOutputs> output = ObterAssinaturasCancelamentoController.executar(inputs);
        Test.stopTest();

        Assert.isNotNull(output);
        Assert.isTrue(output.size() == 1);
        Assert.isNotNull(output[0].assinaturas);
        Assert.isTrue(output[0].assinaturas.size() == 1);
        Assert.isTrue(output[0].assinaturas[0].Id == assinatura.Id);
        Assert.isTrue(output[0].qtdAssinaturasAtivas == 1);
    }

    @isTest
    public static void deveExecutarControllerComRetornoFalhaTest() {
        Test.startTest();
        List<ObterAssinaturasCancelamentoController.FlowInputs> inputs = new List<ObterAssinaturasCancelamentoController.FlowInputs>();
        ObterAssinaturasCancelamentoController.FlowInputs input = new ObterAssinaturasCancelamentoController.FlowInputs();
        inputs.add(input);
        List<ObterAssinaturasCancelamentoController.FlowOutputs> output = ObterAssinaturasCancelamentoController.executar(inputs);
        Test.stopTest();

        Assert.isNotNull(output);
        Assert.isTrue(output.size() == 1);
        Assert.isNull(output[0].assinaturas);
        Assert.isNull(output[0].qtdAssinaturasAtivas);
    }
}