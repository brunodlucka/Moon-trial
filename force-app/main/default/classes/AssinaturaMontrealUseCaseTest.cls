@isTest
public class AssinaturaMontrealUseCaseTest {

    @testSetup
    public static void criarDadosTest() {
        Product2 basico = TestUtils.criarProdutoBasicoDuplo();
        insert basico;
        PricebookEntry bookBasico = TestUtils.criarPricebookEntry(Test.getStandardPricebookId(), basico, 300.90);
        insert bookBasico;
        Id pricebookId = Test.getStandardPricebookId();
        Pricebook2 standardPricebook = new Pricebook2(
            Id = pricebookId,
            IsActive = true
        );
        update standardPricebook;
    }

    private static AssinaturaMontrealUseCase.Request criarAssinaturaRequest(Account conta) {
        AssinaturaMontrealUseCase.Request req = new AssinaturaMontrealUseCase.Request();
        req.assinaturaRequest = new AssinaturaMontrealUseCase.AssinaturaRequest();

        req.assinaturaRequest.dadosCliente = new AssinaturaMontrealUseCase.DadosCliente();
        req.dadosCliente.nomeCompleto      = conta.Name;
        req.dadosCliente.email             = conta.Email__c;
        req.dadosCliente.cpf               = conta.Numero_do_Documento_1__c;
        req.dadosCliente.dataNascimento    = conta.Data_de_Nascimento__c;
        req.dadosCliente.celular           = conta.Celular__c;
        req.dadosCliente.cep               = conta.BillingPostalCode;
        req.dadosCliente.endereco          = conta.BillingStreet;
        req.dadosCliente.numero            = conta.Numero_Local__c;
        req.dadosCliente.bairro            = conta.Bairro__c;
        req.dadosCliente.cidade            = conta.BillingCity;
        req.dadosCliente.estado            = conta.BillingState;
        req.dadosCliente.pais              = 'BR';
        req.dadosCliente.complemento       = conta.Extensao__c;
        req.dadosCliente.codigo_IBGE_c     = conta.Codigo_IBGE__c;

        req.assinaturaRequest.dadosProduto = new AssinaturaMontrealUseCase.DadosProduto();
        req.dadosProduto.idPriceBook        = Test.getStandardPricebookId();
        req.dadosProduto.idProduto          = [SELECT Id FROM Product2 LIMIT 1].Id;
        req.dadosProduto.quantidadeDiarias  = 1;
        req.dadosProduto.fidelizacaoCliente = true;
        req.dadosProduto.idCupom            = null;

        req.assinaturaRequest.idCarrinho = conta.Id_Vindi__c;

        return req;
    }

    private static void popularDadosOrigemSite(AssinaturaMontrealUseCase.Request req) {
        req.assinaturaRequest.dadosOrigem = new AssinaturaMontrealUseCase.DadosOrigem();
        req.dadosOrigem.codigoParceiro = '0';
        req.dadosOrigem.codigoVendedor = '0';
        req.dadosOrigem.codigoOrigem   = 'SITE';
        req.dadosOrigem.codigoFilial   = 'ONLINE';
    }

    private static void popularDadosOrigemParceiroExterno(AssinaturaMontrealUseCase.Request req) {
        req.assinaturaRequest.dadosOrigem = new AssinaturaMontrealUseCase.DadosOrigem();
        req.dadosOrigem.codigoParceiro = 'SICOOB';
        req.dadosOrigem.codigoVendedor = 'm1353';
        req.dadosOrigem.codigoOrigem   = 'Parceiro Externo';
        req.dadosOrigem.codigoFilial   = 'SICOOB_PA1';
    }

    private static void popularTipoDePagamento(AssinaturaMontrealUseCase.Request req, Integer tipoPagamento, Integer parcelas) {
        req.assinaturaRequest.formaPagamento = new AssinaturaMontrealUseCase.FormaPagamento();
        req.formaPagamento.tipoPagamento = tipoPagamento;
        req.formaPagamento.parcelas      = parcelas;
    }

