/**
 * @Author: Bruno Pereira
 * @Descrição: Trigger de Disparo das Oportunidades
 * @Data: 17/02/2022
 */
@isTest
public class AssinaturaParaRenovacaoControllerTest {
    public static final String ID_VINDI_FICTICIO = '172758';
    public static final String ID_VINDI_FICTICIO2 = '172755';
    public static final Integer RENEW_QUANTITY_7 = 7;
    public static final Double MULTA_NAO_COMPENSATORIA_FICTICIA = 12.0;
    public static final Double MULTA_PERMANENCIA_MINIMA_FICTICIA = 5.0;
    public static final Double CREDITO_FICTICIO = 80.0;
    public static final String ID_INEXISTENTE_PARA_FALHA = 'a1B04000000EGexEAG';

    @TestSetup
    public static void criarDados() {
        Account conta = TestUtils.criarConta(true);
        Contact contato = TestUtils.criarContato(conta, true);
        Contrato_Pai__c contratoPai = TestUtils.criarContratoPai(conta, true);
        Id bookPadraoId = Test.getStandardPricebookId();
        Contract contratoFilho = TestUtils.criarContratoFilho(false, conta, contratoPai, bookPadraoId);
        contratoFilho.SBQQ__PreserveBundleStructureUponRenewals__c = false;
        insert contratoFilho;

        Product2 produto = TestUtils.criarProdutoCompletoDuplo();
        produto.IdVindi__c = ID_VINDI_FICTICIO;
        insert produto;

        PricebookEntry pricebookEntry = TestUtils.criarPricebookEntry(bookPadraoId, produto, 200);
        insert pricebookEntry;

        SBQQ__Subscription__c assinaturaAtual = TestUtils.criarAssinatura(false, conta, produto, contratoFilho);
        assinaturaAtual.SBQQ__RenewalQuantity__c = RENEW_QUANTITY_7;
        insert assinaturaAtual;

        Entitlement direito = TestUtils.criarDireito(true, conta);
        Administracao_de_Assuntos__c assunto = TestUtils.criarAssunto(true, direito);
        Case caso = TestUtils.criarCaso(true, conta, contato, assunto);
    }

    @isTest
    public static void escolherAssinaturaAtualViaDowngrade_Sucesso_Test() {
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        Product2 produto2 = TestUtils.criarProdutoBasicoDuplo();
        produto2.IdVindi__c = ID_VINDI_FICTICIO2;
        insert produto2;
        Contract contratoFilho = TestUtils.obterPrimeiroContratoEncontrado();
        SBQQ__Subscription__c assinaturaNova = TestUtils.criarAssinatura(true, conta, produto2, contratoFilho);
        SBQQ__Subscription__c assinaturaAtual = obterAssinaturaComRenewQuantity();
        Case caso = TestUtils.obterPrimeiroCasoEncontrado();
        AssinaturaParaRenovacaoController.FlowInput input = new AssinaturaParaRenovacaoController.FlowInput();
        input.assinaturaParaRenovacao = OpportunityPickListsValues.ASSINATURA_RENOVACAO_ESCOLHIDA_ATUAL;
        input.idAssinaturaAtual = assinaturaAtual.Id;
        input.idAssinaturaNova = assinaturaNova.Id;
        input.idCaso = caso.Id;
        input.multaNaoCompensatoria = MULTA_NAO_COMPENSATORIA_FICTICIA;
        input.multaPermanenciaMinima = MULTA_PERMANENCIA_MINIMA_FICTICIA;
        input.credito = CREDITO_FICTICIO;
        List<AssinaturaParaRenovacaoController.FlowInput> listaInput = new List<AssinaturaParaRenovacaoController.FlowInput>();
        listaInput.add(input);

        Test.startTest();
        AssinaturaParaRenovacaoController.executarFlow(listaInput);
        Test.stopTest();

        SBQQ__Subscription__c assinaturaResultado = [SELECT ID, SBQQ__ProductSubscriptionType__c FROM SBQQ__Subscription__c WHERE Id =: assinaturaNova.Id];
        Case casoResultado = [SELECT Id, Assinatura_Gerada__c FROM Case WHERE Id =: caso.Id];
        System.AssertEquals(7.0, assinaturaAtual.SBQQ__RenewalQuantity__c);
        System.assertEquals(SubscriptionPickListsValues.ONETIME, assinaturaResultado.SBQQ__ProductSubscriptionType__c);
        System.assert(casoResultado.Assinatura_Gerada__c != null);
    }
/*
    @isTest
    public static void escolherAssinaturaAtualViaDowngrade_Falha_Test() {
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        Product2 produto2 = TestUtils.criarProdutoBasicoDuplo();
        produto2.IdVindi__c = ID_VINDI_FICTICIO2;
        insert produto2;
        Contract contratoFilho = TestUtils.obterPrimeiroContratoEncontrado();
        SBQQ__Subscription__c assinaturaNova = TestUtils.criarAssinatura(true, conta, produto2, contratoFilho);
        SBQQ__Subscription__c assinaturaAtual = obterAssinaturaComRenewQuantity();
        Case caso = TestUtils.obterPrimeiroCasoEncontrado();
        AssinaturaParaRenovacaoController.FlowInput input = new AssinaturaParaRenovacaoController.FlowInput();
        input.assinaturaParaRenovacao = OpportunityPickListsValues.ASSINATURA_RENOVACAO_ESCOLHIDA_ATUAL;
        input.idAssinaturaAtual = ID_INEXISTENTE_PARA_FALHA;
        input.idAssinaturaNova = assinaturaNova.Id;
        input.idCaso = caso.Id;
        input.multaNaoCompensatoria = MULTA_NAO_COMPENSATORIA_FICTICIA;
        input.multaPermanenciaMinima = MULTA_PERMANENCIA_MINIMA_FICTICIA;
        input.credito = CREDITO_FICTICIO;
        List<AssinaturaParaRenovacaoController.FlowInput> listaInput = new List<AssinaturaParaRenovacaoController.FlowInput>();
        listaInput.add(input);

        Test.startTest();
        AssinaturaParaRenovacaoController.executarFlow(listaInput);
        Test.stopTest();

        List<Log__c> logs = [SELECT ID FROM Log__c];
        System.assertEquals(1, logs.size());
    }*/

