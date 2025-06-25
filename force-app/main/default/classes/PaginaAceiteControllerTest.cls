@IsTest
public class PaginaAceiteControllerTest {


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
        request.Name = 'CriaPerfilPagamentoVindi';
        request.Endpoint__c = '/payment_profiles';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'POST';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'Vindi';
        requests.add(request);

        insert requests;


        Account conta = TestUtils.criarConta(false);
        conta.Complemento__c = 'Casa altos';
        insert conta;
        Opportunity opp = TestUtils.criarOportunidade(conta, OpportunityPickListsValues.DEBITO_CONTA, true);
        SBQQ__Quote__c cotacao = TestUtils.criarCotacao(opp, OpportunityPickListsValues.DEBITO_CONTA, true);
        
        List<Product2> produtos = new List<Product2>();
        Product2 basico = TestUtils.criarProdutoBasicoDuplo();
        produtos.add(basico);
        Product2 adesao = TestUtils.criarProdutoTaxaDeAdesao();
        produtos.add(adesao);
        insert produtos;

        List<PricebookEntry> entradasPadrao = new List<PricebookEntry>();
        Id catalogoPadraoId = Test.getStandardPricebookId();

        PricebookEntry priceBookBasico = TestUtils.criarPricebookEntry(catalogoPadraoId, basico, 300.50);
        entradasPadrao.add(priceBookBasico);

        PricebookEntry priceBookAdesao = TestUtils.criarPricebookEntry(catalogoPadraoId, adesao, 100);
        entradasPadrao.add(priceBookAdesao);

        insert entradasPadrao;

