@isTest
public class DataProvavelCobrancaTest {

    private static String labelBancoItau = 'itau';
    private static String labelBancoDoBrasil = 'banco_do_brasil';
    private static String labelBancoBradesco = 'bradesco';
    private static String labelBancoSantander = 'santander';
    private static String labelBancoCaixa = 'caixa';
    private static String labelBancoDeBrasilia = 'banco_de_brasilia';

    public DataProvavelCobrancaTest() {

    }

    @TestSetup
    static void makeData(){

        Account conta = TestUtils.criarConta(true);

        conta.Id_Assinatura_Vindi__c = '193234132';

        update conta;

        Contrato_Pai__c contratoPai = TestUtils.criarContratoPai(conta, false);
        contratoPai.Forma_Pagamento__c = 'Débito em Conta';

        contratoPai.Dia_Vencimento__c = '1';

        insert contratoPai;

        AtualizarDiaVencimentoVindiUseCaseTest.insertConfiguracaoSlaProcessamentoBancario();
    }

    @IsTest
    static void deveCalcularCorretamenteDataProvavelParaBancoItau(){

        DiasDebitoAdd__c configuracaoBancaria = getConfiguracaoConfiguracaoSlaBancaria();

        Date dataProvavelDebitoEsperado = Date.newInstance(Date.today().year(), Date.today().month(), (Integer)configuracaoBancaria.Itau__c + 1);

        Test.startTest();
            Contrato_Pai__c contratoPai = getContratoPaiParaTeste(labelBancoItau);
        Test.stopTest();

        Assert.AreEqual(labelBancoItau, contratoPai.Banco__c, 'Esperado ' + labelBancoItau + ' em vez de ' + contratoPai.Banco__c);
        Assert.areEqual(dataProvavelDebitoEsperado, contratoPai.DataDoProvavelVencimento__c);
        
    }
    
    @IsTest
    static void deveCalcularCorretamenteDataProvavelParaBancoDoBrasil(){

        DiasDebitoAdd__c configuracaoBancaria = getConfiguracaoConfiguracaoSlaBancaria();
        
        Date dataProvavelDebitoEsperado = Date.newInstance(Date.today().year(), Date.today().month(), (Integer)configuracaoBancaria.BancoDoBrasil__c + 1);

        Test.startTest();
            Contrato_Pai__c contratoPai = getContratoPaiParaTeste(labelBancoDoBrasil);
        Test.stopTest();

        Assert.AreEqual(labelBancoDoBrasil, contratoPai.Banco__c, 'Esperado ' + labelBancoDoBrasil + ' em vez de ' + contratoPai.Banco__c);
        Assert.areEqual(dataProvavelDebitoEsperado, contratoPai.DataDoProvavelVencimento__c);
        
    }

    @IsTest
    static void deveCalcularCorretamenteDataProvavelParaBradesco(){

        DiasDebitoAdd__c configuracaoBancaria = getConfiguracaoConfiguracaoSlaBancaria();

        Date dataProvavelDebitoEsperado = Date.newInstance(Date.today().year(), Date.today().month(), (Integer)configuracaoBancaria.Bradesco__c + 1);

        Test.startTest();
            Contrato_Pai__c contratoPai = getContratoPaiParaTeste(labelBancoBradesco);
        Test.stopTest();

        Assert.AreEqual(labelBancoBradesco, contratoPai.Banco__c, 'Esperado ' + labelBancoBradesco + ' em vez de ' + contratoPai.Banco__c);
        Assert.areEqual(dataProvavelDebitoEsperado, contratoPai.DataDoProvavelVencimento__c);
        
    }

    @IsTest
    static void deveCalcularCorretamenteDataProvavelParaSantander(){

        DiasDebitoAdd__c configuracaoBancaria = getConfiguracaoConfiguracaoSlaBancaria();
        
        Date dataProvavelDebitoEsperado = Date.newInstance(Date.today().year(), Date.today().month(), (Integer)configuracaoBancaria.Santander__c + 1);

        Test.startTest();
            Contrato_Pai__c contratoPai = getContratoPaiParaTeste(labelBancoSantander);
        Test.stopTest();

        Assert.AreEqual(labelBancoSantander, contratoPai.Banco__c, 'Esperado ' + labelBancoSantander + ' em vez de ' + contratoPai.Banco__c);
        Assert.areEqual(dataProvavelDebitoEsperado, contratoPai.DataDoProvavelVencimento__c);
        
    }

