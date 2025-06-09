@isTest
public class CancelamentoVoluntarioUseCaseTest {

    @TestSetup
    static void makeData() {
        Account acc = TestUtils.criarConta(true);
        Contact c = TestUtils.criarContato(acc, true);
        SBQQ__Quote__c quote = TestUtils.criarCotacaoSemOpp(acc, OpportunityPickListsValues.DEBITO_CONTA, true);

        Contrato_Pai__c pai = TestUtils.criarContratoPai(acc, true);
        Contract filho = TestUtils.criarContratoFilho(false, acc, pai, Test.getStandardPricebookId());
        filho.ID_Assinatura_SAP__c = '999999';
        filho.SBQQ__Quote__c = quote.id;
        insert filho;
		
        Product2 prod = TestUtils.criarProdutoBasicoDuplo();
        insert prod;
        PricebookEntry pbe = TestUtils.criarPricebookEntry(Test.getStandardPricebookId(), prod, 200);
        insert pbe;
        
        Product2 prod3 = TestUtils.criarProdutoMulta();
        insert prod3;
        PricebookEntry pbe3 = TestUtils.criarPricebookEntry(Test.getStandardPricebookId(), prod3, 200);
        insert pbe3;
        
        SBQQ__QuoteLine__c quoteLine = TestUtils.criarLinhaDeCotacao(quote, prod, pbe, 4);
		quoteLine.IdVindiItemAssinatura__c = '844033';
        insert quoteLine;
        
        SBQQ__Subscription__c sub = TestUtils.criarAssinatura(false, acc, prod, filho, quoteLine);
        sub.DiariasUtilizadas__c = 1;
        insert sub;

        Entitlement direito = TestUtils.criarDireito(true, acc);
        Administracao_de_Assuntos__c assunto = TestUtils.criarAssunto(true, direito);
        Case caso = TestUtils.criarCaso(true, acc, c, assunto);    
    }

    @isTest
    public static void deveCancelarAssinaturaComSaldoFinalPositivoTest() {
        Account acc = TestUtils.obterPrimeiraContaEncontrada();
        acc.Type = AccountPickListsValues.CLIENTE;
        update acc;

        List<CancelamentoAssinaturasAbstract.ParametrosProcesso> parametros = new List<CancelamentoAssinaturasAbstract.ParametrosProcesso>();
        CancelamentoAssinaturasAbstract.ParametrosProcesso parametro = new CancelamentoAssinaturasAbstract.ParametrosProcesso();
        parametro.subscriptionId = TestUtils.obterPrimeiraAssinaturaEncontrada().Id;
        parametro.multaNaoCompensatoria = 1;
        parametro.valorPago = 1;
        parametro.motivoCancelamento = 'Desconhece a aquisição';
        parametro.saldoFinal = 1;
        parametro.debitosPendentes = 0;
        parametro.cicloAtual = 1;
        parametro.ciclosTotais = 12;
        parametros.add(parametro);
        
        Case casoCancelamento = TestUtils.obterPrimeiroCasoEncontrado();
        Log log = new Log();

        Test.startTest();
        new CancelamentoVoluntarioUseCase(parametros, casoCancelamento, acc.Id, log).iniciar();
        Test.stopTest();

        Account contaPosCancelamento = [SELECT Id, Type FROM Account LIMIT 1];
        Contrato_Pai__c contratoPaiPosCancelamento = [SELECT Id, Status__c FROM Contrato_Pai__c];
        SBQQ__Subscription__c assinaturaPosCancelamento = [SELECT Id, Status__c FROM SBQQ__Subscription__c LIMIT 1];
        Carta_de_credito__c cartaDeCreditoGerada = [SELECT Id FROM Carta_de_credito__c LIMIT 1];

        System.assertEquals('Ex-Cliente', contaPosCancelamento.Type, 'O cliente deve ser do tipo ex-cliente');
        System.assertEquals('Cancelado', contratoPaiPosCancelamento.Status__c, 'O contrato pai deve estar cancelado');
        System.assertEquals('Cancelamento voluntário crédito', assinaturaPosCancelamento.Status__c, 'A assinatura deve estar cancelada voluntarimente a crédito');
        System.assert(cartaDeCreditoGerada != null, 'Uma carta de crédito deve ter sido gerada');
    }

