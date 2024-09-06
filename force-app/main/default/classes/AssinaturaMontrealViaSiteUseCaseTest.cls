@isTest
public class AssinaturaMontrealViaSiteUseCaseTest {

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

    @isTest
    public static void envioDeDadosValidosPelaMontrealDeveGerarContaContatoOportunidadeECotacaoTest() {

        RestRequest request = new RestRequest();
        RestResponse response = new RestResponse();
        request.httpMethod = 'POST';
        request.addHeader('Content-Type', 'application/json');
        request.requestUri = '/services/apexrest/montreal/assinatura/';
        RestContext.request = request;
        RestContext.response = response;

        Product2 produtoBasico = [SELECT Id FROM Product2];
        String payload = '{"dadosProduto":{"quantidadeDiarias":18,"idProduto":"01t050000018VYcAAM","idPriceBook":"01s4x000007IXQ1AAO","idCupom":null,"fidelizacaoCliente":true},"dadosCliente":{"pais":"BR","numero":"125","nomeCompleto":"Gabriel Teste 32 AssinaturaMontrealViaSiteUseCase","estado":"RJ","endereco":"Rua Eudóxio de Brito Falcão","email":"gabrieltesteint32@teste.com","dataNascimento":"1995-05-19","cpf":"98623302109","complemento":"casa","cidade":"Campos dos Goytacazes","cep":"28055240","celular":"22999999972","bairro":"Nova Brasília"}}';
        payload = payload.replace('01s4x000007IXQ1AAO', Test.getStandardPricebookId());
        payload = payload.replace('01t050000018VYcAAM', produtoBasico.Id);

        Test.startTest();
        AssinaturaMontrealViaSiteUseCase.Request assinaturaRequest = (AssinaturaMontrealViaSiteUseCase.Request) JSON.deserialize(payload, AssinaturaMontrealViaSiteUseCase.Request.class);
        AssinaturaMontrealViaSiteUseCase.Response assinaturaResponse = new AssinaturaMontrealViaSiteUseCase().iniciar(assinaturaRequest);
        Test.stopTest();

        Account conta = [SELECT Id FROM Account WHERE Name =: 'Gabriel Teste 32 AssinaturaMontrealViaSiteUseCase'];
        Contact contato = [SELECT Id FROM Contact WHERE Email =: 'gabrieltesteint32@teste.com'];
        Opportunity opp = [SELECT Id FROM Opportunity WHERE Name =: 'Gabriel Teste 32 AssinaturaMontrealViaSiteUseCase'];
        SBQQ__Quote__c cotacao = [SELECT Id FROM SBQQ__Quote__c WHERE SBQQ__PricebookId__c =: Test.getStandardPricebookId() AND SBQQ__Account__r.Name =: 'Gabriel Teste 32 AssinaturaMontrealViaSiteUseCase'];

        System.assert(conta != null, 'Deveria ter cadastrado uma conta com este nome');
        System.assert(contato != null, 'Deveria ter cadastrado um contato com este email');
        System.assert(opp != null, 'Deveria ter cadastrado uma oportunidade com este nome');
        System.assert(cotacao != null, 'Deveria ter cadastrado uma cotação com este Id de Pricebook');
        System.assertequals(AssinaturaMontrealViaSiteUseCase.MENSAGEM_SUCESSO, assinaturaResponse.mensagem, 'Deveria ter retornado uma mensagem de sucesso');

        Log__c log = [SELECT Id FROM Log__c WHERE Tipo__c =: LogTipo.INTEGRACAO_SITE_MONTREAL];
        System.assert(log != null);
        System.assertequals(true, assinaturaResponse.sucesso, 'Deveria ter retornado sucesso igual a true');
    }