    private static RestRequest criarRequestPadrao() {
        RestRequest request = new RestRequest();
        request.httpMethod = 'POST';
        request.addHeader('Content-Type', 'application/json');
        request.requestUri = '/services/apexrest/montreal/assinatura/';
        
        return request;
    }

   @isTest
    public static void deveRetornarErroQuandoCpfNaoInformado() {
        Account conta = TestUtils.criarConta(false);
        Contact contato = TestUtils.criarContato(conta, false);

        conta.Numero_do_Documento_1__c = '';
        
        AssinaturaMontrealUseCase.Request req = criarAssinaturaRequest(conta);

        RestContext.request = criarRequestPadrao();
        RestContext.response = new RestResponse();

        Test.startTest();
        AssinaturaMontrealUseCase.Response assinaturaResponse = new AssinaturaMontrealUseCase().iniciar(req);
        Test.stopTest();

        System.assertEquals(false, assinaturaResponse.sucesso);
        System.assertEquals('Erro: Necessário informar um CPF.', assinaturaResponse.mensagem);
    }
    
     @isTest
     public static void deveRetornarErroQuandoCupomInvalido() {
        Account conta = TestUtils.criarConta(false);
        Contact contato = TestUtils.criarContato(conta, false);

        Product2 produtoBlackDuplo = TestUtils.criarProdutoBlackDuplo();
        insert produtoBlackDuplo;

        Cupom__c cupom = new Cupom__c();
        cupom.Qntde_desconto__c = 10;
        cupom.ProdutosPermitidos__c = 'Taxa de Adesão;' + produtoBlackDuplo.Name;
        insert cupom;
        
        RestContext.request = criarRequestPadrao();
        RestContext.response = new RestResponse();

        AssinaturaMontrealUseCase.Request req = criarAssinaturaRequest(conta);
        req.dadosProduto.idCupom= cupom.Id;

        Test.startTest();
        AssinaturaMontrealUseCase.Response assinaturaResponse = new AssinaturaMontrealUseCase().iniciar(req);
        Test.stopTest();

        System.assertEquals(false, assinaturaResponse.sucesso, 'Deveria retornar sucesso false');
        System.assertEquals('O cupom escolhido é inválido para esse produto! Por favor, escolha outro cupom para prosseguir.', assinaturaResponse.mensagem, 'Mensagem de erro de cupom inválido');
     }

    @isTest
    public static void envioDeDadosValidosPelaMontrealDeveGerarContaContatoOportunidadeECotacaoTest() {
        RestContext.request = criarRequestPadrao();
        RestContext.response = new RestResponse();

        Product2 produtoBasico = [SELECT Id FROM Product2];
        String payload = '{"assinaturaRequest":{"dadosProduto":{"quantidadeDiarias":18,"idProduto":"01t050000018VYcAAM","idPriceBook":"01s4x000007IXQ1AAO","idCupom":null,"fidelizacaoCliente":true},"dadosCliente":{"pais":"BR","numero":"125","nomeCompleto":"Gabriel Teste 32 AssinaturaMontrealUseCase","estado":"RJ","endereco":"Rua Eudóxio de Brito Falcão","email":"gabrieltesteint32@teste.com","dataNascimento":"1995-05-19","cpf":"98623302109","complemento":"casa","cidade":"Campos dos Goytacazes","cep":"28055240","celular":"22999999972","bairro":"Nova Brasília", "formaPagamento":{"tipoPagamento":0,"parcelas":1,"provavelVencimento":"2026-01-20"}}}}';
        payload = payload.replace('01s4x000007IXQ1AAO', Test.getStandardPricebookId());
        payload = payload.replace('01t050000018VYcAAM', produtoBasico.Id);

        Test.startTest();
        AssinaturaMontrealUseCase.Request assinaturaRequest = (AssinaturaMontrealUseCase.Request) JSON.deserialize(payload, AssinaturaMontrealUseCase.Request.class);
        AssinaturaMontrealUseCase.Response assinaturaResponse = new AssinaturaMontrealUseCase().iniciar(assinaturaRequest);
        Test.stopTest();

        Account conta = [SELECT Id FROM Account WHERE Name =: 'Gabriel Teste 32 AssinaturaMontrealUseCase'];
        Contact contato = [SELECT Id FROM Contact WHERE Email =: 'gabrieltesteint32@teste.com'];
        Opportunity opp = [SELECT Id FROM Opportunity WHERE Name =: 'Gabriel Teste 32 AssinaturaMontrealUseCase'];
        SBQQ__Quote__c cotacao = [SELECT Id FROM SBQQ__Quote__c WHERE SBQQ__PricebookId__c =: Test.getStandardPricebookId() AND SBQQ__Account__r.Name =: 'Gabriel Teste 32 AssinaturaMontrealUseCase'];

        System.assert(conta != null, 'Deveria ter cadastrado uma conta com este nome');
        System.assert(contato != null, 'Deveria ter cadastrado um contato com este email');
        System.assert(opp != null, 'Deveria ter cadastrado uma oportunidade com este nome');
        System.assert(cotacao != null, 'Deveria ter cadastrado uma cotação com este Id de Pricebook');
        System.assertequals(AssinaturaMontrealUseCase.MENSAGEM_SUCESSO, assinaturaResponse.mensagem, 'Deveria ter retornado uma mensagem de sucesso');

        Log__c log = [SELECT Id FROM Log__c WHERE Tipo__c =: LogTipo.INTEGRACAO_SITE_MONTREAL];
        System.assert(log != null);
        System.assertequals(true, assinaturaResponse.sucesso, 'Deveria ter retornado sucesso igual a true');
    }

