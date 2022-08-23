@IsTest
public class TransacaoVerificacaoDebitoCtaUseCaseTest {

    @testSetup 
    static void setup(){
        Request_Parameters__c request = new Request_Parameters__c ();
        request.Name = 'CriaFaturaVindi';
        request.Endpoint__c = '/bills';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'POST';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'Vindi';
        insert request;

        TriggerFlow__c checkBoxTrigger = new TriggerFlow__c();
        checkBoxTrigger.Oportunidade_Trigger__c = true;
        insert checkBoxTrigger;

        Account conta = TestUtils.criarConta(false);
        conta.Type = 'Prospect';
        insert conta;

        Opportunity opp = TestUtils.criarOportunidade(conta, OpportunityPickListsValues.DEBITO_CONTA, false);
        opp.Banco__c = 'itau';
        insert opp;
        SBQQ__Quote__c quote = TestUtils.criarCotacao(opp, OpportunityPickListsValues.DEBITO_CONTA, true);
        Product2 basico = TestUtils.criarProdutoBasicoDuplo();
        basico.IdVindi__c = '1234';
        Product2 adesao = TestUtils.criarProdutoTaxaDeAdesao();
        adesao.IdVindi__c = '1235';
        Product2 verificacao = TestUtils.criarProdutoTaxaDeVerificacao();
        verificacao.IdVindi__c = '1236';
        List<Product2> listaProdutos = new List<Product2>();
        listaProdutos.add(basico);
        listaProdutos.add(adesao);
        listaProdutos.add(verificacao);
        insert listaProdutos;

        List<PricebookEntry> entradasPadrao = new List<PricebookEntry>();
        Id catalogoPadraoId = Test.getStandardPricebookId();
        PricebookEntry bookBasico = TestUtils.criarPricebookEntry(catalogoPadraoId, basico, 300.90);
        entradasPadrao.add(bookBasico);

        PricebookEntry bookAdesao = TestUtils.criarPricebookEntry(catalogoPadraoId, adesao, 50.0);
        entradasPadrao.add(bookAdesao);

        PricebookEntry bookVerificacao = TestUtils.criarPricebookEntry(catalogoPadraoId, verificacao, 0.5);
        entradasPadrao.add(bookVerificacao);
        insert entradasPadrao;

        List<SBQQ__QuoteLine__c> linhasCotacao = new List<SBQQ__QuoteLine__c>();
        linhasCotacao.add(TestUtils.criarLinhaDeCotacao(quote, basico, bookBasico, 7));
        linhasCotacao.add(TestUtils.criarLinhaDeCotacao(quote, adesao, bookAdesao, 1));
        insert linhasCotacao;
    }

    @IsTest
    public static void fluxoDeVendaComFormaDePagamentoDebitoContaEOportunidadeEmValidacaoDadosBancarios_DeveCriarFaturaNaVindiTest() {
        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('PostBillsResource');
        Test.setMock(HttpCalloutMock.class, mock);

        Opportunity opp = TestUtils.obterPrimeiraOportunidadeEncontrada();
        Test.startTest();
        opp.StageName = OpportunityPickListsValues.VALIDACAO_DADOS_BANCARIOS;
        opp.Bypass_Validacao__c = true;
        update opp;
        Test.stopTest();

        opp = TestUtils.obterPrimeiraOportunidadeEncontrada();
        System.assertEquals('5737559', opp.IdVindiFatura__c);
    }

    @IsTest
    public static void fluxoDeVendaComFormaDePagamentoDiferenteDeDebitoConta_NaoDeveCriarFaturaNaVindiTest() {

        Opportunity opp = TestUtils.obterPrimeiraOportunidadeEncontrada();
        SBQQ__Quote__c quote = TestUtils.obterPrimeiraCotacaoEncontrada();

        quote.Forma_de_Pagamento__c = OpportunityPickListsValues.CARTAO_CREDITO;
        update quote;

        Test.startTest();
        opp.StageName = OpportunityPickListsValues.VALIDACAO_DADOS_BANCARIOS;
        opp.Bypass_Validacao__c = true;
        update opp;
        Test.stopTest();

        List<Log__c> logs = [SELECT Id, Excecao__c FROM Log__c WHERE Tipo__c =: LogTipo.EXCECAO];
        System.assert(logs.get(0).Excecao__c.contains('Não foi possível afetuar a criação de uma fatura avulsa na Vindi. Processo permitido somente para cotação com forma de pagamento do tipo Débito em Conta.'), 'Deveria gerar exceção de Forma de Pagamento incompatível');
    }

    @IsTest
    public static void fluxoDeVendaComProdutoDeVerificacaoInexistente_DeveLancarExcecaoTest() {

        Opportunity opp = TestUtils.obterPrimeiraOportunidadeEncontrada();
        SBQQ__Quote__c quote = TestUtils.obterPrimeiraCotacaoEncontrada();

        PricebookEntry entradaVerificacao = [SELECT Id FROM PricebookEntry WHERE ProductCode =: ConfiguracaoEmpresaUtils.PRODUTO_TAXA_VERIFICACAO];
        delete entradaVerificacao;

        Test.startTest();
        opp.StageName = OpportunityPickListsValues.VALIDACAO_DADOS_BANCARIOS;
        opp.Bypass_Validacao__c = true;
        update opp;
        Test.stopTest();

        List<Log__c> logs = [SELECT Id, Excecao__c FROM Log__c WHERE Tipo__c =: LogTipo.EXCECAO];
        System.assert(logs.get(0).Excecao__c.contains('Produto de Verificação(ProductCode=TAXAVERIFICACAO) não encontrado.'), 'Deveria gerar exceção por Produto de Verificação inexistente');
    }

    @IsTest
    public static void oportunidadeComFormaDePagamentoDebitoContaEOportunidadeEmValidacaoDadosBancariosEQueJaPossuiFaturaCriada_NaoDeveCriarNovaFaturaNaVindiTest() {
        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('PostBillsResource');
        Test.setMock(HttpCalloutMock.class, mock);

        Opportunity opp = TestUtils.obterPrimeiraOportunidadeEncontrada();
        opp.IdVindiFatura__c = '125486';//simulando opp com fatura existente na vindi

        Test.startTest();
        opp.StageName = OpportunityPickListsValues.VALIDACAO_DADOS_BANCARIOS;
        opp.Bypass_Validacao__c = true;
        update opp;
        Test.stopTest();

        opp = TestUtils.obterPrimeiraOportunidadeEncontrada();
        System.assertEquals('125486', opp.IdVindiFatura__c);
    }

    @IsTest
    public static void oportunidadeComFormaDePagamentoDebitoContaEOportunidadeEmEstagioAnteriorAValidacaoDadosBancarios_NaoDeveTerFaturaNaVindiTest() {
        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('PostBillsResource');
        Test.setMock(HttpCalloutMock.class, mock);

        Opportunity opp = TestUtils.obterPrimeiraOportunidadeEncontrada();

        Test.startTest();
            opp.StageName = OpportunityPickListsValues.ANALISE_CREDITO;
            opp.Bypass_Validacao__c = true;
            update opp;
        Test.stopTest();

        opp = TestUtils.obterPrimeiraOportunidadeEncontrada();
        System.assertEquals(null, opp.IdVindiFatura__c);
    }
}