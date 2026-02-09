@isTest
public class ExtratoFinanceiroControllerTest {

    @TestSetup
    static void makeData() {
        Account conta = TestUtils.criarConta(true);
        Contrato_Pai__c contratoPai = TestUtils.criarContratoPai(conta, true);
        TestUtils.criarAssunto('Extrato financeiro','AS-0048', 'Agência;Central de Reservas;Cobrança;Ouvidoria;Retenção;SAC',true);
    }

    @isTest
    public static void deveGerarPdfDoExtratoFinanceiroDaContaComSucessoTest() {
        Contrato_Pai__c contratoPai = TestUtils.obterPrimeiroContratoPaiEncontrado();

        Test.startTest();
        String retornoGerarExtrato = ExtratoFinanceiroController.gerarExtrato(contratoPai.Id, Date.today(), Date.today());
        Test.stopTest();

        Assert.isTrue(String.isNotEmpty(retornoGerarExtrato));
    }

    @isTest
    public static void deveOcorrerErroNaGeracaoDoPdfDoExtratoFinanceiroDaContaTest() {
        Contrato_Pai__c contratoPai = TestUtils.obterPrimeiroContratoPaiEncontrado();

        Test.startTest();
        String retornoGerarExtrato = ExtratoFinanceiroController.gerarExtrato(contratoPai.Id, Date.today(), null);
        Test.stopTest();

        Assert.isTrue(retornoGerarExtrato == 'excecao');
    }

    @isTest
    public static void deveEnviarEmailExtratoFinanceiroDaContaComSucessoTest() {
        Contrato_Pai__c contratoPai = TestUtils.obterPrimeiroContratoPaiEncontrado();

        Test.startTest();
        Boolean retornoEnvioEmail = ExtratoFinanceiroController.enviarEmail(contratoPai.Id, Date.today(), Date.today());
        Test.stopTest();

        Assert.isTrue(retornoEnvioEmail);
    }

    @isTest
    public static void deveOcorrerErroNoEnvioDoEmailExtratoFinanceiroDaContaTest() {
        Contrato_Pai__c contratoPai = TestUtils.obterPrimeiroContratoPaiEncontrado();

        Test.startTest();
        Boolean retornoEnvioEmail = ExtratoFinanceiroController.enviarEmail(contratoPai.Id, Date.today(), null);
        Test.stopTest();

        Assert.isFalse(retornoEnvioEmail);
    }
}