    @isTest
    public static void contaExistenteDeveGerarOportunidadeECotacaoTest() {
        RestContext.request = criarRequestPadrao();
        RestContext.response = new RestResponse();
        
        Product2 produtoBasico = [SELECT Id FROM Product2];
        String payload = '{"assinaturaRequest":{"dadosProduto":{"quantidadeDiarias":18,"idProduto":"01t050000018VYcAAM","idPriceBook":"01s4x000007IXQ1AAO","idCupom":null,"fidelizacaoCliente":true},"dadosCliente":{"pais":"BR","numero":"125","nomeCompleto":"Test Account 2","estado":"RJ","endereco":"Rua Eudóxio de Brito Falcão","email":"gabrieltesteint32@teste.com","dataNascimento":"1995-05-19","cpf":"98623302109","complemento":"casa","cidade":"Campos dos Goytacazes","cep":"28055240","celular":"22999999972","bairro":"Nova Brasília", "formaPagamento":{"tipoPagamento":0,"parcelas":1,"provavelVencimento":"2026-01-20"}}}}';
        payload = payload.replace('01s4x000007IXQ1AAO', Test.getStandardPricebookId());
        payload = payload.replace('01t050000018VYcAAM', produtoBasico.Id);

        AssinaturaMontrealUseCase.Request assinaturaRequest = (AssinaturaMontrealUseCase.Request) JSON.deserialize(payload, AssinaturaMontrealUseCase.Request.class);
        Test.startTest();
        AssinaturaMontrealUseCase.Response assinaturaResponse = new AssinaturaMontrealUseCase().iniciar(assinaturaRequest);
        Test.stopTest();

        Account conta = [SELECT Id FROM Account WHERE Name =: 'Test Account 2'];
        System.debug('Conta que deveria ter sido atualizada após receber o payload: ' + conta);

        Contact contato = [SELECT Id FROM Contact WHERE AccountId =: conta.Id];
        Opportunity oportunidade = [SELECT Id FROM Opportunity WHERE AccountId =: conta.Id];
        SBQQ__Quote__c cotacao = [SELECT Id FROM SBQQ__Quote__c WHERE SBQQ__Account__r.Id =: conta.Id];
        
        System.assert(conta != null, 'Deveria ter cadastrado uma conta com este nome');
        System.assert(contato != null, 'Deveria ter cadastrado um contato com este Id da Conta');
        System.assert(oportunidade != null, 'Deveria ter cadastrado uma oportunidade com este Id da Conta');
        System.assert(cotacao != null, 'Deveria ter cadastrado uma cotação com este Id da Conta');
        System.assertequals(AssinaturaMontrealUseCase.MENSAGEM_SUCESSO, assinaturaResponse.mensagem, 'Deveria ter retornado uma mensagem de sucesso');

        Log__c log = [SELECT Id FROM Log__c WHERE Tipo__c =: LogTipo.INTEGRACAO_SITE_MONTREAL];
        System.assert(log != null);
        System.assertequals(true, assinaturaResponse.sucesso, 'Deveria ter retornado sucesso igual a true');
    }

