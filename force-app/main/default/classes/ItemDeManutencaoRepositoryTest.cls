@isTest
public class ItemDeManutencaoRepositoryTest {
    @TestSetup
    static void makeData() {
        Product2 produto = TestUtils.criarProdutoCompletoDuplo();
        insert produto;

        Account conta = TestUtils.criarConta(true);
        Contact contato = TestUtils.criarContato(conta, true);
        Contrato_Pai__c contratoPai = TestUtils.criarContratoPai(conta, true);
        Contract contratoFilho = TestUtils.criarContratoFilho(true, conta, contratoPai, Test.getStandardPricebookId());
        SBQQ__Subscription__c assinatura = TestUtils.criarAssinatura(true, conta, produto, contratoFilho);
        Entitlement direito = TestUtils.criarDireito(true, conta);
        Administracao_de_Assuntos__c assunto = TestUtils.criarAssunto(true, direito);
        Case caso = TestUtils.criarCaso(true, conta, contato, assunto);

        List<Item_de_manutencao__c> listItensDeManutencao = new List<Item_de_manutencao__c>();
        
        Item_de_manutencao__c itemDeManutMulta = new Item_de_manutencao__c();
        itemDeManutMulta.Assinatura__c = assinatura.Id;
        itemDeManutMulta.Conta__c = conta.Id;
        itemDeManutMulta.Caso__c = caso.Id;
        itemDeManutMulta.RecordTypeId = ItemDeManutencaoTipoDeRegistro.MULTA_NAO_COMPENSATORIA;
        itemDeManutMulta.Valor__c = 200;
        listItensDeManutencao.add(itemDeManutMulta);

        Item_de_manutencao__c itemDeManutDiariasUtilizadas = new Item_de_manutencao__c();
        itemDeManutDiariasUtilizadas.Assinatura__c = assinatura.Id;
        itemDeManutDiariasUtilizadas.Conta__c = conta.Id;
        itemDeManutDiariasUtilizadas.Caso__c = caso.Id;
        itemDeManutDiariasUtilizadas.RecordTypeId = ItemDeManutencaoTipoDeRegistro.DIARIAS_UTILIZADAS;
        itemDeManutDiariasUtilizadas.Valor__c = 500;
        listItensDeManutencao.add(itemDeManutDiariasUtilizadas);

        Item_de_manutencao__c itemDeManutencaoSemRelacionamentoSap = new Item_de_manutencao__c();
        itemDeManutencaoSemRelacionamentoSap.Assinatura__c = assinatura.Id;
        itemDeManutencaoSemRelacionamentoSap.Conta__c = conta.Id;
        itemDeManutencaoSemRelacionamentoSap.Caso__c = caso.Id;
        itemDeManutencaoSemRelacionamentoSap.RecordTypeId = ItemDeManutencaoTipoDeRegistro.TAXA_DE_PRORROGACAO;
        itemDeManutencaoSemRelacionamentoSap.Valor__c = 500;
        itemDeManutencaoSemRelacionamentoSap.IdVindi__c = '12345678';
        listItensDeManutencao.add(itemDeManutencaoSemRelacionamentoSap);

        Item_de_manutencao__c itemDeManutencaoMultaNaoCompensatoria = new Item_de_manutencao__c();
        itemDeManutencaoMultaNaoCompensatoria.Assinatura__c = assinatura.Id;
        itemDeManutencaoMultaNaoCompensatoria.Conta__c = conta.Id;
        itemDeManutencaoMultaNaoCompensatoria.Caso__c = caso.Id;
        itemDeManutencaoMultaNaoCompensatoria.RecordTypeId = ItemDeManutencaoTipoDeRegistro.MULTA_NAO_COMPENSATORIA;
        itemDeManutencaoMultaNaoCompensatoria.Valor__c = 500;
        itemDeManutencaoMultaNaoCompensatoria.IdVindi__c = '12345677';
        listItensDeManutencao.add(itemDeManutencaoMultaNaoCompensatoria);

        insert listItensDeManutencao;
    }

    @isTest
    public static void deveRetornarItemDeManutencaoPorIdTest() {
        Item_de_manutencao__c itemDeManut = obterPrimeiroItemDeManutencao();

        ItemDeManutencaoRepository repo = new ItemDeManutencaoRepository();

        Test.startTest();
        Item_de_manutencao__c itemDeManutRetornado = repo.obterPorId(itemDeManut.Id);
        Test.stopTest();

        Assert.isNotNull(itemDeManutRetornado);
    }

    @isTest
    public static void deveRetornarNullItemDeManutencaoPorIdTest() {
        Id itemDeManutId = null;

        ItemDeManutencaoRepository repo = new ItemDeManutencaoRepository();

        Test.startTest();
        Item_de_manutencao__c itemDeManutRetornado = repo.obterPorId(itemDeManutId);
        Test.stopTest();

        Assert.isNull(itemDeManutRetornado);
    }

    @isTest
    public static void deveRetornarItemDeManutencaoPorTipoDeRegistroTest() {
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        SBQQ__Subscription__c assinatura = TestUtils.obterPrimeiraAssinaturaEncontrada();
        Case caso = TestUtils.obterPrimeiroCasoEncontrado();
        Id recordTypeId = ItemDeManutencaoTipoDeRegistro.MULTA_NAO_COMPENSATORIA;

        ItemDeManutencaoRepository repo = new ItemDeManutencaoRepository();

        Test.startTest();
        List<Item_de_manutencao__c> itens = repo.obterItensDeManutencaoPorTipoDeRegistro(conta.Id, assinatura.Id, caso.Id, recordTypeId);
        Test.stopTest();

        Assert.isNotNull(itens);
        Assert.isTrue(itens.size() > 0);
    }

