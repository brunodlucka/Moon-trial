@isTest
public class AdicaoDiariasCommunityUseCaseTest {

    @TestSetup
    static void makeData() {
        Account conta = TestUtils.criarConta(true);
        Contact contato = TestUtils.criarContato(conta, true);
        Opportunity opp = TestUtils.criarOportunidade(conta, contato, OpportunityPickListsValues.CARTAO_CREDITO, false);
        opp.Tipo_da_Oportunidade__c = OpportunityPickListsValues.ADESAO;
        insert opp;

        Product2 basico = TestUtils.criarProdutoBasicoDuplo();
        insert basico;

        PricebookEntry entrada = TestUtils.criarPricebookEntry(Test.getStandardPricebookId(), basico, 200.0);
        insert entrada;

        Entitlement direito = TestUtils.criarDireito(true, conta);

        Administracao_de_Assuntos__c assunto = TestUtils.criarAssunto(false, direito);
        assunto.Id_externo__c = IdExternoDeAdministracaodeAssuntos.ADICAO_DIARIAS;
        insert assunto;
/*
        List<Request_Parameters__c> requests = new List<Request_Parameters__c>();

        Request_Parameters__c request = new Request_Parameters__c ();
        request.Name = 'AdicionarDiarias';
        request.Endpoint__c = '/services/apexrest/v1/adicao-diarias-community';
        request.Method__c = 'POST';
        request.TimeOut__c = 20000;
        requests.add(request);

        request = new Request_Parameters__c ();
        request.Name = 'ObterTokenOrg';
        request.Endpoint__c = 'https://test.salesforce.com/services/oauth2/token';
        request.Method__c = 'POST';
        request.TimeOut__c = 20000;
        request.Client_ID__c = 'id';
        request.Client_Secret__c = 'secret';
        request.Username__c = 'username';
        request.Password__c = 'password';
        requests.add(request);

        insert requests;


        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();

        StaticResourceCalloutMock token = new StaticResourceCalloutMock();
        token.setStaticResource('TokenResource');
        multiStaticMock.addRequestMock('https://test.salesforce.com/services/oauth2/token?grant_type=password&client_id=id&client_secret=secret&username=username&password=password', token);
        
        StaticResourceCalloutMock adicionarDiarias = new StaticResourceCalloutMock();
        adicionarDiarias.setStaticResource('AdicionarDiariasResource');
        adicionarDiarias.setStatusCode(200);
        multiStaticMock.addRequestMock(Url.getOrgDomainUrl().toExternalForm() + '/services/apexrest/v1/adicao-diarias-community', adicionarDiarias);

        Test.setMock(HttpCalloutMock.class, multiStaticMock);
        */
    }

    @isTest
    static void deveRealizarExecutarProcessoDeAdicaoDeDiariasTest() {
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        Product2 produto = obterProduto();
        AdicaoDiariasCommunityParametros parametros = new AdicaoDiariasCommunityParametros();
        parametros.assinaturaId = conta.Id_Assinatura_Vindi__c;
        parametros.contaId = conta.Id;
        parametros.pricebookId = Test.getStandardPricebookId();
        parametros.produtoId = produto.Id;
        parametros.quantidadeDiariasContratadas = '1';

        Case caso = obterPrimeiroCasoEncontrado();
        System.assertEquals(null, caso);

        Test.startTest();
        new AdicaoDiariasCommunityUseCase(parametros).continuarProcessosSalesforce();
        Test.stopTest();

        caso = obterPrimeiroCasoEncontrado();
        System.assertEquals(CasePickListsValues.WEB, caso.Origin);
        System.assertEquals(CasePickListsValues.FINALIZADO, caso.Status);

    }

    static Product2 obterProduto() {
        return [SELECT id FROM Product2 LIMIT 1];
    }

    static Case obterPrimeiroCasoEncontrado() {
        List<Case> cases = [SELECT Id, Origin, Status FROM Case];
        if(!cases.isEmpty())
            return cases.get(0);
        return null;
    }
}