        List<SBQQ__QuoteLine__c> linhasCotacao = new List<SBQQ__QuoteLine__c>();
        linhasCotacao.add(TestUtils.criarLinhaDeCotacao(cotacao, basico, priceBookBasico, 7));
        linhasCotacao.add(TestUtils.criarLinhaDeCotacao(cotacao, adesao, priceBookAdesao, 1));
        insert linhasCotacao;
    }

    @IsTest
    public static void obterInformacoesDoProcessoDeAssinaturaDoClienteTest() {
        SBQQ__Quote__c cotacao = TestUtils.obterPrimeiraCotacaoEncontrada();
        String PaginaAceiteDTO = PaginaAceiteController.obterInformacoesDoProcessoDeAssinaturaDoCliente(cotacao.Id);
        PaginaAceiteController.PaginaAceiteDTO dto = (PaginaAceiteController.PaginaAceiteDTO) JSON.deserialize(PaginaAceiteDTO, PaginaAceiteController.PaginaAceiteDTO.class);
        for(PaginaAceiteController.DetalhesAssinaturaDTO ass : dto.detalhesAssinatura) {
            if(ass.produtoAdesao) {
                System.assertEquals('R$ 100', ass.valorTotal);
                System.assertEquals('R$ 100', ass.totalAdesao);
                System.assertEquals('Taxa de Adesão', ass.planoContratado);
            } else {
                System.assertEquals('R$ 2.103,5', ass.valorTotal);
                System.assertEquals('R$ 175,29', ass.valorMensal);
                System.assertEquals('Básico Duplo', ass.planoContratado);
                System.assertEquals('7', ass.numeroDiariasContratadas);
            }
        }
        System.assertEquals('R$ 2.203,5', dto.totalGeral);
        System.assertEquals('Test', dto.dadosCadastrais.nome);
        System.assertEquals('Account', dto.dadosCadastrais.sobreNome);
        System.assertEquals('666', dto.dadosCadastrais.numero);
        System.assertEquals('Avenida paulista', dto.dadosCadastrais.logradouro);
        System.assertEquals('SP', dto.dadosCadastrais.estado);
        System.assertEquals('email@test.com', dto.dadosCadastrais.email);
        System.assertEquals('1990-01-01', dto.dadosCadastrais.dataNascimento);
        System.assertEquals('472.751.010-33', dto.dadosCadastrais.numeroDocumento);
        System.assertEquals('Casa altos', dto.dadosCadastrais.complemento);
        System.assertEquals('São Paulo', dto.dadosCadastrais.cidade);
        System.assertEquals('12345678', dto.dadosCadastrais.cep);
        System.assertEquals('11990029002', dto.dadosCadastrais.celular);
        System.assertEquals('Centro', dto.dadosCadastrais.bairro);
    }

    @IsTest
    public static void deveGerarLogsAoOcorrerExcecaoNaObtencaoDeInformacoesDoProcessoDeAssinaturaDoClienteTest() {
        String cotacaoIdInexistente = 'a0z050000001ZKQAA2';
        String PaginaAceiteDTO = PaginaAceiteController.obterInformacoesDoProcessoDeAssinaturaDoCliente(cotacaoIdInexistente);
        PaginaAceiteController.PaginaAceiteDTO dto = (PaginaAceiteController.PaginaAceiteDTO) JSON.deserialize(PaginaAceiteDTO, PaginaAceiteController.PaginaAceiteDTO.class);

        List<Log__c> logs = [SELECT Id FROM Log__c];
        System.assertEquals(1, logs.size());
    }

    @IsTest
    public static void enviarDadosBancariosTest() {

        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();

        StaticResourceCalloutMock clienteGetMock = new StaticResourceCalloutMock();
        clienteGetMock.setStaticResource('GetCustomerEmpty');
        multiStaticMock.addRequestMock('callout:Vindi/customers?query=registry_code:24537878029&sort_by=created_at&sort_order=desc', clienteGetMock);

        StaticResourceCalloutMock clientePostMock = new StaticResourceCalloutMock();
        clientePostMock.setStaticResource('PostCustomerResource');
        multiStaticMock.addRequestMock('callout:Vindi/customers', clientePostMock);

        StaticResourceCalloutMock perfilPagamentoPostMock = new StaticResourceCalloutMock();
        perfilPagamentoPostMock.setStaticResource('PostPaymentProfileResource');
        multiStaticMock.addRequestMock('callout:Vindi/payment_profiles', perfilPagamentoPostMock);

        StaticResourceCalloutMock perfilPagamentoVerificacaoPostMock = new StaticResourceCalloutMock();
        perfilPagamentoVerificacaoPostMock.setStaticResource('PostPaymentProfileVerifySuccessResource');
        multiStaticMock.addRequestMock('callout:Vindi/payment_profiles/754324/verify', perfilPagamentoVerificacaoPostMock);

        Test.setMock(HttpCalloutMock.class, multiStaticMock);


        SBQQ__Quote__c cotacao = TestUtils.obterPrimeiraCotacaoEncontrada();
        String mock = '{"chavePublicaVindi":"_qlQByk4IPP9QkNNIDys2vuQVtxHL_YKeV2h4t1z91U","clienteFidelizado":true,"dadosCadastrais":{"bairro":"Parque Brasília","celular":"11986498428","cep":"28055240","cidade":"Campos dos Goytacazes","complemento":"","numeroDocumento":"24537878029","dataNascimento":"1950-09-21","email":"gabrielmagelo@gmail.com","estado":"RJ","logradouro":"Rua Eudóxio de Brito Falcão","nome":"Tiago","numero":"111","sobreNome":"Rocha"},"dadosPagamento":{"tipoPagamento":"Debito em Conta","banco":"caixa","contaCorrente":"09390668","agencia":"4316","dataDoProvavelVencimento":"2022-02-10","codigoOperacao":"121"},"endpointTokenizacao":"https://sandbox-app.vindi.com.br/api/v1/public/payment_profiles","mensagemCobrancaValidacaoDadosBancarios":"Um valor de R$ 0,50 será cobrado para validação dos dados bancários","totalGeral":"R$ 3.557,4","quoteId":"a0z050000001c1e"}';
        PaginaAceiteController.PaginaAceiteDTO dto = (PaginaAceiteController.PaginaAceiteDTO)Json.deserialize(mock.replace('a0z050000001c1e', cotacao.Id), PaginaAceiteController.PaginaAceiteDTO.class);

        Test.startTest();
        PaginaAceiteController.RespostaDTO resposta = PaginaAceiteController.enviarDadosBancarios(dto);
        Test.stopTest();

        cotacao = TestUtils.obterPrimeiraCotacaoEncontrada();
        System.assertEquals(cotacao.Dados_Pagamento_Enviado_a_Vindi__c, true);
        System.assertEquals('SUCESSO', resposta.status);
        List<Log__c> logs = [SELECT Dados_Requisicao__c, Endpoint__c FROM Log__c];
        for(Log__c l : logs){
            if(l.Endpoint__c == 'callout:Vindi/customers'){
                System.assert(l.Dados_Requisicao__c.Contains('"bank_debit.caixa.operation":"121"'));
            }
        }
    }
    
    @IsTest
    public static void enviarDadosBancariosBancoDoBrasilTest() {

        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();

        StaticResourceCalloutMock clienteGetMock = new StaticResourceCalloutMock();
        clienteGetMock.setStaticResource('GetCustomerEmpty');
        multiStaticMock.addRequestMock('callout:Vindi/customers?query=registry_code:24537878029&sort_by=created_at&sort_order=desc', clienteGetMock);

        StaticResourceCalloutMock clientePostMock = new StaticResourceCalloutMock();
        clientePostMock.setStaticResource('PostCustomerResource');
        multiStaticMock.addRequestMock('callout:Vindi/customers', clientePostMock);

        StaticResourceCalloutMock perfilPagamentoPostMock = new StaticResourceCalloutMock();
        perfilPagamentoPostMock.setStaticResource('PostPaymentProfileResource');
        multiStaticMock.addRequestMock('callout:Vindi/payment_profiles', perfilPagamentoPostMock);

        StaticResourceCalloutMock perfilPagamentoVerificacaoPostMock = new StaticResourceCalloutMock();
        perfilPagamentoVerificacaoPostMock.setStaticResource('PostPaymentProfileVerifySuccessResource');
        multiStaticMock.addRequestMock('callout:Vindi/payment_profiles/754324/verify', perfilPagamentoVerificacaoPostMock);

        Test.setMock(HttpCalloutMock.class, multiStaticMock);


        SBQQ__Quote__c cotacao = TestUtils.obterPrimeiraCotacaoEncontrada();
        String mock = '{"chavePublicaVindi":"_qlQByk4IPP9QkNNIDys2vuQVtxHL_YKeV2h4t1z91U","clienteFidelizado":true,"dadosCadastrais":{"bairro":"Parque Brasília","celular":"11986498428","cep":"28055240","cidade":"Campos dos Goytacazes","complemento":"","numeroDocumento":"24537878029","dataNascimento":"1950-09-21","email":"gabrielmagelo@gmail.com","estado":"RJ","logradouro":"Rua Eudóxio de Brito Falcão","nome":"Tiago","numero":"111","sobreNome":"Rocha"},"dadosPagamento":{"tipoPagamento":"Debito em Conta","banco":"banco_do_brasil","contaCorrente":"09390668","agencia":"4316","dataDoProvavelVencimento":"2022-02-10"},"endpointTokenizacao":"https://sandbox-app.vindi.com.br/api/v1/public/payment_profiles","mensagemCobrancaValidacaoDadosBancarios":"Um valor de R$ 0,50 será cobrado para validação dos dados bancários","totalGeral":"R$ 3.557,4","quoteId":"a0z050000001c1e"}';
        PaginaAceiteController.PaginaAceiteDTO dto = (PaginaAceiteController.PaginaAceiteDTO)Json.deserialize(mock.replace('a0z050000001c1e', cotacao.Id), PaginaAceiteController.PaginaAceiteDTO.class);
        Test.startTest();
        PaginaAceiteController.RespostaDTO resposta = PaginaAceiteController.enviarDadosBancarios(dto);
        Test.stopTest();
        cotacao = TestUtils.obterPrimeiraCotacaoEncontrada();
        System.assertEquals(cotacao.Dados_Pagamento_Enviado_a_Vindi__c, true);
        System.assertEquals('SUCESSO', resposta.status);
        List<Log__c> logs = [SELECT Dados_Requisicao__c, Endpoint__c FROM Log__c];
        for(Log__c l : logs){
            if(l.Endpoint__c == 'callout:Vindi/customers'){
                System.assert(l.Dados_Requisicao__c.Contains('"bank_debit.banco_do_brasil.reference":"000000024537878029"'));
            }
        }
    }

    //@IsTest
    public static void deveGerarLogsAoOcorrerExcecaoNoEnvioDeDadosBancariosTest() {

        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();

        StaticResourceCalloutMock clienteGetMock = new StaticResourceCalloutMock();
        clienteGetMock.setStaticResource('GetCustomerEmpty');
        clienteGetMock.setStatusCode(500);
        multiStaticMock.addRequestMock('callout:Vindi/customers?query=registry_code:24537878029&sort_by=created_at&sort_order=desc', clienteGetMock);

        Test.setMock(HttpCalloutMock.class, multiStaticMock);


        SBQQ__Quote__c cotacao = TestUtils.obterPrimeiraCotacaoEncontrada();
        String mock = '{"chavePublicaVindi":"_qlQByk4IPP9QkNNIDys2vuQVtxHL_YKeV2h4t1z91U","clienteFidelizado":true,"dadosCadastrais":{"bairro":"Parque Brasília","celular":"11986498428","cep":"28055240","cidade":"Campos dos Goytacazes","complemento":"","numeroDocumento":"24537878029","dataNascimento":"1950-09-21","email":"gabrielmagelo@gmail.com","estado":"RJ","logradouro":"Rua Eudóxio de Brito Falcão","nome":"Tiago","numero":"111","sobreNome":"Rocha"},"dadosPagamento":{"nomeTitularCartao":"Nome Impresso","numeroCartao":"1222112212121212","validadeCartao":"2021-10","codigoSegurancaCartao":"121","tipoPagamento":"Cartão de Crédito"}, "endpointTokenizacao":"https://sandbox-app.vindi.com.br/api/v1/public/payment_profiles","mensagemCobrancaValidacaoDadosBancarios":"Um valor de R$ 0,50 será cobrado para validação dos dados bancários","totalGeral":"R$ 3.557,4","quoteId":"a0z050000001c1e"}';
        PaginaAceiteController.PaginaAceiteDTO dto = (PaginaAceiteController.PaginaAceiteDTO)Json.deserialize(mock.replace('a0z050000001c1e', cotacao.Id), PaginaAceiteController.PaginaAceiteDTO.class);
        
        Test.startTest();
        PaginaAceiteController.RespostaDTO resposta = PaginaAceiteController.enviarDadosBancarios(dto);
        Test.stopTest();

        List<Log__c> logs = [SELECT Id FROM Log__c];
        System.assertEquals(1, logs.size());
    }

    @isTest
    public static void erroAoAtualizarContaEContatoAntesDaIntegracaoTest(){
        Account conta = TestUtils.criarConta(false);
        conta.Email__c = 'gabrielmagelo@gmail.com';
        conta.Numero_do_Documento_1__c = '86780558800';
        insert conta;

        SBQQ__Quote__c cotacao = TestUtils.obterPrimeiraCotacaoEncontrada();
        String mock = '{"chavePublicaVindi":"_qlQByk4IPP9QkNNIDys2vuQVtxHL_YKeV2h4t1z91U","clienteFidelizado":true,"dadosCadastrais":{"bairro":"Parque Brasília","celular":"11986498428","cep":"28055240","cidade":"Campos dos Goytacazes","complemento":"","numeroDocumento":"24537878029","dataNascimento":"1950-09-21","email":"gabrielmagelo@gmail.com","estado":"RJ","logradouro":"Rua Eudóxio de Brito Falcão","nome":"Tiago","numero":"111","sobreNome":"Rocha"},"dadosPagamento":{"tipoPagamento":"Debito em Conta","banco":"caixa","contaCorrente":"09390668","agencia":"4316","dataVencimentoDebitoConta":"2022-02-10","codigoOperacao":"121"},"endpointTokenizacao":"https://sandbox-app.vindi.com.br/api/v1/public/payment_profiles","mensagemCobrancaValidacaoDadosBancarios":"Um valor de R$ 0,50 será cobrado para validação dos dados bancários","totalGeral":"R$ 3.557,4","quoteId":"a0z050000001c1e"}';

        PaginaAceiteController.PaginaAceiteDTO dto = (PaginaAceiteController.PaginaAceiteDTO)Json.deserialize(mock.replace('a0z050000001c1e', cotacao.Id), PaginaAceiteController.PaginaAceiteDTO.class);

        Test.startTest();
        PaginaAceiteController.RespostaDTO resposta = PaginaAceiteController.atualizaContaEContatoAntesDaIntegracao(dto);
        Test.stopTest();

        System.debug('mensagem >>>' +resposta.mensagem);
        
        Log__c log = [SELECT Tipo__c, Excecao__c FROM Log__c WHERE Tipo__c =: LogTipo.EXCECAO];
        System.assert(log != null, 'Deveria existir um log de exceção.' );

        System.assertEquals('EXCECAO', resposta.status, 'O status da resposta deveria ser exceção.');   
        System.assertEquals('Ocorreu um erro ao acessar o servidor: Já existe uma Conta para o email informado!', resposta.mensagem, 'A mensagem da resposta deveria ser essa.');   
    }
    
    @isTest
    public static void sucessoAoAtualizarContaEContatoAntesDaIntegracaoTest(){

        SBQQ__Quote__c cotacao = TestUtils.obterPrimeiraCotacaoEncontrada();
        String mock = '{"chavePublicaVindi":"_qlQByk4IPP9QkNNIDys2vuQVtxHL_YKeV2h4t1z91U","clienteFidelizado":true,"dadosCadastrais":{"bairro":"Parque Brasília","celular":"11986498428","cep":"28055240","cidade":"Campos dos Goytacazes","complemento":"","numeroDocumento":"24537878029","dataNascimento":"1950-09-21","email":"gabrielmagelo@gmail.com","estado":"RJ","logradouro":"Rua Eudóxio de Brito Falcão","nome":"Tiago","numero":"111","sobreNome":"Rocha"},"dadosPagamento":{"tipoPagamento":"Debito em Conta","banco":"caixa","contaCorrente":"09390668","agencia":"4316","dataVencimentoDebitoConta":"2022-02-10","codigoOperacao":"121"},"endpointTokenizacao":"https://sandbox-app.vindi.com.br/api/v1/public/payment_profiles","mensagemCobrancaValidacaoDadosBancarios":"Um valor de R$ 0,50 será cobrado para validação dos dados bancários","totalGeral":"R$ 3.557,4","quoteId":"a0z050000001c1e"}';

        PaginaAceiteController.PaginaAceiteDTO dto = (PaginaAceiteController.PaginaAceiteDTO)Json.deserialize(mock.replace('a0z050000001c1e', cotacao.Id), PaginaAceiteController.PaginaAceiteDTO.class);

        Test.startTest();
        PaginaAceiteController.RespostaDTO resposta = PaginaAceiteController.atualizaContaEContatoAntesDaIntegracao(dto);
        Test.stopTest();

        Account conta = TestUtils.obterPrimeiraContaEncontrada();

        System.assertEquals(conta.BillingCity, 'Campos dos Goytacazes', 'Deveria ter atualizado a cidade');
        System.assertEquals('SUCESSO', resposta.status, 'O status da resposta deveria ser sucesso.');   
    }

    @isTest
    public static void cenarioDeExcecaoTest(){
        PaginaAceiteController.PaginaAceiteDTO pagina = new PaginaAceiteController.PaginaAceiteDTO();

        Test.startTest();
        PaginaAceiteController.RespostaDTO resposta = PaginaAceiteController.atualizaContaEContatoAntesDaIntegracao(pagina);
        Test.stopTest();

        Log__c log = [SELECT Tipo__c, Excecao__c FROM Log__c WHERE Tipo__c =: LogTipo.EXCECAO];
        System.assert(log != null, 'Deveria existir um log de exceção.' );

        System.assertEquals('EXCECAO', resposta.status, 'O status da resposta deveria ser exceção.');   
        System.assert(resposta.mensagem != null, 'A mensagem da resposta não deveria ser nula.');
    }
}