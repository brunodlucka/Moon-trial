@isTest
public class ObterContratosCongelamentoControllerTest {
    public static final String FORMA_DE_PAGAMENTO = 'Débito em Conta';
    public static final Decimal PRECO = 30.0;
    public static final Integer DIARIAS = 7;

    @testSetup
    public static void criarDadosTesteConsulta() {
        Account conta = TestUtils.criarConta(false);
        insert conta;

        Contact contato = TestUtils.criarContato(conta, true);

        Entitlement direito = TestUtils.criarDireito(true, conta);
        Administracao_de_Assuntos__c admAssunto = TestUtils.criarAssunto(true, direito);
        Case caso = TestUtils.criarCaso(true, conta, contato, admAssunto);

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

        Request_Parameters__c request = new Request_Parameters__c();
        request.Name = 'ConsultaCobrancaVindi';
        request.Endpoint__c = '/charges/';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'GET';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'Vindi';
        insert request;

        request = new Request_Parameters__c();

        request.Name = 'ConsultaFaturaVindi';
        request.Endpoint__c = '/bills/';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'GET';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'Vindi';
        insert request;


        Empresa__c empresa = new Empresa__c();
        empresa.Name = 'ConsultaAdimplenciaDias';
        empresa.Valor__c = '3';
        insert empresa;

        empresa = new Empresa__c();
        empresa.Name = 'ConsultaHorasCompensacaoBancaria';
        empresa.Valor__c = '48';
        insert empresa;
    }

    @isTest
    static void clienteInadimplente() {
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        conta.Id_Vindi__c = '1283328';
        update conta;

        Case caso = [SELECT Id FROM Case LIMIT 1];

        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('GetBillsResource');
        mock.setStatusCode(200);
        Test.setMock(HttpCalloutMock.class, mock);

        Test.startTest();
        List<ObterContratosParaCongelamentoController.OutPut> outputs = ObterContratosParaCongelamentoController.executar(new List<Id>{caso.Id});
        System.debug('outputs' +outputs);
        Test.stopTest();

        system.assertEquals(outputs.get(0).msgRetorno, Label.msgBloqueioCongelamentoClienteInadimplente, outputs.get(0).msgRetorno);
    }

    @isTest
    static void deveRetornarContratos() {
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        conta.Id_Vindi__c = '1283328';
        update conta;

        Case caso = [SELECT Id FROM Case LIMIT 1];

        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('GetBillsEmpty');
        mock.setStatusCode(200);
        Test.setMock(HttpCalloutMock.class, mock);

        Test.startTest();
        List<ObterContratosParaCongelamentoController.OutPut> outputs = ObterContratosParaCongelamentoController.executar(new List<Id>{caso.Id});
        System.debug('outputs' +outputs);
        Test.stopTest();

        System.Assert(outputs.get(0).contratos.size() > 0, 'Deveria ter retornado uma lisa serializada');
    }

    @isTest
    static void naoDeveRetornarContratos() {
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        conta.Id_Vindi__c = '1283328';
        update conta;

        Case caso = [SELECT Id FROM Case LIMIT 1];
        delete [SELECT Id FROM Contract];

        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('GetBillsEmpty');
        mock.setStatusCode(200);
        Test.setMock(HttpCalloutMock.class, mock);

        Test.startTest();
        List<ObterContratosParaCongelamentoController.OutPut> outputs = ObterContratosParaCongelamentoController.executar(new List<Id>{caso.Id});
        System.debug('outputs' +outputs);
        Test.stopTest();

        system.assertEquals(outputs.get(0).msgRetorno, Label.msgSemContratosDisponiveisParaCongelamento, outputs.get(0).msgRetorno);
    }    

    @isTest
    static void falhaConsultaAdimplencia() {
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        conta.Id_Vindi__c = '1283328';
        update conta;

        Case caso = [SELECT Id FROM Case LIMIT 1];

        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStatusCode(500);
        Test.setMock(HttpCalloutMock.class, mock);

        Test.startTest();
        List<ObterContratosParaCongelamentoController.OutPut> outputs = ObterContratosParaCongelamentoController.executar(new List<Id>{caso.Id});
        System.debug('outputs' +outputs);
        Test.stopTest();

        system.assertNotEquals(outputs.get(0).msgRetorno, null, 'Retornou vazio');
    }
}