    @isTest
    public static void contaExistenteDeveGerarOportunidadeECotacaoTest() {

        RestRequest request = new RestRequest();
        RestResponse response = new RestResponse();
        request.httpMethod = 'POST';
        request.addHeader('Content-Type', 'application/json');
        request.requestUri = '/services/apexrest/montreal/assinatura/';
        RestContext.request = request;
        RestContext.response = response;

        Account conta = TestUtils.criarConta(true);
        System.debug('Conta no momento que foi criada: ' + conta);
        Contact contato = TestUtils.criarContato(conta, true);
        Product2 produtoBasico = [SELECT Id FROM Product2];
        String payload = '{"dadosProduto":{"quantidadeDiarias":18,"idProduto":"01t050000018VYcAAM","idPriceBook":"01s4x000007IXQ1AAO","idCupom":null,"fidelizacaoCliente":true},"dadosCliente":{"pais":"BR","numero":"666","nomeCompleto":"Test Account 2","estado":"SP","endereco":"Avenida paulista","email":"email@test.com","dataNascimento":"1990-01-01","cpf":"47275101033","complemento":"casa","cidade":"São Paulo","cep":"28055240","celular":"11990029002","bairro":"Centro"}}';
        payload = payload.replace('01s4x000007IXQ1AAO', Test.getStandardPricebookId());
        payload = payload.replace('01t050000018VYcAAM', produtoBasico.Id);

        AssinaturaMontrealViaSiteUseCase.Request assinaturaRequest = (AssinaturaMontrealViaSiteUseCase.Request) JSON.deserialize(payload, AssinaturaMontrealViaSiteUseCase.Request.class);
        Test.startTest();
        AssinaturaMontrealViaSiteUseCase.Response assinaturaResponse = new AssinaturaMontrealViaSiteUseCase().iniciar(assinaturaRequest);
        Test.stopTest();

        conta = [SELECT Id FROM Account WHERE Name =: 'Test Account 2'];
        System.debug('Conta que deveria ter sido atualizada após receber o payload: ' + conta);

        contato = [SELECT Id FROM Contact WHERE AccountId =: conta.Id];
        Opportunity oportunidade = [SELECT Id FROM Opportunity WHERE AccountId =: conta.Id];
        SBQQ__Quote__c cotacao = [SELECT Id FROM SBQQ__Quote__c WHERE SBQQ__Account__r.Id =: conta.Id];
        
        System.assert(conta != null, 'Deveria ter cadastrado uma conta com este nome');
        System.assert(contato != null, 'Deveria ter cadastrado um contato com este Id da Conta');
        System.assert(oportunidade != null, 'Deveria ter cadastrado uma oportunidade com este Id da Conta');
        System.assert(cotacao != null, 'Deveria ter cadastrado uma cotação com este Id da Conta');
        System.assertequals(AssinaturaMontrealViaSiteUseCase.MENSAGEM_SUCESSO, assinaturaResponse.mensagem, 'Deveria ter retornado uma mensagem de sucesso');

        Log__c log = [SELECT Id FROM Log__c WHERE Tipo__c =: LogTipo.INTEGRACAO_SITE_MONTREAL];
        System.assert(log != null);
        System.assertequals(true, assinaturaResponse.sucesso, 'Deveria ter retornado sucesso igual a true');
    }

    @isTest
    public static void oppExistenteEmAnaliseDeCreditoOuPendenteOuValidacaoDadosBancariosDeveRetornarMensagemTest() {

        RestRequest request = new RestRequest();
        RestResponse response = new RestResponse();
        request.httpMethod = 'POST';
        request.addHeader('Content-Type', 'application/json');
        request.requestUri = '/services/apexrest/montreal/assinatura/';
        RestContext.request = request;
        RestContext.response = response;

        Account conta = TestUtils.criarConta(true);
        Contact contato = TestUtils.criarContato(conta, true);
        Opportunity oportunidade = TestUtils.criarOportunidadeEmAnaliseDeCredito(conta.Id, contato, true);
        List<Opportunity> oportunidades = [SELECT Id FROM Opportunity];
        System.assertEquals(1, oportunidades.size(), 'Deveria ter somente uma oportunidade');
        Product2 produtoBasico = [SELECT Id FROM Product2];

        String payload = '{"dadosProduto":{"quantidadeDiarias":18,"idProduto":"01t050000018VYcAAM","idPriceBook":"01s4x000007IXQ1AAO","idCupom":null,"fidelizacaoCliente":true},"dadosCliente":{"pais":"BR","numero":"666","nomeCompleto":"Test Account","estado":"SP","endereco":"Avenida paulista","email":"email@test.com","dataNascimento":"1990-01-01","cpf":"47275101033","complemento":"casa","cidade":"São Paulo","cep":"28055240","celular":"11990029002","bairro":"Centro"}}';
        payload = payload.replace('01s4x000007IXQ1AAO', Test.getStandardPricebookId());
        payload = payload.replace('01t050000018VYcAAM', produtoBasico.Id);
        
        AssinaturaMontrealViaSiteUseCase.Request assinaturaRequest = (AssinaturaMontrealViaSiteUseCase.Request) JSON.deserialize(payload, AssinaturaMontrealViaSiteUseCase.Request.class);
        Test.startTest();
        AssinaturaMontrealViaSiteUseCase.Response assinaturaResponse = new AssinaturaMontrealViaSiteUseCase().iniciar(assinaturaRequest);
        System.debug('Assinatura Response: ' + assinaturaResponse);
        Test.stopTest();

        System.assertequals(AssinaturaMontrealViaSiteUseCase.MENSAGEM_ANALISE_DE_CREDITO, assinaturaResponse.mensagem, 'Deveria ter retornado uma mensagem informando que já existe uma oportunidade em análise de crédito');
        oportunidades = [SELECT Id FROM Opportunity];
        System.assertEquals(1, oportunidades.size(), 'Não deveria ter criado uma nova oportunidade');

        Log__c log = [SELECT Id FROM Log__c WHERE Tipo__c =: LogTipo.INTEGRACAO_SITE_MONTREAL];
        System.assert(log != null);
    }

