@isTest
public class ObterContratosCongelamentoControllerTest {
    public static final String FORMA_DE_PAGAMENTO = 'Débito em Conta';
    public static final Decimal PRECO = 30.0;
    public static final Integer DIARIAS = 7;

    @testSetup
    public static void criarDadosTesteConsulta() {
        Account conta = TestUtils.criarConta(true);

        Contact contato = TestUtils.criarContato(conta, true);

        Opportunity opt = TestUtils.criarOportunidade(conta, contato, FORMA_DE_PAGAMENTO, true);

        SBQQ__Quote__c cotacao = TestUtils.criarCotacao(opt, FORMA_DE_PAGAMENTO, true);

        Id catalogoId = Test.getStandardPricebookId();

        Product2 produto = TestUtils.criarProdutoBasicoDuplo();
        insert produto;

        PricebookEntry pb = TestUtils.criarPricebookEntry(catalogoId, produto, PRECO);
        insert pb;
        
        SBQQ__QuoteLine__c linhaCotacao = TestUtils.criarLinhaDeCotacao(cotacao, produto, pb , DIARIAS);
        linhaCotacao.IdVindiItemAssinatura__c = '872082';
        insert linhaCotacao;

        Contrato_Pai__c contratoPai = TestUtils.criarContratoPai(conta, true);

        Contract contrato = TestUtils.criarContratoFilho(true, conta, contratoPai, catalogoId);

        TestUtils.criarAssinatura(true, conta, produto, contrato, linhaCotacao);
    }

    @isTest
    static void deveRetornarContratos() {
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        System.debug('conta' +conta);
        List<Id> ids = new List<Id>();
        ids.add(conta.Id);
        System.debug('ids ' + ids);
        Test.startTest();
        List<ObterContratosParaCongelamentoController.OutPut> outputs = ObterContratosParaCongelamentoController.executar(ids);
        System.debug('outputs' +outputs);
        Test.stopTest();
        
        System.Assert(outputs.get(0).contratos.size() > 0, 'Deveria ter retornado uma lisa serializada');
    }
}