    @isTest
    public static void deveCancelarAssinaturaComSaldoFinalNegativoTest() {
        Account acc = TestUtils.obterPrimeiraContaEncontrada();
        acc.Type = AccountPickListsValues.CLIENTE;
        update acc;

        List<CancelamentoAssinaturasAbstract.ParametrosProcesso> parametros = new List<CancelamentoAssinaturasAbstract.ParametrosProcesso>();
        CancelamentoAssinaturasAbstract.ParametrosProcesso parametro = new CancelamentoAssinaturasAbstract.ParametrosProcesso();
        parametro.subscriptionId = TestUtils.obterPrimeiraAssinaturaEncontrada().Id;
        parametro.multaNaoCompensatoria = 1;
        parametro.valorPago = 1;
        parametro.motivoCancelamento = 'Desconhece a aquisição';
        parametro.saldoFinal = -1;
        parametro.debitosPendentes = 0;
        parametro.cicloAtual = 1;
        parametro.ciclosTotais = 12;
        parametros.add(parametro);

        Case casoCancelamento = TestUtils.obterPrimeiroCasoEncontrado();
        Log log = new Log();

        Test.startTest();
        new CancelamentoVoluntarioUseCase(parametros, casoCancelamento, acc.Id, log).iniciar();
        Test.stopTest();

        Account contaPosCancelamento = [SELECT Id, Type FROM Account LIMIT 1];
        Contrato_Pai__c contratoPaiPosCancelamento = [SELECT Id, Status__c FROM Contrato_Pai__c];
        SBQQ__Subscription__c assinaturaPosCancelamento = [SELECT Id, Status__c FROM SBQQ__Subscription__c LIMIT 1];
        Case casoPosCancelamento = [SELECT Id, Id_Fatura_Vindi__c FROM Case WHERE Id =: casoCancelamento.Id];

        System.assertEquals('Ex-Cliente', contaPosCancelamento.Type, 'O cliente deve ser do tipo ex-cliente');
        System.assertEquals('Cancelado', contratoPaiPosCancelamento.Status__c, 'O contrato pai deve estar cancelado');
        System.assertEquals('Cancelamento voluntário débito', assinaturaPosCancelamento.Status__c, 'A assinatura deve estar cancelada voluntarimente a débito');
    }

    @isTest
    public static void deveRealizarUmCancelamentoVoluntarioParcialTest() {
        Account acc = TestUtils.obterPrimeiraContaEncontrada();
        acc.Type = AccountPickListsValues.CLIENTE;
        update acc;

        SBQQ__Subscription__c sub1 = TestUtils.obterPrimeiraAssinaturaEncontrada();
        
        SBQQ__Subscription__c sub2 = sub1;
        sub2.Id = null;
        insert sub2;

        List<CancelamentoAssinaturasAbstract.ParametrosProcesso> parametros = new List<CancelamentoAssinaturasAbstract.ParametrosProcesso>();
        CancelamentoAssinaturasAbstract.ParametrosProcesso parametro = new CancelamentoAssinaturasAbstract.ParametrosProcesso();
        parametro.subscriptionId = sub1.Id;
        parametro.multaNaoCompensatoria = 1;
        parametro.valorPago = 1;
        parametro.motivoCancelamento = 'Desconhece a aquisição';
        parametro.saldoFinal = -1;
        parametro.debitosPendentes = 0;
        parametro.cicloAtual = 1;
        parametro.ciclosTotais = 12;
        parametros.add(parametro);

        Case casoCancelamento = TestUtils.obterPrimeiroCasoEncontrado();
        Log log = new Log();

        Test.startTest();
        new CancelamentoVoluntarioUseCase(parametros, casoCancelamento, acc.Id, log).iniciar();
        Test.stopTest();

        Account contaPosCancelamento = [SELECT Id, Type FROM Account LIMIT 1];
        SBQQ__Subscription__c assinaturaPosCancelamento = [SELECT Id, Status__c FROM SBQQ__Subscription__c WHERE Id =: sub1.Id];
        Case casoPosCancelamento = [SELECT Id, Id_Fatura_Vindi__c FROM Case WHERE Id =: casoCancelamento.Id];

        System.assertEquals('Cliente', contaPosCancelamento.Type, 'O cliente deve ser do tipo Cliente, pois foi realizado um cancelamento parcial');
        System.assertEquals('Cancelamento voluntário débito', assinaturaPosCancelamento.Status__c, 'A assinatura deve estar cancelada voluntarimente a débito');
    }
}