@IsTest
public class EnvioDadosDebitoContaVindiUseCaseTest {

    @TestSetup
    static void setup() {
        List<Request_Parameters__c> requests = new List<Request_Parameters__c>();

        Request_Parameters__c request = new Request_Parameters__c ();
        request.Name = 'ConsultaClienteVindi';
        request.Endpoint__c = '/customers';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'GET';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'Vindi';
        requests.add(request);

        request = new Request_Parameters__c();
        request.Name = 'CriaClienteVindi';
        request.Endpoint__c = '/customers';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'POST';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'Vindi';
        requests.add(request);

        request = new Request_Parameters__c ();
        request.Name = 'AtualizaClienteVindi';
        request.Endpoint__c = '/customers';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'PUT';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'Vindi';
        requests.add(request);

        request = new Request_Parameters__c ();
        request.Name = 'CriaPerfilPagamentoVindi';
        request.Endpoint__c = '/payment_profiles';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'POST';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'Vindi';
        requests.add(request);

        insert requests;

        Account conta = TestUtils.criarConta(true);
        Opportunity opp = TestUtils.criarOportunidade(conta, OpportunityPickListsValues.DEBITO_CONTA, true);
        TestUtils.criarCotacao(opp, OpportunityPickListsValues.DEBITO_CONTA,true);
    }

    @IsTest
    public static void alteraFaseOportunidadeParaFechadoGanhoLimiteCreditoPreAprovadoPagamentoEmDebitoContaTest() {

        SBQQ__Quote__c quote = obterCotacao();

        Account acc = TestUtils.obterPrimeiraContaEncontrada();
        acc.Limite_de_Credito__c = 5000;
        acc.Limite_de_Credito_Utilizado__c = 0;
        acc.Data_Ulitma_Analise_Credito__c = Date.today();
        update acc;

        opportunity opp = TestUtils.obterPrimeiraOportunidadeEncontrada();
        opp.StageName = OpportunityPickListsValues.FECHADOGANHO;
        update opp;

        acc.Type = AccountPickListsValues.EX_CLIENTE;
        update acc;

        Opportunity opp2 = TestUtils.criarOportunidade(acc, OpportunityPickListsValues.DEBITO_CONTA,true);

        SBQQ__Quote__c quote2 = TestUtils.criarCotacao(opp2, OpportunityPickListsValues.DEBITO_CONTA, true);
        quote2.SBQQ__Account__c=acc.Id;
        update quote2;

        Product2 produto = TestUtils.criarProdutoBasicoDuplo();
        insert produto;

        PricebookEntry entradaTabelaPreco = TestUtils.criarPricebookEntry(Test.getStandardPricebookId(), produto, 200);
        insert entradaTabelaPreco;

        SBQQ__QuoteLine__c linhaDeCotacao = TestUtils.criarLinhaDeCotacao(quote2, produto, entradaTabelaPreco, 7);
        insert linhaDeCotacao;

        quote2.SBQQ__Status__c = QuotePickListsValues.APROVADA;
        update quote2;

        validarDadosDaContaAntesDeSalvarAsAlteracoesDeTela(acc);

        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();

        StaticResourceCalloutMock clienteGetMock = new StaticResourceCalloutMock();
        clienteGetMock.setStaticResource('GetCustomerResource');
        multiStaticMock.addRequestMock('callout:Vindi/customers?query=registry_code:40048847054', clienteGetMock);

        StaticResourceCalloutMock clientePostMock = new StaticResourceCalloutMock();
        clientePostMock.setStaticResource('PutCustomerResource');
        multiStaticMock.addRequestMock('callout:Vindi/customers/1000001', clientePostMock);

        StaticResourceCalloutMock perfilPagamentoPostMock = new StaticResourceCalloutMock();
        perfilPagamentoPostMock.setStaticResource('PostPaymentProfileResource');
        multiStaticMock.addRequestMock('callout:Vindi/payment_profiles', perfilPagamentoPostMock);

        StaticResourceCalloutMock perfilPagamentoVerificacaoPostMock = new StaticResourceCalloutMock();
        perfilPagamentoVerificacaoPostMock.setStaticResource('PostPaymentProfileVerifySuccessResource');
        multiStaticMock.addRequestMock('callout:Vindi/payment_profiles/754324/verify', perfilPagamentoVerificacaoPostMock);

        Test.setMock(HttpCalloutMock.class, multiStaticMock);

        Test.startTest();
        EnvioDadosBancarioVindiUseCase.ParametrosProcesso parametros = obterParametrosParaProcessoDeComunicacaoVindi(quote2);
        EnvioDadosBancarioVindiUseCase.Resposta resposta = New EnvioDadosDebitoContaVindiUseCase(parametros).iniciar();
        Test.stopTest();

        quote2 = [SELECT Forma_de_Pagamento__c, Dados_Pagamento_Enviado_a_Vindi__c FROM SBQQ__Quote__c WHERE Id =: quote2.Id];

        opp2 = [SELECT StageName FROM Opportunity WHERE Id =: opp2.Id];

        System.assertEquals(OpportunityPickListsValues.VALIDACAO_DADOS_BANCARIOS,opp2.StageName);
        System.assertEquals(OpportunityPickListsValues.DEBITO_CONTA,quote2.Forma_de_Pagamento__c);
        System.assertEquals(true, quote2.Dados_Pagamento_Enviado_a_Vindi__c);

        acc = TestUtils.obterPrimeiraContaEncontrada();

        validarDadosDaContaComIdVindPreenchido_DepoisDeSalvarAlteracoesDeTela(acc);
        validarQuantidadeEsperadaDeLogsGerado(3);
    }

