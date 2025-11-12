@isTest
public class AssinaturaMontrealControllerTest {

    @testSetup
    public static void criarDadosTest() {
        Account conta = TestUtils.criarConta(true);
        Contact contato = TestUtils.criarContato(conta, true);
        Opportunity oportunidade = TestUtils.criarOportunidade(conta, contato, OpportunityPickListsValues.DEBITO_CONTA, true);
        SBQQ__Quote__c cotacao = TestUtils.criarCotacao(oportunidade, OpportunityPickListsValues.DEBITO_CONTA, true);
        Product2 basico = TestUtils.criarProdutoBasicoDuplo();
        insert basico;
        PricebookEntry bookBasico = TestUtils.criarPricebookEntry(Test.getStandardPricebookId(), basico, 300.90);
        insert bookBasico;
        Pricebook2 standardPricebook = new Pricebook2(Id = Test.getStandardPricebookId(), IsActive = true);
        update standardPricebook;
    }

    @isTest
    public static void obterContaPeloCPFTest() {
        RestRequest request = new RestRequest();
        RestResponse response = new RestResponse();
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        String cpf = conta.Numero_do_Documento_1__c;
        request.httpMethod = 'GET';
        request.addHeader('Content-Type', 'application/json');
        request.requestUri = '/services/apexrest/montreal/assinatura';
        request.params.put('cpf', cpf);
        RestContext.request = request;
        RestContext.response = response;

        conta = AssinaturaMontrealController.obterConta();
        System.debug('Conta após chamar a Controller ' + conta);

        System.assert(conta != null);
        System.assertEquals('Test Account', conta.Name, 'Deveria ter retornado uma conta com este nome');
    }

    @isTest
    public static void obterContaPeloEmailTest() {
        RestRequest request = new RestRequest();
        RestResponse response = new RestResponse();
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        String email = conta.Email__c;
        request.httpMethod = 'GET';
        request.addHeader('Content-Type', 'application/json');
        request.requestUri = '/services/apexrest/montreal/assinatura';
        request.params.put('email', email);
        RestContext.request = request;
        RestContext.response = response;

        conta = AssinaturaMontrealController.obterConta();
        System.debug('Conta após chamar a Controller ' + conta);

        System.assert(conta != null);
        System.assertEquals('Test Account', conta.Name, 'Deveria ter retornado uma conta com este nome');
    }

    @isTest
    public static void badRequestTest() {
        RestRequest request = new RestRequest();
        RestResponse response = new RestResponse();
        request.httpMethod = 'GET';
        request.addHeader('Content-Type', 'application/json');
        request.requestUri = '/services/apexrest/montreal/assinatura';
        RestContext.request = request;
        RestContext.response = response;
        
        Account conta = AssinaturaMontrealController.obterConta();

        System.assertEquals(null, conta, 'Não deveria retornar nenhuma conta');
    }

    @isTest
    public static void obterContaPeloCpfEEmailTest() {
        RestRequest request = new RestRequest();
        RestResponse response = new RestResponse();
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        String email = conta.Email__c;
        String cpf = conta.Numero_do_Documento_1__c;
        request.httpMethod = 'GET';
        request.addHeader('Content-Type', 'application/json');
        request.requestUri = '/services/apexrest/montreal/assinatura';
        request.params.put('email', email);
        request.params.put('cpf', cpf);
        RestContext.request = request;
        RestContext.response = response;

        conta = AssinaturaMontrealController.obterConta();
        System.debug('Conta após chamar a Controller ' + conta);

        System.assert(conta != null);
        System.assertEquals('Test Account', conta.Name, 'Deveria ter retornado uma conta com este nome');
    }

    @isTest
    public static void obterContaInexistentePeloCPFTest() {
        RestRequest request = new RestRequest();
        RestResponse response = new RestResponse();

        String cpfInexistente = '64261420503';
        request.httpMethod = 'GET';
        request.addHeader('Content-Type', 'application/json');
        request.requestUri = '/services/apexrest/montreal/assinatura';
        request.params.put('cpf', cpfInexistente);
        RestContext.request = request;
        RestContext.response = response;

        Account conta = AssinaturaMontrealController.obterConta();

        System.assertEquals(null, conta, 'Não deveria retornar nenhuma conta');
    }

    @isTest
    public static void obterContaInexistentePeloEmailTest() {
        RestRequest request = new RestRequest();
        RestResponse response = new RestResponse();

        String emailInexistente = 'testeinexistente@teste.com';
        request.httpMethod = 'GET';
        request.addHeader('Content-Type', 'application/json');
        request.requestUri = '/services/apexrest/montreal/assinatura';
        request.params.put('email', emailInexistente);
        RestContext.request = request;
        RestContext.response = response;

        Account conta = AssinaturaMontrealController.obterConta();

        System.assertEquals(null, conta, 'Não deveria retornar nenhuma conta');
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
        String payload = '{"dadosProduto":{"quantidadeDiarias":18,"idProduto":"01t050000018VYcAAM","idPriceBook":"01s4x000007IXQ1AAO","idCupom":null,"fidelizacaoCliente":true},"dadosCliente":{"pais":"BR","numero":"125","nomeCompleto":"Gabriel Teste 32 AssinaturaMontrealUseCase","estado":"RJ","endereco":"Rua Eudóxio de Brito Falcão","email":"gabrieltesteint32@teste.com","dataNascimento":"1995-05-19","cpf":"98623302109","complemento":"casa","cidade":"Campos dos Goytacazes","cep":"28055240","celular":"22999999972","bairro":"Nova Brasília"}}';
        payload = payload.replace('01s4x000007IXQ1AAO', Test.getStandardPricebookId());
        payload = payload.replace('01t050000018VYcAAM', produtoBasico.Id);

        Test.startTest();
        AssinaturaMontrealUseCase.Request assinaturaRequest = (AssinaturaMontrealUseCase.Request) JSON.deserialize(payload, AssinaturaMontrealUseCase.Request.class);
        AssinaturaMontrealUseCase.Response assinaturaResponse = AssinaturaMontrealController.realizarAssinatura(assinaturaRequest);
        Test.stopTest();

        Account conta = [SELECT Id FROM Account WHERE Name =: 'Gabriel Teste 32 AssinaturaMontrealUseCase'];
        Contact contato = [SELECT Id FROM Contact WHERE Email =: 'gabrieltesteint32@teste.com'];
        Opportunity opp = [SELECT Id FROM Opportunity WHERE Name =: 'Gabriel Teste 32 AssinaturaMontrealUseCase'];
        SBQQ__Quote__c cotacao = [SELECT Id FROM SBQQ__Quote__c WHERE SBQQ__PricebookId__c =: '01s4x000007IXQ1AAO' AND SBQQ__Account__r.Name =: 'Gabriel Teste 32 AssinaturaMontrealUseCase'];

        System.assert(conta != null, 'Deveria ter cadastrado uma conta com este nome');
        System.assert(contato != null, 'Deveria ter cadastrado um contato com este email');
        System.assert(opp != null, 'Deveria ter cadastrado uma oportunidade com este nome');
        System.assert(cotacao != null, 'Deveria ter cadastrado uma cotação com este Id de Pricebook');
        System.assertequals(AssinaturaMontrealUseCase.MENSAGEM_SUCESSO, assinaturaResponse.mensagem, 'Deveria ter retornado uma mensagem de sucesso');
        
    }
}