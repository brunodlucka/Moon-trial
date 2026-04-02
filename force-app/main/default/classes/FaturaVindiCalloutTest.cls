@isTest
public class FaturaVindiCalloutTest {

    @TestSetup
    public static void criarDadosTest() {
        Account conta = TestUtils.criarConta(true);
        Contrato_Pai__c contratoPai = TestUtils.criarContratoPai(conta, true);

        Opportunity opp = TestUtils.criarOportunidade(conta, OpportunityPickListsValues.DEBITO_CONTA, true);
        SBQQ__Quote__c quote = TestUtils.criarCotacao(opp, OpportunityPickListsValues.DEBITO_CONTA, true);
        Product2 basico = TestUtils.criarProdutoBasicoDuplo();
        basico.IdVindi__c = '1234';
        Product2 adesao = TestUtils.criarProdutoTaxaDeAdesao();
        adesao.IdVindi__c = '1235';
        List<Product2> listaProdutos = new List<Product2>();
        listaProdutos.add(basico);
        listaProdutos.add(adesao);
        insert listaProdutos;
        
        Empresa__c consultaAdimplencia = new Empresa__c();
        consultaAdimplencia.Name = 'DiasParaCompensacaoBoleto';
        consultaAdimplencia.Valor__c = '5';
        insert consultaAdimplencia;

        Empresa__c metodoPagamentoId = new Empresa__c();
        metodoPagamentoId.Name = 'IdMetodoPagamento';
        metodoPagamentoId.Valor__c = '6236';
        insert metodoPagamentoId;

        List<PricebookEntry> entradasPadrao = new List<PricebookEntry>();
        Id catalogoPadraoId = Test.getStandardPricebookId();
        PricebookEntry bookBasico = TestUtils.criarPricebookEntry(catalogoPadraoId, basico, 300.90);
        entradasPadrao.add(bookBasico);

        PricebookEntry bookAdesao = TestUtils.criarPricebookEntry(catalogoPadraoId, adesao, 50.0);
        entradasPadrao.add(bookAdesao);
        insert entradasPadrao;

        List<SBQQ__QuoteLine__c> linhasCotacao = new List<SBQQ__QuoteLine__c>();
        linhasCotacao.add(TestUtils.criarLinhaDeCotacao(quote, basico, bookBasico, 7));
        linhasCotacao.add(TestUtils.criarLinhaDeCotacao(quote, adesao, bookAdesao, 1));
        insert linhasCotacao;

        insert FaturaVindiCalloutFixtures.criarParametroDeConsultaDeFatura();
        insert FaturaVindiCalloutFixtures.criarParametroDeCriacaoDeFatura();
        insert FaturaVindiCalloutFixtures.criarParametroDeCriacaoDeFaturaNoPeriodo();
        insert FaturaVindiCalloutFixtures.criarParametroDeDeletarFatura();

        Request_Parameters__c request4 = new Request_Parameters__c();
        request4.Name = 'CriaMovimentoFinanceiroVindi';
        request4.Endpoint__c = '/movements';
        request4.Content_Type__c = 'Application/json';
        request4.Method__c = 'POST';
        request4.TimeOut__c = 20000;
        request4.Named_Credential__c = 'Vindi';
        insert request4;
    }

    @isTest
    public static void cadastrarFaturaTest() {
        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('PostBillsResource');
        Test.setMock(HttpCalloutMock.class, mock);

        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        Opportunity opp = TestUtils.obterPrimeiraOportunidadeEncontrada();
        SBQQ__Quote__c quote = TestUtils.obterPrimeiraCotacaoEncontrada();
        String identificador = Datetime.now().getTime().format();

        PricebookEntry entradaProdutoAdesao = [SELECT Id, Name, Product2Id, IsActive, Product2.IdVindi__c, UnitPrice FROM PricebookEntry WHERE ProductCode =: ConfiguracaoEmpresaUtils.PRODUTO_TAXA_ADESAO];

        FaturaVindiCallout.Bill bill = new FaturaVindiCallout.Bill();
        bill.customer_id = conta.id_Vindi__c;
        bill.code = identificador;
        bill.payment_method_code = 'bank_debit';
        bill.billing_at = String.valueOf(Date.today());

        FaturaVindiCallout.BillItem item = new FaturaVindiCallout.BillItem();
        item.product_id = entradaProdutoAdesao.Product2.IdVindi__c;
        item.quantity = '1';
        item.amount = entradaProdutoAdesao.UnitPrice.toPlainString();

        FaturaVindiCallout.PricingSchema priceSchema = new FaturaVindiCallout.PricingSchema();
        priceSchema.price = entradaProdutoAdesao.UnitPrice.toPlainString();
        priceSchema.schema_type = 'per_unit';

        item.pricing_schema = priceSchema;
        bill.bill_items = new List<FaturaVindiCallout.BillItem>{item};

        Test.startTest();
        FaturaVindiCallout faturaVindiCallout = new FaturaVindiCallout();
        FaturaVindiCallout.BillResponse billResponse = faturaVindiCallout.cadastrar(bill);
        faturaVindiCallOut.salvarLogs(quote);
        Test.stopTest();

        Assert.isNotNull(billResponse);
        Assert.isNotNull(billResponse.bill);
        Assert.isNotNull(billResponse.bill.customer);
        Assert.isFalse(billResponse.bill.bill_items.isEmpty());
        Assert.isTrue(Decimal.valueOf(billResponse.bill.bill_items[0].amount) > 0);
    }