    @isTest
    public static void oppExistenteEmAnaliseDeCreditoOuPendenteOuValidacaoDadosBancariosDeveRetornarMensagemTest() {
        RestContext.request = criarRequestPadrao();
        RestContext.response = new RestResponse();

        Account conta = TestUtils.criarConta(true);
        Contact contato = TestUtils.criarContato(conta, true);
        Opportunity oportunidade = TestUtils.criarOportunidadeEmAnaliseDeCredito(conta.Id, contato, true);
        List<Opportunity> oportunidades = [SELECT Id FROM Opportunity];
        System.assertEquals(1, oportunidades.size(), 'Deveria ter somente uma oportunidade');
        Product2 produtoBasico = [SELECT Id FROM Product2];

        String payload = '{"assinaturaRequest": {"dadosProduto":{"quantidadeDiarias":18,"idProduto":"01t050000018VYcAAM","idPriceBook":"01s4x000007IXQ1AAO","idCupom":null,"fidelizacaoCliente":true},"dadosCliente":{"pais":"BR","numero":"666","nomeCompleto":"Test Account","estado":"SP","endereco":"Avenida paulista","email":"email@test.com","dataNascimento":"1990-01-01","cpf":"47275101033","complemento":"casa","cidade":"São Paulo","cep":"28055240","celular":"11990029002","bairro":"Centro", "formaPagamento":{"tipoPagamento":0,"parcelas":1,"provavelVencimento":"2026-01-20"}}}}';
        payload = payload.replace('01s4x000007IXQ1AAO', Test.getStandardPricebookId());
        payload = payload.replace('01t050000018VYcAAM', produtoBasico.Id);
        
        AssinaturaMontrealUseCase.Request assinaturaRequest = (AssinaturaMontrealUseCase.Request) JSON.deserialize(payload, AssinaturaMontrealUseCase.Request.class);
        Test.startTest();
        AssinaturaMontrealUseCase.Response assinaturaResponse = new AssinaturaMontrealUseCase().iniciar(assinaturaRequest);
        System.debug('Assinatura Response: ' + assinaturaResponse);
        Test.stopTest();

        System.assertequals(AssinaturaMontrealUseCase.MENSAGEM_ANALISE_DE_CREDITO, assinaturaResponse.mensagem, 'Deveria ter retornado uma mensagem informando que já existe uma oportunidade em análise de crédito');
        oportunidades = [SELECT Id FROM Opportunity];
        System.assertEquals(1, oportunidades.size(), 'Não deveria ter criado uma nova oportunidade');

        Log__c log = [SELECT Id FROM Log__c WHERE Tipo__c =: LogTipo.INTEGRACAO_SITE_MONTREAL];
        System.assert(log != null);
    }