    @isTest
    public static void escolherAssinaturaUpgradeDowngradeViaDowngrade_Sucesso_Test() {
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        Product2 produto2 = TestUtils.criarProdutoBasicoDuplo();
        produto2.IdVindi__c = ID_VINDI_FICTICIO2;
        insert produto2;
        Contract contratoFilho = TestUtils.obterPrimeiroContratoEncontrado();
        SBQQ__Subscription__c assinaturaNova = TestUtils.criarAssinatura(true, conta, produto2, contratoFilho);
        SBQQ__Subscription__c assinaturaAtual = obterAssinaturaComRenewQuantity();
        Case caso = TestUtils.obterPrimeiroCasoEncontrado();
        AssinaturaParaRenovacaoController.FlowInput input = new AssinaturaParaRenovacaoController.FlowInput();
        input.assinaturaParaRenovacao = OpportunityPickListsValues.ASSINATURA_RENOVACAO_ESCOLHIDA_UPGRADE_DOWNGRADE;
        input.idAssinaturaAtual = assinaturaAtual.Id;
        input.idAssinaturaNova = assinaturaNova.Id;
        input.idCaso = caso.Id;
        input.multaNaoCompensatoria = MULTA_NAO_COMPENSATORIA_FICTICIA;
        input.multaPermanenciaMinima = MULTA_PERMANENCIA_MINIMA_FICTICIA;
        input.credito = CREDITO_FICTICIO;
        List<AssinaturaParaRenovacaoController.FlowInput> listaInput = new List<AssinaturaParaRenovacaoController.FlowInput>();
        listaInput.add(input);

        Test.startTest();
        AssinaturaParaRenovacaoController.executarFlow(listaInput);
        Test.stopTest();
       	
        SBQQ__Subscription__c assinaturaNovaResultado = [SELECT ID, SBQQ__RenewalQuantity__c FROM SBQQ__Subscription__c WHERE Id =: assinaturaNova.Id];
        SBQQ__Subscription__c assinaturaAtualResultado = [SELECT ID, SBQQ__RenewalQuantity__c FROM SBQQ__Subscription__c WHERE Id =: assinaturaAtual.Id];
        Case casoResultado = [SELECT Id, Assinatura_Gerada__c FROM Case WHERE Id =: caso.Id];

        System.AssertEquals(0, assinaturaAtualResultado.SBQQ__RenewalQuantity__c);
        System.assertEquals(7 , assinaturaNovaResultado.SBQQ__RenewalQuantity__c);
        System.assert(casoResultado.Assinatura_Gerada__c != null);
    }
/*
    @isTest
    public static void escolherAssinaturaUpgradeDowngradeViaDowngrade_Falha_Test() {
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        Product2 produto2 = TestUtils.criarProdutoBasicoDuplo();
        produto2.IdVindi__c = ID_VINDI_FICTICIO2;
        insert produto2;
        Contract contratoFilho = TestUtils.obterPrimeiroContratoEncontrado();
        SBQQ__Subscription__c assinaturaNova = TestUtils.criarAssinatura(true, conta, produto2, contratoFilho);
        SBQQ__Subscription__c assinaturaAtual = obterAssinaturaComRenewQuantity();
        Case caso = TestUtils.obterPrimeiroCasoEncontrado();
        AssinaturaParaRenovacaoController.FlowInput input = new AssinaturaParaRenovacaoController.FlowInput();
        input.assinaturaParaRenovacao = OpportunityPickListsValues.ASSINATURA_RENOVACAO_ESCOLHIDA_UPGRADE_DOWNGRADE;
        input.idAssinaturaAtual = null;
        input.idAssinaturaNova = null;
        input.idCaso = null;
        input.multaNaoCompensatoria = MULTA_NAO_COMPENSATORIA_FICTICIA;
        input.multaPermanenciaMinima = MULTA_PERMANENCIA_MINIMA_FICTICIA;
        input.credito = CREDITO_FICTICIO;
        List<AssinaturaParaRenovacaoController.FlowInput> listaInput = new List<AssinaturaParaRenovacaoController.FlowInput>();
        listaInput.add(input);

        Test.startTest();
        AssinaturaParaRenovacaoController.executarFlow(listaInput);
        Test.stopTest();

        List<Log__c> logs = [SELECT ID FROM Log__c];
        System.assertEquals(1, logs.size());
    }*/
//---------------------------------------------------------------------------------------------------------//