    @isTest
    public static void consultarPorIdAssinaturaTest() {
        Contrato_Pai__c contratoPai = [SELECT Id, Name, Id_Assinatura_Vindi__c, Conta__c FROM Contrato_Pai__c];

        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('GetBillsResource');
        mock.setStatusCode(200);
        Test.setMock(HttpCalloutMock.class, mock);

        Test.startTest();
        FaturaVindiCallout faturaVindiCallout = new FaturaVindiCallout();
        FaturaVindiCallout.BillResponse billResponse = faturaVindiCallout.consultarPor(contratoPai.Id_Assinatura_Vindi__c);
        faturaVindiCallOut.salvarLogs(contratoPai.Conta__c);
        Test.stopTest();

        System.assertEquals(6, billResponse.bills.size(), 'Deveriam existir seis faturas');
        System.assert(billResponse.bills[0].id == '6061715', 'O Id da primeira fatura deveria ser 6061715');
        System.assert(billResponse.bills[0].due_at != null);
        System.assert(billResponse.bills[0].period.cycle != null);
        System.assert(billResponse.bills[0].amount != null);
        System.assert(billResponse.bills[0].status != null);
        System.assert(billResponse.bills[0].charges[0].due_at != null);
        System.assert(billResponse.bills[0].charges[0].status != null);
        System.assert(billResponse.bills[0].charges[0].paid_at != null);
        System.assert(billResponse.bills[0].charges[0].id != null);
        System.assert(billResponse.bills[0].charges[0].print_url == null);
        System.assert(billResponse.bills[0].charges[0].payment_method_code != null);
        System.assert(billResponse.bills[0].charges[0].payment_method.name != null);
        System.assert(billResponse.bills[0].charges[0].payment_method.id != null);
        System.assert(billResponse.bills[0].charges[0].payment_method.public_name != null);
        System.assert(billResponse.bills[0].installments != null);
        System.assert(billResponse.bills[0].bill_items[0].id != null);
        System.assert(billResponse.bills[0].bill_items[0].product_item.id != null);
        System.assert(billResponse.bills[0].bill_items[0].product_item.product.id != null);
        System.assert(billResponse.bills[0].bill_items[0].product_item.product.code == null);
        System.assert(billResponse.bills[0].charges[0].isDebitoEmConta());
        System.assert(!billResponse.bills[0].charges[0].isCobrancaBoleto());
        System.assert(billResponse.bills[1].bill_items[2].discount.id != null);
        System.assert(billResponse.bills[1].bill_items[2].discount.discount_type != null);
        System.assert(billResponse.bills[1].bill_items[2].discount.amount != null);
        System.assert(billResponse.bills[1].bill_items[2].discount.cycles != null);
        System.assert(billResponse.bills[1].bill_items[2].discount.quantity == null);
        System.assert(billResponse.bills[1].bill_items[2].product.name != null);
    }

    @isTest
    public static void consultarFaturaPeloIdDaFaturaTest() {
        Account conta = TestUtils.obterPrimeiraContaEncontrada();

        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('GetBillResource');
        mock.setStatusCode(200);
        Test.setMock(HttpCalloutMock.class, mock);

        Test.startTest();
        FaturaVindiCallout faturaVindiCallout = new FaturaVindiCallout();
        FaturaVindiCallout.FaturaAvulsaResponse faturaResponse = faturaVindiCallout.consultarFatura('6465323');
        faturaVindiCallOut.salvarLogs(conta.Id);
        Test.stopTest();

        System.assert(faturaResponse.bill.url == 'https://sandbox-app.vindi.com.br/customer/bills/6465323?token=fcf508e0-4522-40c3-a444-7da66ca1d081');
    }