    @IsTest
    static void deveCalcularCorretamenteDataProvavelParaCaixa(){

        DiasDebitoAdd__c configuracaoBancaria = getConfiguracaoConfiguracaoSlaBancaria();

        Date dataProvavelDebitoEsperado = Date.newInstance(Date.today().year(), Date.today().month(), (Integer)configuracaoBancaria.Caixa__c + 1);

        Test.startTest();
            Contrato_Pai__c contratoPai = getContratoPaiParaTeste(labelBancoCaixa);
        Test.stopTest();

        Assert.AreEqual(labelBancoCaixa, contratoPai.Banco__c, 'Esperado ' + labelBancoCaixa + ' em vez de ' + contratoPai.Banco__c);
        Assert.areEqual(dataProvavelDebitoEsperado, contratoPai.DataDoProvavelVencimento__c);
        
    }

    @IsTest
    static void deveCalcularCorretamenteDataProvavelParaBancoDeBrasilia(){

        DiasDebitoAdd__c configuracaoBancaria = getConfiguracaoConfiguracaoSlaBancaria();

        Date dataProvavelDebitoEsperado = Date.newInstance(Date.today().year(), Date.today().month(), (Integer)configuracaoBancaria.BancoDeBrasilia__c + 1);

        Test.startTest();
            Contrato_Pai__c contratoPai = getContratoPaiParaTeste(labelBancoDeBrasilia);
        Test.stopTest();

        Assert.AreEqual(labelBancoDeBrasilia, contratoPai.Banco__c, 'Esperado ' + labelBancoDeBrasilia + ' em vez de ' + contratoPai.Banco__c);
        Assert.areEqual(dataProvavelDebitoEsperado, contratoPai.DataDoProvavelVencimento__c);
        
    }

    @IsTest
    static void deveCalcularCorretamenteDataProvavelParaBoleto(){
        

        Date dataProvavelDebitoEsperado = Date.newInstance(Date.today().year(), Date.today().month(), 4);

        Test.startTest();

        Contrato_Pai__c contratoPai = getContratoPaiParaTeste('Boleto', null);

        Test.stopTest();

        Assert.AreEqual('Boleto', contratoPai.Forma_Pagamento__c, 'Esperado Boleto em vez de ' + contratoPai.Forma_Pagamento__c);
        Assert.areEqual(dataProvavelDebitoEsperado, contratoPai.DataDoProvavelVencimento__c);
        
    }

    @IsTest
    static void deveManterDiaDaDataProvavelDeVencimentoIgualADiaDeCobrancaSeForCobrancaDeCartaoDeCredito(){
        
        Date dataProvavelDebitoEsperado = Date.newInstance(Date.today().year(), Date.today().month(), 1);

        Test.startTest();

        Contrato_Pai__c contratoPai = getContratoPaiParaTeste('Cartão de Crédito', null);

        Test.stopTest();

        Assert.AreEqual('Cartão de Crédito', contratoPai.Forma_Pagamento__c, 'Esperado Cartão de Crédito em vez de ' + contratoPai.Forma_Pagamento__c);
        Assert.areEqual(dataProvavelDebitoEsperado, contratoPai.DataDoProvavelVencimento__c);
        
    }

    private static DiasDebitoAdd__c getConfiguracaoConfiguracaoSlaBancaria() {

        List<DiasDebitoAdd__c> result = [SELECT Itau__c,
                                                BancoDoBrasil__c,
                                                Bradesco__c,
                                                BancoDeBrasilia__c,
                                                Santander__c,
                                                Caixa__c 
                                        FROM DiasDebitoAdd__c LIMIT 1];

        if(result.size() == 0) {
            Assert.fail('Deveria possuir uma configuracao padrão para SLA de Processamento Bancário');
        }
        return result.get(0);

    }

    private static Contrato_Pai__c getContratoPaiParaTeste(String formaPagamento, String banco) {
        Contrato_Pai__c contratoPai = TestUtils.obterPrimeiroContratoPaiEncontrado();
        contratoPai.Forma_Pagamento__c = formaPagamento;
        contratoPai.Banco__c = banco;

        update contratoPai;

        return TestUtils.obterPrimeiroContratoPaiEncontrado();
    }

    private static Contrato_Pai__c getContratoPaiParaTeste(String banco) {
       
        return getContratoPaiParaTeste('Débito em Conta', banco);
    }

}