    @IsTest
    public static void falhaNaIntegracaoDeCriacaoDeClienteVindi_DeveAbortarFluxoERetornarMotivoTest() {
        SBQQ__Quote__c quote = TestUtils.obterPrimeiraCotacaoEncontrada();
        Account acc = TestUtils.obterPrimeiraContaEncontrada();
        validarDadosDaContaAntesDeSalvarAsAlteracoesDeTela(acc);
        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();

        StaticResourceCalloutMock clienteGetMock = new StaticResourceCalloutMock();
        clienteGetMock.setStaticResource('GetCustomerEmpty');
        multiStaticMock.addRequestMock('callout:Vindi/customers?query=registry_code:40048847054', clienteGetMock);

        StaticResourceCalloutMock clientePostMock = new StaticResourceCalloutMock();
        clientePostMock.setStaticResource('CustomerResourceBadRequest');
        multiStaticMock.addRequestMock('callout:Vindi/customers', clientePostMock);

        Test.setMock(HttpCalloutMock.class, multiStaticMock);

        Test.startTest();
        EnvioDadosBancarioVindiUseCase.Resposta resposta = New EnvioDadosDebitoContaVindiUseCase(obterParametrosParaProcessoDeComunicacaoVindi(quote)).iniciar();
        System.debug(resposta);
        Test.stopTest();

        System.assertEquals('VALIDACAO', resposta.status);

        acc = TestUtils.obterPrimeiraContaEncontrada();
        validarDadosDaContaDepoisDeSalvarAlteracoesDeTela(acc);
        validarQuantidadeEsperadaDeLogsGerado(2);
    }

    @IsTest
    public static void falhaNaIntegracaoDeAtualizacaoDeClienteVindi_DeveAbortarFluxoERetornarMotivoTest() {
        SBQQ__Quote__c quote = TestUtils.obterPrimeiraCotacaoEncontrada();
        Account acc = TestUtils.obterPrimeiraContaEncontrada();
        validarDadosDaContaAntesDeSalvarAsAlteracoesDeTela(acc);

        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();

        StaticResourceCalloutMock clienteGetMock = new StaticResourceCalloutMock();
        clienteGetMock.setStaticResource('GetCustomerResource');
        multiStaticMock.addRequestMock('callout:Vindi/customers?query=registry_code:40048847054', clienteGetMock);

        StaticResourceCalloutMock clientePutMock = new StaticResourceCalloutMock();
        clientePutMock.setStaticResource('CustomerResourceBadRequest');
        multiStaticMock.addRequestMock('callout:Vindi/customers/1000001', clientePutMock);

        Test.setMock(HttpCalloutMock.class, multiStaticMock);

        Test.startTest();
        EnvioDadosBancarioVindiUseCase.Resposta resposta = New EnvioDadosDebitoContaVindiUseCase(obterParametrosParaProcessoDeComunicacaoVindi(quote)).iniciar();
        System.debug(resposta);
        Test.stopTest();

        System.assertEquals('VALIDACAO', resposta.status);

        acc = TestUtils.obterPrimeiraContaEncontrada();
        validarDadosDaContaDepoisDeSalvarAlteracoesDeTela(acc);
        validarQuantidadeEsperadaDeLogsGerado(2);
    }