    @isTest
    public static void emitirFaturaNoPeriodoTest () {
        StaticResourceCalloutMock mock = FaturaVindiCalloutFixtures.criarMockEmitirFaturaNoPeriodo();

        Test.setMock(HttpCalloutMock.class, mock);

        Test.startTest();
        FaturaVindiCallout faturaVindiCallout = new FaturaVindiCallout();
        FaturaVindiCallout.BillResponse billResponse = faturaVindiCallout.emitirFaturaNoPeriodo('5280879');
        Test.stopTest();

        System.assertNotEquals(billResponse, null);
        
        System.assertEquals(billResponse.bill.id, '7585408');
        System.assertEquals(billResponse.bill.period.id, '5280879');
    }

    @isTest
    public static void erroServicoAoCadastrarFaturaTest() {
        Contrato_Pai__c contratoPai = [SELECT Id, Name, Id_Assinatura_Vindi__c FROM Contrato_Pai__c];

        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('PostAssinaturaFailResource');
        mock.setStatusCode(500);
        Test.setMock(HttpCalloutMock.class, mock);

        try {
            Test.startTest();
            FaturaVindiCallout.Bill bill = new FaturaVindiCallout.Bill();
            FaturaVindiCallout faturaVindiCallout = new FaturaVindiCallout();
            FaturaVindiCallout.BillResponse billResponse = faturaVindiCallout.cadastrar(bill);
            Test.stopTest();
        } catch (Exception e) {
            System.assert(e.getMessage().contains('"id":"invalid_parameter"'));
        }
    }

    @isTest
    public static void consultarFaturasPagasTest() {

        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('GetBillsResource');
        mock.setStatusCode(200);
        mock.setHeader('Total', '2');
        mock.setHeader('Per-Page', '1');
        Test.setMock(HttpCalloutMock.class, mock);

        Test.startTest();
        FaturaVindiCallout faturaVindiCallout = new FaturaVindiCallout(new Log());
        String consultaUrl = String.format('status=paid+AND+subscription_id={0}+AND+created_at%3E={1}', new String[] { '698416' ,Date.newInstance(2022, 1, 1).format() });
        FaturaVindiCallout.BillResponse billResponse = faturaVindiCallout.consultarFaturasVindi(consultaUrl);
        faturaVindiCallOut.salvarLogs();
        Test.stopTest();

        System.assert(!billResponse.bills.isEmpty(), 'Deveria existir ao menos uma fatura');
    }

    @isTest
    public static void abaterFaturaTest() {

        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('GetBillsResource');
        mock.setStatusCode(200);
        mock.setHeader('Total', '2');
        mock.setHeader('Per-Page', '1');
        Test.setMock(HttpCalloutMock.class, mock);

        Test.startTest();
            FaturaVindiCallout faturaVindiCallout = new FaturaVindiCallout(new Log());
            FaturaVindiCallout.MovementResponse movementResponse = faturaVindiCallout.abaterFatura('698416', 100.48, 'Teste Abatimento');
        Test.stopTest();

    }

    @isTest
    public static void consultarPeloIdDoClienteTest() {
        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('GetBillsResource');
        mock.setStatusCode(200);
        Test.setMock(HttpCalloutMock.class, mock);

        Test.startTest();
        FaturaVindiCallout faturaVindiCallout = new FaturaVindiCallout(new Log());
        FaturaVindiCallout.BillResponse billResponse = faturaVindiCallout.consultarPorCliente('1319106');
        faturaVindiCallOut.salvarLogs();
        Test.stopTest();

        System.assert(!billResponse.bills.isEmpty(), 'Deveria existir ao menos uma fatura');
        System.assertEquals('Teste Cotacao 6', billResponse.bills[0].customer.name, 'O nome do cliente deveria ser esse');
        System.assertEquals('teste@cotacao6.com', billResponse.bills[0].customer.email, 'O email do cliente deveria ser esse');

    }