    @isTest
    public static void escolherAssinaturaUpgradeDowngradeViaUPGRADE_Sucesso_Test() {
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        Contact contato = TestUtils.obterPrimeiroContatoEncontrado();
        Product2 produto2 = TestUtils.criarProdutoBasicoDuplo();
        produto2.IdVindi__c = ID_VINDI_FICTICIO2;
        insert produto2;
        Contract contratoFilho = TestUtils.obterPrimeiroContratoEncontrado();
        SBQQ__Subscription__c assinaturaNova = TestUtils.criarAssinatura(true, conta, produto2, contratoFilho);
        SBQQ__Subscription__c assinaturaAtual = obterAssinaturaComRenewQuantity();
        Case caso = TestUtils.obterPrimeiroCasoEncontrado();
        
        Opportunity oportunidadeUpgrade = TestUtils.criarOportunidade(conta, contato, 'Cartão de Crédito', false);
        oportunidadeUpgrade.Assinatura_Para_Renovacao_Escolhida__c = OpportunityPickListsValues.ASSINATURA_RENOVACAO_ESCOLHIDA_UPGRADE_DOWNGRADE;
        oportunidadeUpgrade.Caso_de_Upgrade__c = caso.Id;
        insert oportunidadeUpgrade;
			
        Test.startTest();
        new AssinaturaParaRenovacaoUseCase(assinaturaAtual, assinaturaNova, oportunidadeUpgrade).executar();
        Test.stopTest();

        SBQQ__Subscription__c assinaturaResultado = [SELECT ID, SBQQ__ProductSubscriptionType__c FROM SBQQ__Subscription__c WHERE Id =: assinaturaNova.Id];
        Case casoResultado = [SELECT Id, Assinatura_Gerada__c FROM Case WHERE Id =: caso.Id];
        System.AssertEquals(7, assinaturaNova.SBQQ__RenewalQuantity__c);
        System.assertEquals(SubscriptionPickListsValues.RENEWABLE, assinaturaResultado.SBQQ__ProductSubscriptionType__c);
        System.assert(casoResultado.Assinatura_Gerada__c != null);
    }
	