    @isTest
    public static void deveRetornarItemDeManutencaoDoTipoTaxaDeProrrogacaoSemRelacionamentoSap() {

        ItemDeManutencaoRepository repo = new ItemDeManutencaoRepository();

        Test.startTest();
        List<Item_de_manutencao__c> itens = repo.obterTaxasDeProrrogacaoSemParcelaSap();
        Test.stopTest();

        Assert.isNotNull(itens);
        Assert.isTrue(itens.size() > 0);
    }

    @isTest
    public static void obterItensDeManutencaoPorIdVindiTest() {

        ItemDeManutencaoRepository repo = new ItemDeManutencaoRepository();
        Set<String> ids = new Set<String>{'12345678'};

        Test.startTest();
            List<Item_de_manutencao__c> itens = repo.obterItensDeManutencaoPorIdVindi(Ids);
        Test.stopTest();

        Assert.isNotNull(itens);
        Assert.isTrue(itens.size() > 0);
    }

    @isTest
    public static void deveRetornarItensDeManutencaoPorTiposDeRegistro() {

        ItemDeManutencaoRepository repo = new ItemDeManutencaoRepository();

        Set<String> Ids = new Set<String>{'12345677'};
        List<Id> tiposDeRegistro = new List<Id>{ItemDeManutencaoTipoDeRegistro.MULTA_NAO_COMPENSATORIA, ItemDeManutencaoTipoDeRegistro.TAXA_DE_PRORROGACAO};

        Test.startTest();
            List<Item_de_manutencao__c> itens = repo.obterItensDeManutencaoPorTiposDeRegistro(tiposDeRegistro,Ids);
        Test.stopTest();

        Assert.isNotNull(itens);
        Assert.isTrue(itens.size() > 0);
    }

    @isTest
    public static void obterDescontosDeRetencaoDaAssinaturaTest() {
        SBQQ__Subscription__c assinatura = TestUtils.obterPrimeiraAssinaturaEncontrada();
        List<Item_de_manutencao__c> itens = new ItemDeManutencaoRepository().obterDescontosDeRetencaoDaAssinatura(assinatura.Id);
        System.assert(itens.isEmpty());
    }

    @isTest
    public static void obterDescontosDaAssinaturaTest() {
        SBQQ__Subscription__c assinatura = TestUtils.obterPrimeiraAssinaturaEncontrada();
        List<Item_de_manutencao__c> itens = new ItemDeManutencaoRepository().obterDescontosDaAssinatura(assinatura.Id);
        System.assert(itens.isEmpty());
    }

    @isTest
    public static void deveObterItemDeManutencaoValoresPagosMaisRecenteTest() {
        SBQQ__Subscription__c assinatura = TestUtils.obterPrimeiraAssinaturaEncontrada();
        Item_de_manutencao__c item = new ItemDeManutencaoRepository().obterItemDeManutencaoValoresPagosMaisRecente(assinatura.Id);
        System.assert(item == null);
    }

    @isTest
    public static void deveObterItensDeManutencaoDescontoAbatimentoAssinaturaRestantesTest() {
        SBQQ__Subscription__c assinatura = TestUtils.obterPrimeiraAssinaturaEncontrada();
        List<Item_de_manutencao__c> itens = new ItemDeManutencaoRepository().obterItensDeManutencaoDescontoAbatimentoAssinaturaRestantes(assinatura.Id);
        System.assert(itens.isEmpty());
    }

    @isTest
    public static void deveObterItensDeManutencaoMultasAssinaturaRestantesTest() {
        SBQQ__Subscription__c assinatura = TestUtils.obterPrimeiraAssinaturaEncontrada();
        List<Item_de_manutencao__c> itens = new ItemDeManutencaoRepository().obterItensDeManutencaoMultasAssinaturaRestantes(assinatura.Id);
        System.assert(itens.isEmpty());
    }

    @isTest
    public static void deveObterValorTotalDescontoAdicionalAssinaturaTest() {
        SBQQ__Subscription__c assinatura = TestUtils.obterPrimeiraAssinaturaEncontrada();
        AggregateResult[] itens = new ItemDeManutencaoRepository().obterValorTotalDescontoAdicionalAssinatura(assinatura.Id);
        System.assert(itens.isEmpty());
    }

    @isTest
    public static void deveObterMultaNaoCompensatoriaPorIdVindiTest() {
        SBQQ__Subscription__c assinatura = TestUtils.obterPrimeiraAssinaturaEncontrada();
        List<Item_de_manutencao__c> itens = new ItemDeManutencaoRepository().obterMultaNaoCompensatoriaPorIdVindi(new Set<String> { 'fake_id'} );
        System.assert(itens.isEmpty());
    }

    @isTest
    public static void deveObterValoresPagosGeradosPelaAssinaturaTest() {
        SBQQ__Subscription__c assinatura = TestUtils.obterPrimeiraAssinaturaEncontrada();
        List<Item_de_manutencao__c> itens = new ItemDeManutencaoRepository().obterValoresPagosGeradosPelaAssinatura(assinatura.Id);
        System.assert(itens.isEmpty());
    }

    private static Item_de_manutencao__c obterPrimeiroItemDeManutencao() {
        return [SELECT Id FROM Item_de_manutencao__c LIMIT 1];
    }


}