    @isTest
    public static void erroServicoAoConsultarFaturasTest() {
        Contrato_Pai__c contratoPai = [SELECT Id, Name, Id_Assinatura_Vindi__c FROM Contrato_Pai__c];

        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('PostAssinaturaFailResource');
        mock.setStatusCode(500);
        Test.setMock(HttpCalloutMock.class, mock);

        try {
            Test.startTest();
            FaturaVindiCallout faturaVindiCallout = new FaturaVindiCallout();
            FaturaVindiCallout.BillResponse billResponse = faturaVindiCallout.consultarPor(contratoPai.Id_Assinatura_Vindi__c);
            Test.stopTest();
        } catch (Exception e) {
            System.assert(e.getMessage().contains('"id":"invalid_parameter"'));
        }
    }

    @isTest
    public static void erroServicoAoConsultarFaturaPeloIdDaFaturaTest() {
        Contrato_Pai__c contratoPai = [SELECT Id, Name, Id_Assinatura_Vindi__c FROM Contrato_Pai__c];

        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('GetBillFailResource');
        mock.setStatusCode(500);
        Test.setMock(HttpCalloutMock.class, mock);

        try {
            Test.startTest();
            FaturaVindiCallout faturaVindiCallout = new FaturaVindiCallout();
            FaturaVindiCallout.FaturaAvulsaResponse faturaResponse = faturaVindiCallout.consultarFatura('abc');
            Test.stopTest();
        } catch (Exception e) {
            System.assert(e.getMessage().contains('"id":"invalid_parameter"'));
        }
    }

    @isTest
    public static void consultaFaturasEmAbertoTest() {
        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('GetBillsResource');
        mock.setStatusCode(200);
        Test.setMock(HttpCalloutMock.class, mock);

        Test.startTest();
        FaturaVindiCallout faturaVindiCallout = new FaturaVindiCallout(new Log());
        FaturaVindiCallout.BillResponse billResponse = faturaVindiCallout.consultarFaturasEmAberto('1319106');
        faturaVindiCallOut.salvarLogs();
        Test.stopTest();

        System.assert(!billResponse.bills.isEmpty(), 'Deveria existir ao menos uma fatura');
    }

    @isTest
    public static void consultarFaturasEmAbertoPorAssinaturaTest() {
        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('GetBillsResource');
        mock.setStatusCode(200);
        Test.setMock(HttpCalloutMock.class, mock);

        Test.startTest();
            FaturaVindiCallout faturaVindiCallout = new FaturaVindiCallout(new Log());
            FaturaVindiCallout.BillResponse billResponse = faturaVindiCallout.consultarFaturasEmAbertoPorAssinatura('566857');
            faturaVindiCallOut.salvarLogs();
        Test.stopTest();

        System.assert(!billResponse.bills.isEmpty(), 'Deveria existir ao menos uma fatura');
    }

    @isTest
    public static void preencherFaturasPagasTest() {
        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('GetBillsResource');
        mock.setStatusCode(200);
        Test.setMock(HttpCalloutMock.class, mock);

        Test.startTest();
            Map<String, Integer> faturasPagas = FaturaVindiCallout.preencherFaturasPagas('566857', new Log());
        Test.stopTest();
    }

    @isTest
    public static void consultarTodasAsFaturasPorAssinaturaTest() {
        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('GetBillsResource');
        mock.setStatusCode(200);
        Test.setMock(HttpCalloutMock.class, mock);

        Test.startTest();
        FaturaVindiCallout faturaVindiCallout = new FaturaVindiCallout(new Log());
        FaturaVindiCallout.BillResponse billResponse = faturaVindiCallout.consultarTodasAsFaturasPorAssinatura('566857');
        FaturaVindiCallout.BillResponse billResponseOrdenada = faturaVindiCallout.consultarTodasAsFaturasPorAssinatura('566857', 'desc');
        faturaVindiCallOut.salvarLogs();
        Test.stopTest();

        System.assert(!billResponse.bills.isEmpty(), 'Deveria existir ao menos uma fatura');
    }

    @isTest
    public static void excluirFaturaTest() {
        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('DeleteBillResource');
        mock.setStatusCode(200);
        Test.setMock(HttpCalloutMock.class, mock);

        Test.startTest();
        FaturaVindiCallout faturaVindiCallout = new FaturaVindiCallout(new Log());
        FaturaVindiCallout.BillResponse billResponse = faturaVindiCallout.excluirFatura('6061715');
        faturaVindiCallOut.salvarLogs();
        Test.stopTest();

        System.assert(billResponse.bill != null, 'Deveria retornar a fatura excluída');
    }
}