    @isTest
    public static void oppExistenteEmFaseDiferenteDeAnaliseDeCreditoOuPendenteOuValidacaoDadosBancariosDeveGerarNovaOppECotacaoTest() {
        RestContext.request = criarRequestPadrao();
        RestContext.response = new RestResponse();

        Account conta = TestUtils.criarConta(true);
        System.debug('Conta no momento que foi criada: ' + conta);
        Contact contato = TestUtils.criarContato(conta, true);
        Opportunity oportunidade = TestUtils.criarOportunidade(conta, contato, OpportunityPickListsValues.DEBITO_CONTA, true);
        List<Opportunity> oportunidades = [SELECT Id FROM Opportunity];
        System.assertEquals(1, oportunidades.size(), 'Deveria ter somente uma oportunidade');
        Product2 produtoBasico = [SELECT Id FROM Product2];

        String payload = '{"assinaturaRequest": {"dadosProduto":{"quantidadeDiarias":18,"idProduto":"01t050000018VYcAAM","idPriceBook":"01s4x000007IXQ1AAO","idCupom":null,"fidelizacaoCliente":true},"dadosCliente":{"pais":"BR","numero":"123","nomeCompleto":"Test Account 2","estado":"RJ","endereco":"Rua São Bento","email":"emailatualizado@test.com","dataNascimento":"1990-01-02","cpf":"47275101033","complemento":"casa","cidade":"Rio de Janeiro","cep":"20090010","celular":"11990029001","bairro":"Centro", "formaPagamento":{"tipoPagamento":0,"parcelas":1,"provavelVencimento":"2026-01-20"}}}}';
        payload = payload.replace('01s4x000007IXQ1AAO', Test.getStandardPricebookId());
        payload = payload.replace('01t050000018VYcAAM', produtoBasico.Id);

        AssinaturaMontrealUseCase.Request assinaturaRequest = (AssinaturaMontrealUseCase.Request) JSON.deserialize(payload, AssinaturaMontrealUseCase.Request.class);
        AssinaturaMontrealUseCase.Response assinaturaResponse = new AssinaturaMontrealUseCase().iniciar(assinaturaRequest);

        Account contaAtualizada = [SELECT Id, Name, Email__c, Numero_do_Documento_1__c, Celular__c, Data_de_Nascimento__c, BillingPostalCode, BillingStreet, BillingCity, BillingState, BillingCountry, Bairro__c, Numero_Local__c, Complemento__c FROM Account];
        System.debug('Conta que deveria ter sido atualizada após receber o payload: ' + contaAtualizada);
        System.assert(contaAtualizada != null, 'Devia ter atualizado a conta');
        System.assert(contaAtualizada.Name == 'Test Account 2', 'Devia ter atualizado a conta');
        System.assert(contaAtualizada.Email__c == 'emailatualizado@test.com', 'Devia ter atualizado a conta');
        System.assert(contaAtualizada.Numero_do_Documento_1__c == '47275101033', 'Devia ter atualizado a conta');
        System.assert(contaAtualizada.Celular__c == '11990029001', 'Devia ter atualizado a conta');
        System.assert(contaAtualizada.Data_de_Nascimento__c == Date.valueOf('1990-01-02'), 'Devia ter atualizado a conta');
        System.assert(contaAtualizada.BillingPostalCode == '20090010', 'Devia ter atualizado a conta');
        System.assert(contaAtualizada.BillingStreet == 'Rua São Bento', 'Devia ter atualizado a conta');
        System.assert(contaAtualizada.BillingCity == 'Rio de Janeiro', 'Devia ter atualizado a conta');
        System.assert(contaAtualizada.BillingState == 'RJ', 'Devia ter atualizado a conta');
        System.assert(contaAtualizada.BillingCountry == 'BR', 'Devia ter atualizado a conta');
        System.assert(contaAtualizada.Bairro__c == 'Centro', 'Devia ter atualizado a conta');
        System.assert(contaAtualizada.Numero_Local__c == '123', 'Devia ter atualizado a conta');
        System.assert(contaAtualizada.Complemento__c == 'casa', 'Devia ter atualizado a conta');

        Contact contatoAtualizado = [SELECT Id, FirstName, LastName, Email, MobilePhone FROM Contact];
        System.assert(contatoAtualizado != null, 'Devia ter atualizado o contato');
        System.assert(contatoAtualizado.FirstName == 'Test', 'Devia ter atualizado o contato');
        System.assert(contatoAtualizado.LastName == 'Account 2', 'Devia ter atualizado o contato');
        System.assert(contatoAtualizado.Email == 'emailatualizado@test.com', 'Devia ter atualizado o contato');
        System.assert(contatoAtualizado.MobilePhone == '11990029001', 'Devia ter atualizado o contato');

        System.assertequals(AssinaturaMontrealUseCase.MENSAGEM_SUCESSO, assinaturaResponse.mensagem, 'Deveria ter retornado uma mensagem de sucesso');
        List<Opportunity> oportunidades2 = [SELECT Id FROM Opportunity];
        System.assertEquals(2, oportunidades2.size(), 'Deveria ter duas oportunidades');

        Log__c log = [SELECT Id FROM Log__c WHERE Tipo__c =: LogTipo.INTEGRACAO_SITE_MONTREAL];
        System.assert(log != null);
        System.assertequals(true, assinaturaResponse.sucesso);
    }