    @isTest
    public static void oppExistenteEmFaseDiferenteDeAnaliseDeCreditoOuPendenteOuValidacaoDadosBancariosDeveGerarNovaOppECotacaoTest() {

        RestRequest request = new RestRequest();
        RestResponse response = new RestResponse();
        request.httpMethod = 'POST';
        request.addHeader('Content-Type', 'application/json');
        request.requestUri = '/services/apexrest/montreal/assinatura/';
        RestContext.request = request;
        RestContext.response = response;

        Account conta = TestUtils.criarConta(true);
        System.debug('Conta no momento que foi criada: ' + conta);
        Contact contato = TestUtils.criarContato(conta, true);
        Opportunity oportunidade = TestUtils.criarOportunidade(conta, contato, OpportunityPickListsValues.DEBITO_CONTA, true);
        List<Opportunity> oportunidades = [SELECT Id FROM Opportunity];
        System.assertEquals(1, oportunidades.size(), 'Deveria ter somente uma oportunidade');
        Product2 produtoBasico = [SELECT Id FROM Product2];

        String payload = '{"dadosProduto":{"quantidadeDiarias":18,"idProduto":"01t050000018VYcAAM","idPriceBook":"01s4x000007IXQ1AAO","idCupom":null,"fidelizacaoCliente":true},"dadosCliente":{"pais":"BR","numero":"123","nomeCompleto":"Test Account 2","estado":"RJ","endereco":"Rua São Bento","email":"emailatualizado@test.com","dataNascimento":"1990-01-02","cpf":"47275101033","complemento":"casa","cidade":"Rio de Janeiro","cep":"20090010","celular":"11990029001","bairro":"Centro"}}';
        payload = payload.replace('01s4x000007IXQ1AAO', Test.getStandardPricebookId());
        payload = payload.replace('01t050000018VYcAAM', produtoBasico.Id);

        AssinaturaMontrealViaSiteUseCase.Request assinaturaRequest = (AssinaturaMontrealViaSiteUseCase.Request) JSON.deserialize(payload, AssinaturaMontrealViaSiteUseCase.Request.class);
        AssinaturaMontrealViaSiteUseCase.Response assinaturaResponse = new AssinaturaMontrealViaSiteUseCase().iniciar(assinaturaRequest);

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

        System.assertequals(AssinaturaMontrealViaSiteUseCase.MENSAGEM_SUCESSO, assinaturaResponse.mensagem, 'Deveria ter retornado uma mensagem de sucesso');
        List<Opportunity> oportunidades2 = [SELECT Id FROM Opportunity];
        System.assertEquals(2, oportunidades2.size(), 'Deveria ter duas oportunidades');

        Log__c log = [SELECT Id FROM Log__c WHERE Tipo__c =: LogTipo.INTEGRACAO_SITE_MONTREAL];
        System.assert(log != null);
        System.assertequals(true, assinaturaResponse.sucesso);
    }

    @isTest
    public static void envioDeDadosInvalidosPelaMontrealNaoDeveGerarContaContatoOportunidadeECotacaoTest() {

        RestRequest request = new RestRequest();
        RestResponse response = new RestResponse();
        request.httpMethod = 'POST';
        request.addHeader('Content-Type', 'application/json');
        request.requestUri = '/services/apexrest/montreal/assinatura/';
        RestContext.request = request;
        RestContext.response = response;
        
        Product2 produtoBasico = [SELECT Id FROM Product2];
        String payload = '{"dadosProduto":{"quantidadeDiarias":18,"idProduto":"01t050000018VYcAAM","idPriceBook":"01s4x000007IXQ1AAO","idCupom":null,"fidelizacaoCliente":true},"dadosCliente":{"pais":"BR","numero":"125","":"","estado":"RJ","endereco":"Rua Eudóxio de Brito Falcão","email":"gabrieltesteint32@teste.com","dataNascimento":"1995-05-19","cpf":"98623302109","complemento":"casa","cidade":"Campos dos Goytacazes","cep":"28055240","celular":"22999999972","bairro":"Nova Brasília"}}';
        payload = payload.replace('01s4x000007IXQ1AAO', Test.getStandardPricebookId());
        payload = payload.replace('01t050000018VYcAAM', produtoBasico.Id);

        Test.startTest();
        AssinaturaMontrealViaSiteUseCase.Request assinaturaRequest = (AssinaturaMontrealViaSiteUseCase.Request) JSON.deserialize(payload, AssinaturaMontrealViaSiteUseCase.Request.class);
        AssinaturaMontrealViaSiteUseCase.Response assinaturaResponse = new AssinaturaMontrealViaSiteUseCase().iniciar(assinaturaRequest);
        Test.stopTest();

        Log__c log = [SELECT Id FROM Log__c WHERE Tipo__c =: LogTipo.EXCECAO];

        System.assert(log != null);
        System.assertequals(false, assinaturaResponse.sucesso, 'Deveria ter retornado sucesso igual a false');
    }
}