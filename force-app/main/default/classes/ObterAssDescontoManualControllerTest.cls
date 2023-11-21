@isTest
public class ObterAssDescontoManualControllerTest {

    @TestSetup
    public static void criarDados() {
        Request_Parameters__c request = new Request_Parameters__c();
        request.name = 'ConsultaProductItemAssinaturaVindi';
        request.Endpoint__c = '/subscriptions/{id}/product_items';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'GET';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'Vindi';
        insert request;

        Account conta = TestUtils.criarConta(true);
        Contact contato = TestUtils.criarContato(conta, true);

        Opportunity opp = TestUtils.criarOportunidade(conta, OpportunityPickListsValues.CARTAO_CREDITO, true);
        SBQQ__Quote__c quote = TestUtils.criarCotacao(opp, OpportunityPickListsValues.CARTAO_CREDITO, true);

        Product2 basico = TestUtils.criarProdutoBasicoDuplo();
        basico.Valor_Maximo__c = 161.37;
        basico.IdVindi__c = '172758';
        insert basico;

        Id catalogoPadraoId = Test.getStandardPricebookId();
        PricebookEntry bookBasico = TestUtils.criarPricebookEntry(catalogoPadraoId, basico, 300.90);
        insert bookBasico;

        SBQQ__QuoteLine__c linhaBasico = TestUtils.criarLinhaDeCotacao(quote, basico, bookBasico, 7);
        linhaBasico.IdVindiItemAssinatura__c = '799523';
        insert linhaBasico;

        Contrato_Pai__c contratoPai = TestUtils.criarContratoPai(conta, true);
        Contract contratoFilho = TestUtils.criarContratoFilho(true, conta, contratoPai, catalogoPadraoId, quote.Id, opp.Id);

        SBQQ__Subscription__c assBasico = TestUtils.criarAssinatura(false, conta, basico, contratoFilho, linhaBasico);
        assBasico.DiariasNaoUtilizadas__c = 7;
        insert assBasico;

        List<Asset> ativos = new List<Asset>();
        ativos.add(TestUtils.criarAtivo(false, conta, basico, assBasico));
        ativos.add(TestUtils.criarAtivo(false, conta, basico, assBasico));
        ativos.add(TestUtils.criarAtivo(false, conta, basico, assBasico));
        ativos.add(TestUtils.criarAtivo(false, conta, basico, assBasico));
        ativos.add(TestUtils.criarAtivo(false, conta, basico, assBasico));
        ativos.add(TestUtils.criarAtivo(false, conta, basico, assBasico));
        ativos.add(TestUtils.criarAtivo(false, conta, basico, assBasico));
        insert ativos;
    }

    @isTest
    public static void deveObterAssinaturaComSucessoParaDescontoManualTest() {
        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('GetProductItemSubscriptionResource');
        Test.setMock(HttpCalloutMock.class, mock);

        Account conta = TestUtils.obterPrimeiraContaEncontrada();

        Test.startTest();
        List<ObterAssinaturasDescontoManualController.OutPut> outputs = ObterAssinaturasDescontoManualController.obterAssinaturasParaDescontoManual(new List<String>{conta.Id});
        Test.stopTest();
	
        System.assert(!outputs.get(0).assinaturasDTO.isEmpty(), 'A lista não deveria ser vazia');
        System.assert(!outputs.get(0).assinaturas.isEmpty(), 'A lista não deveria ser vazia');

        System.assertEquals('sucesso', outputs.get(0).status, 'O status deveria ser sucesso');

        System.assertEquals(12, outputs.get(0).assinaturasDTO.get(0).cycles, 'Deveria ter 12 cycles');
        System.assertEquals(4, outputs.get(0).assinaturasDTO.get(0).uses, 'Deveria ter 4 uses');
        System.assertEquals(1291.70, outputs.get(0).assinaturasDTO.get(0).valorProximaMensalidade, 'O valor da proxima mensalidade deveria ser 1291.70');
        System.assertEquals(7.00, outputs.get(0).assinaturasDTO.get(0).quantidade, 'A quantidade deveria ser 7');
        System.assertEquals('Básico Duplo', outputs.get(0).assinaturasDTO.get(0).nomeProduto, 'O produto deveria ser Básico Duplo');
    }

    @isTest
    public static void cenarioDeExcecaoTest() {
        List<ObterAssinaturasDescontoManualController.OutPut> outputs = ObterAssinaturasDescontoManualController.obterAssinaturasParaDescontoManual(new List<String>());

        System.assertEquals('falha', outputs.get(0).status, 'O status deveria ser falha');

        Log__c log = [SELECT Id, Name, Tipo__c FROM Log__c WHERE Tipo__c =: LogTipo.EXCECAO LIMIT 1];
        System.assert(log != null, 'Deveria ter gerado um log de exceção');
    }
}