    @isTest
    public static void envioDeDadosInvalidosPelaMontrealNaoDeveGerarContaContatoOportunidadeECotacaoTest() {
        RestContext.request = criarRequestPadrao();
        RestContext.response = new RestResponse();
        
        Product2 produtoBasico = [SELECT Id FROM Product2];
        String payload = '{"assinaturaRequest":{"dadosProduto":{"quantidadeDiarias":18,"idProduto":"01t050000018VYcAAM","idPriceBook":"01s4x000007IXQ1AAO","idCupom":null,"fidelizacaoCliente":true},"dadosCliente":{"pais":"BR","numero":"125","":"","estado":"RJ","endereco":"Rua Eudóxio de Brito Falcão","email":"gabrieltesteint32@teste.com","dataNascimento":"1995-05-19","cpf":"98623302109","complemento":"casa","cidade":"Campos dos Goytacazes","cep":"28055240","celular":"22999999972","bairro":"Nova Brasília", "formaPagamento":{"tipoPagamento":0,"parcelas":1,"provavelVencimento":"2026-01-20"}}}}';
        payload = payload.replace('01s4x000007IXQ1AAO', Test.getStandardPricebookId());
        payload = payload.replace('01t050000018VYcAAM', produtoBasico.Id);

        Test.startTest();
        AssinaturaMontrealUseCase.Request assinaturaRequest = (AssinaturaMontrealUseCase.Request) JSON.deserialize(payload, AssinaturaMontrealUseCase.Request.class);
        AssinaturaMontrealUseCase.Response assinaturaResponse = new AssinaturaMontrealUseCase().iniciar(assinaturaRequest);
        Test.stopTest();

        Log__c log = [SELECT Id FROM Log__c WHERE Tipo__c =: LogTipo.EXCECAO];

        System.assert(log != null);
        System.assertequals(false, assinaturaResponse.sucesso, 'Deveria ter retornado sucesso igual a false');
    }

    @isTest
    public static void deveRetornarErroQuandoProdutoInexistente() {
        RestContext.request = criarRequestPadrao();
        RestContext.response = new RestResponse();

        // Produto inexistente
        String payload = '{"assinaturaRequest":{"dadosProduto":{"quantidadeDiarias":18,"idProduto":"01t999999999999AAA","idPriceBook":"01s4x000007IXQ1AAO","idCupom":null,"fidelizacaoCliente":true},"dadosCliente":{"pais":"BR","numero":"125","nomeCompleto":"Teste Produto Inexistente","estado":"RJ","endereco":"Rua Teste","email":"testeproduto@teste.com","dataNascimento":"1995-05-19","cpf":"12345678901","complemento":"casa","cidade":"Campos","cep":"28055240","celular":"22999999972","bairro":"Centro", "formaPagamento":{"tipoPagamento":0,"parcelas":1,"provavelVencimento":"2026-01-20"}}}}';
        payload = payload.replace('01s4x000007IXQ1AAO', Test.getStandardPricebookId());

        Test.startTest();
        AssinaturaMontrealUseCase.Request assinaturaRequest = (AssinaturaMontrealUseCase.Request) JSON.deserialize(payload, AssinaturaMontrealUseCase.Request.class);
        AssinaturaMontrealUseCase.Response assinaturaResponse = new AssinaturaMontrealUseCase().iniciar(assinaturaRequest);
        Test.stopTest();

        System.assertequals(false, assinaturaResponse.sucesso, 'Deveria retornar sucesso igual a false para produto inexistente');
        System.assert(assinaturaResponse.mensagem != null && assinaturaResponse.mensagem.contains(''), 'Deveria retornar mensagem de erro para produto inexistente');
    }
}