    @IsTest
    public static void falhaNaIntegracaoDeCriacaoDePerfilPagamentoVindi_DeveAbortarFluxoERetornarMotivoTest() {
        SBQQ__Quote__c quote = TestUtils.obterPrimeiraCotacaoEncontrada();
        Account acc = TestUtils.obterPrimeiraContaEncontrada();

        validarDadosDaContaAntesDeSalvarAsAlteracoesDeTela(acc);

        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();

        StaticResourceCalloutMock clienteGetMock = new StaticResourceCalloutMock();
        clienteGetMock.setStaticResource('GetCustomerResource');
        multiStaticMock.addRequestMock('callout:Vindi/customers?query=registry_code:40048847054', clienteGetMock);

        StaticResourceCalloutMock clientePostMock = new StaticResourceCalloutMock();
        clientePostMock.setStaticResource('PutCustomerResource');
        multiStaticMock.addRequestMock('callout:Vindi/customers/1000001', clientePostMock);

        StaticResourceCalloutMock perfilPagamentoPostMock = new StaticResourceCalloutMock();
        perfilPagamentoPostMock.setStaticResource('Unprocessable422Resource');
        multiStaticMock.addRequestMock('callout:Vindi/payment_profiles', perfilPagamentoPostMock);

        Test.setMock(HttpCalloutMock.class, multiStaticMock);

        Test.startTest();
        EnvioDadosBancarioVindiUseCase.Resposta resposta = New EnvioDadosDebitoContaVindiUseCase(obterParametrosParaProcessoDeComunicacaoVindi(quote)).iniciar();
        Test.stopTest();

        System.assertEquals('VALIDACAO', resposta.status);
        System.assertEquals('propriedade_invalida_nome:mensagem de ajuda |'.trim(), resposta.mensagem.trim());
        acc = TestUtils.obterPrimeiraContaEncontrada();
        validarDadosDaContaComIdVindPreenchido_DepoisDeSalvarAlteracoesDeTela(acc);
        validarQuantidadeEsperadaDeLogsGerado(3);
    }

    @IsTest
    public static void dadosBancariosValidosDeveExecutarTodoOFluxo_E_RetornarMensagemSucessoTest() {
        SBQQ__Quote__c quote = TestUtils.obterPrimeiraCotacaoEncontrada();
        Account acc = TestUtils.obterPrimeiraContaEncontrada();

        validarDadosDaContaAntesDeSalvarAsAlteracoesDeTela(acc);

        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();

        StaticResourceCalloutMock clienteGetMock = new StaticResourceCalloutMock();
        clienteGetMock.setStaticResource('GetCustomerEmpty');
        multiStaticMock.addRequestMock('callout:Vindi/customers?query=registry_code:40048847054', clienteGetMock);

        StaticResourceCalloutMock clientePostMock = new StaticResourceCalloutMock();
        clientePostMock.setStaticResource('PostCustomerResource');
        multiStaticMock.addRequestMock('callout:Vindi/customers', clientePostMock);

        StaticResourceCalloutMock perfilPagamentoPostMock = new StaticResourceCalloutMock();
        perfilPagamentoPostMock.setStaticResource('PostPaymentProfileResource');
        multiStaticMock.addRequestMock('callout:Vindi/payment_profiles', perfilPagamentoPostMock);

        Test.setMock(HttpCalloutMock.class, multiStaticMock);

        Test.startTest();
        EnvioDadosBancarioVindiUseCase.Resposta resposta = New EnvioDadosDebitoContaVindiUseCase(obterParametrosParaProcessoDeComunicacaoVindi(quote)).iniciar();
        Test.stopTest();

        System.assertEquals('SUCESSO', resposta.status);
        Opportunity opp = TestUtils.obterPrimeiraOportunidadeEncontrada();
        System.assertEquals(OpportunityPickListsValues.DEBITO_CONTA, opp.Forma_de_Pagamento__c);
        System.assertEquals('754324', opp.IdVindiPerfilPagamento__c);

        if(opp.Banco__c.equals('itau')){ 
            System.assertEquals('itau', opp.Banco__c);      
            System.assertEquals('2021-12-25', opp.Data_de_Vencimento__c);   
        } else {
            System.assertEquals('2021-12-31', opp.Data_de_Vencimento__c);
            System.assertEquals('itau', opp.Banco__c);
        }
        
        acc = TestUtils.obterPrimeiraContaEncontrada();

        quote = TestUtils.obterPrimeiraCotacaoEncontrada();
        System.assertEquals(OpportunityPickListsValues.DEBITO_CONTA, quote.Forma_de_Pagamento__c);
        System.assertEquals(quote.Dados_Pagamento_Enviado_a_Vindi__c, true);

        validarDadosDaContaComIdVindPreenchido_DepoisDeSalvarAlteracoesDeTela(acc);
        validarQuantidadeEsperadaDeLogsGerado(3);
    }