    @isTest
    public static void escolherAssinaturaAtualViaUPGRADE_Sucesso_Test() {
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        Contact contato = TestUtils.obterPrimeiroContatoEncontrado();
        Product2 produto2 = TestUtils.criarProdutoBasicoDuplo();
        produto2.IdVindi__c = ID_VINDI_FICTICIO2;
        insert produto2;
        Contract contratoFilho = TestUtils.obterPrimeiroContratoEncontrado();
        SBQQ__Subscription__c assinaturaNova = TestUtils.criarAssinatura(true, conta, produto2, contratoFilho);
        SBQQ__Subscription__c assinaturaAtual = obterAssinaturaComRenewQuantity();
        Case caso = TestUtils.obterPrimeiroCasoEncontrado();
        
        Opportunity oportunidadeUpgrade = TestUtils.criarOportunidade(conta, contato, 'Cartão de Crédito', false);
        oportunidadeUpgrade.Assinatura_Para_Renovacao_Escolhida__c = OpportunityPickListsValues.ASSINATURA_RENOVACAO_ESCOLHIDA_ATUAL;
        oportunidadeUpgrade.Caso_de_Upgrade__c = caso.Id;
        insert oportunidadeUpgrade;
			
        Test.startTest();
        new AssinaturaParaRenovacaoUseCase(assinaturaAtual, assinaturaNova, oportunidadeUpgrade).executar();
        Test.stopTest();

        SBQQ__Subscription__c assinaturaResultado = [SELECT ID, SBQQ__ProductSubscriptionType__c FROM SBQQ__Subscription__c WHERE Id =: assinaturaAtual.Id];
        Case casoResultado = [SELECT Id, Assinatura_Gerada__c FROM Case WHERE Id =: caso.Id];
        System.AssertEquals(7.0, assinaturaAtual.SBQQ__RenewalQuantity__c);
        System.assertEquals(SubscriptionPickListsValues.RENEWABLE, assinaturaResultado.SBQQ__ProductSubscriptionType__c);
        System.assert(casoResultado.Assinatura_Gerada__c != null);
    }
//--------------------------------------------------------------------------------------------------------//
    public static SBQQ__Subscription__c obterAssinaturaComRenewQuantity() {
        return [SELECT  Id,
                        Name,
                        SBQQ__Account__c,
                        SBQQ__RenewedDate__c,
                        SBQQ__Product__c,
                        SBQQ__EndDate__c,
                        SBQQ__SubscriptionEndDate__c,
                        SBQQ__SubscriptionStartDate__c,
                        SBQQ__Quantity__c,
                        Status__c,
                        Multa__c,
                        SBQQ__ListPrice__c,
                        SBQQ__NetPrice__c,
                        DiariasNaoUtilizadas__c,
                        DiariasUtilizadas__c,
                        SBQQ__SpecialPrice__c,
                        SBQQ__RegularPrice__c,
                        SBQQ__CustomerPrice__c,
                        SBQQ__AdditionalDiscountAmount__c,
                        SBQQ__Product__r.IdVindi__c,
                        Motivo_do_cancelamento__c,
                        SBQQ__Account__r.Id_Assinatura_Vindi__c,
                        SBQQ__QuoteLine__r.SBQQ__PricebookEntryId__c,
                        SBQQ__RenewalQuantity__c,
                		SBQQ__Contract__c,
                        SBQQ__QuoteLine__r.SBQQ__TotalDiscountAmount__c
                FROM SBQQ__Subscription__c WHERE SBQQ__RenewalQuantity__c = 7 LIMIT 1];
    }

    public static SBQQ__Subscription__c obterAssinaturaSemRenewQuantity() {
        return [SELECT  Id,
                        Name,
                        SBQQ__Account__c,
                        SBQQ__RenewedDate__c,
                        SBQQ__Product__c,
                        SBQQ__EndDate__c,
                        SBQQ__SubscriptionEndDate__c,
                        SBQQ__SubscriptionStartDate__c,
                        SBQQ__Quantity__c,
                		SBQQ__Contract__c,
                        Status__c,
                        Multa__c,
                        SBQQ__ListPrice__c,
                        SBQQ__NetPrice__c,
                        DiariasNaoUtilizadas__c,
                        DiariasUtilizadas__c,
                        SBQQ__SpecialPrice__c,
                        SBQQ__RegularPrice__c,
                        SBQQ__CustomerPrice__c,
                        SBQQ__AdditionalDiscountAmount__c,
                        SBQQ__Product__r.IdVindi__c,
                        Motivo_do_cancelamento__c,
                        SBQQ__Account__r.Id_Assinatura_Vindi__c,
                        SBQQ__QuoteLine__r.SBQQ__PricebookEntryId__c,
                        SBQQ__RenewalQuantity__c,
                        SBQQ__QuoteLine__r.SBQQ__TotalDiscountAmount__c
                FROM SBQQ__Subscription__c WHERE SBQQ__RenewalQuantity__c != 7 LIMIT 1];
    }

}