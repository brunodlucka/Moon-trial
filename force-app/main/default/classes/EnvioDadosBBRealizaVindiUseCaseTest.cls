@isTest
public class EnvioDadosBBRealizaVindiUseCaseTest {

    @TestSetup
    static void makeData () {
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

        insert requests;

        Account conta = TestUtils.criarConta(true);
        TestUtils.criarContato(conta, true);
        Opportunity opp = TestUtils.criarOportunidade(conta, OpportunityPickListsValues.BB_REALIZA, true);
        TestUtils.criarCotacao(opp, OpportunityPickListsValues.BB_REALIZA, true);
    }

    @isTest
    public static void deveEnviarDadosBBRealizaParaVindiComSucesso_Test() {
        SBQQ__Quote__c quote = obterCotacao();
        Account acc = TestUtils.obterPrimeiraContaEncontrada();
        Contact contact = TestUtils.obterPrimeiroContatoEncontrado();

        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();

        StaticResourceCalloutMock clienteGetMock = new StaticResourceCalloutMock();
        clienteGetMock.setStaticResource('GetCustomerEmpty');
        multiStaticMock.addRequestMock('callout:Vindi/customers?query=registry_code:40048847054&sort_by=created_at&sort_order=desc', clienteGetMock);

        StaticResourceCalloutMock clientePostMock = new StaticResourceCalloutMock();
        clientePostMock.setStaticResource('PostCustomerResource');
        multiStaticMock.addRequestMock('callout:Vindi/customers', clientePostMock);

        Test.setMock(HttpCalloutMock.class, multiStaticMock);

        Test.startTest();
        EnvioDadosBancarioVindiUseCase.Resposta resposta = new EnvioDadosBBRealizaVindiUseCase(obterParametrosParaProcessoDeComunicacaoVindi(quote)).iniciar();
        Test.stopTest();

        System.assert(resposta.status == 'SUCESSO');
    }

    private static SBQQ__Quote__c obterCotacao() {
        return [SELECT Id, Forma_de_Pagamento__c, Dados_Pagamento_Enviado_a_Vindi__c, SBQQ__Account__c,SBQQ__Opportunity2__c FROM SBQQ__Quote__c LIMIT 1];
    }

    private static EnvioDadosBancarioVindiUseCase.ParametrosProcesso obterParametrosParaProcessoDeComunicacaoVindi(SBQQ__Quote__c quote) {
        EnvioDadosBancarioVindiUseCase.ParametrosProcesso requisicao = new EnvioDadosBancarioVindiUseCase.ParametrosProcesso();
        requisicao.paymentProfileToken = '_qlrByk4IPP9QkNyIDys2vuQVtxHL_YKeV2h4t1z9hn';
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
        return requisicao;
    }
}