     private static EnvioDadosBancarioVindiUseCase.ParametrosProcesso obterParametrosParaProcessoDeComunicacaoVindi(SBQQ__Quote__c quote) {
        EnvioDadosBancarioVindiUseCase.ParametrosProcesso requisicao = new EnvioDadosBancarioVindiUseCase.ParametrosProcesso();
        requisicao.banco = 'itau';
        requisicao.agencia = '4020';
        requisicao.conta = '29238-1';
        requisicao.dataVencimentoDebitoConta = '2021-12-31';

        requisicao.quoteId = quote.Id;
        requisicao.nome = 'Zinedine';
        requisicao.sobreNome = 'Zidane';
        requisicao.cpf = '40048847054';
        requisicao.email = 'zizou@madrid.com';
        requisicao.celular = '44912345678';
        requisicao.dataNascimento = '2000-01-01';
        requisicao.cep = '88888888';
        requisicao.logradouro = 'rua das palmeiras';
        requisicao.numero = '1111';
        requisicao.bairro = 'verão';
        requisicao.complemento = 'esquina';
        requisicao.cidade = 'Madrid';
        requisicao.estado = 'CE';
        
        requisicao.incrementaCodigoOptanteBradesco = false;
        requisicao.codigoOptanteBradescoUseCase = new CodigoOptanteBradescoUseCase();

        return requisicao;
    }

    private static void validarDadosDaContaAntesDeSalvarAsAlteracoesDeTela(Account acc) {
        System.assertEquals('Test Account', acc.Name);
        System.assertEquals('email@test.com', acc.Email__c);
        System.assertEquals('47275101033', acc.Numero_do_Documento_1__c);
        System.assertEquals('1990-01-01', String.valueOf(acc.Data_de_Nascimento__c));
        System.assertEquals('Avenida paulista', acc.BillingStreet);
        System.assertEquals('12345678', acc.BillingPostalCode);
        System.assertEquals('São Paulo', acc.BillingCity);
        System.assertEquals('SP', acc.BillingState);
        System.assertEquals('Centro', acc.Bairro__c);
        System.assertEquals('666', acc.Numero_Local__c);
        System.assertEquals('1154430348', acc.Phone);
        System.assertEquals('11990029002', acc.Celular__c);
        System.assertEquals(null, acc.IdFixo__c);
        System.assertEquals(null, acc.IdCelular__c);
    }

    private static void validarDadosDaContaDepoisDeSalvarAlteracoesDeTela(Account acc) {
        System.assertEquals('Zinedine Zidane', acc.Name);
        System.assertEquals('zizou@madrid.com', acc.Email__c);
        System.assertEquals('40048847054', acc.Numero_do_Documento_1__c);
        System.assertEquals('2000-01-01', String.valueOf(acc.Data_de_Nascimento__c));
        System.assertEquals('rua das palmeiras', acc.BillingStreet);
        System.assertEquals('88888888', acc.BillingPostalCode);
        System.assertEquals('Madrid', acc.BillingCity);
        System.assertEquals('CE', acc.BillingState);
        System.assertEquals('verão', acc.Bairro__c);
        System.assertEquals('1111', acc.Numero_Local__c);
        System.assertEquals('1154430348', acc.Phone);
        System.assertEquals('44912345678', acc.Celular__c);
        System.assertEquals('esquina', acc.Complemento__c);
    }

    private static void validarDadosDaContaComIdVindPreenchido_DepoisDeSalvarAlteracoesDeTela(Account acc) {
        validarDadosDaContaDepoisDeSalvarAlteracoesDeTela(acc);
        System.assertEquals('286188', acc.IdFixo__c);
        System.assertEquals('286187', acc.IdCelular__c);
    }

    private static void validarQuantidadeEsperadaDeLogsGerado(Integer quantidadeLogsGerado) {
        List<Log__c> logs = [SELECT Id FROM Log__c];
        System.assertEquals(quantidadeLogsGerado, logs.size());
    }

    private static SBQQ__Quote__c obterCotacao() {
        return [SELECT Id, Forma_de_Pagamento__c, Dados_Pagamento_Enviado_a_Vindi__c, SBQQ__Account__c,SBQQ__Opportunity2__c FROM SBQQ__Quote__c LIMIT 1];
    }
}