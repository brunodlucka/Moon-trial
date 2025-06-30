@isTest
public class WebHookFaturaPagaUseCaseTest {

    @TestSetup
    static void criarDadosTest() {
        List<Request_Parameters__c> requests = new List<Request_Parameters__c>();

        Request_Parameters__c request = new Request_Parameters__c ();
        request.Name = 'GanharOportunidade';
        request.Endpoint__c = '/services/apexrest/v1/ganhar-oportunidade/';
        request.Method__c = 'POST';
        request.TimeOut__c = 20000;
        requests.add(request);

        request = new Request_Parameters__c ();
        request.Name = 'ObterTokenOrgSF';
        request.Endpoint__c = 'https://test.salesforce.com/services/oauth2/token';
        request.Method__c = 'POST';
        request.TimeOut__c = 20000;
        request.Client_ID__c = 'id';
        request.Client_Secret__c = 'secret';
        request.Username__c = 'username';
        request.Password__c = 'password';
        requests.add(request);

        insert requests;

        Account conta = TestUtils.criarConta(false);
        conta.Id_Assinatura_Vindi__c = '1';
        conta.Id_Vindi__c = '1890535';
        insert conta;

        Contact contato = TestUtils.criarContato(conta, true);
        Entitlement direito = TestUtils.criarDireito(true, conta);

        Administracao_de_Assuntos__c assunto = TestUtils.criarAssunto(false, direito);
        assunto.Name = 'Cobrança Manual';
        assunto.Id_externo__c = 'AS-0083';
        insert assunto;

        Case caso = TestUtils.criarCaso(false, conta, contato, assunto);
        caso.RecordTypeId = CasoTipoDeRegistro.COBRANCA;
        caso.Id_Fatura_Vindi__c = '1';
        caso.QuantidadeDeFaturas__c = 1;
        caso.ValorTotalEmAtraso__c = 382.69;
        caso.Ids_Faturas_Inadimplentes_Vindi__c = '1#2024-04-10,';
        insert caso;

        Opportunity opp = TestUtils.criarOportunidade(conta, OpportunityPickListsValues.DEBITO_CONTA, false);
        opp.Tipo_da_Oportunidade__c = OpportunityPickListsValues.ADESAO;
        opp.StageName = OpportunityPickListsValues.VALIDACAO_DADOS_BANCARIOS;
        insert opp;
        
        TestUtils.criarCotacao(opp, OpportunityPickListsValues.DEBITO_CONTA, true);

        Product2 produtoComplemento = TestUtils.criarProdutoComplemento();
        produtoComplemento.IdVindi__c = '172750';
        insert produtoComplemento;

        Resgate__c resgate = new Resgate__c();
        resgate.IdVindiComplemento__c = '1257960';
        insert resgate;

        Item_de_manutencao__c itemManutencao = new Item_de_manutencao__c();
        itemManutencao.Conta__c = conta.Id;
        itemManutencao.Caso__c = caso.Id;
        itemManutencao.IdVindi__c = '150103';
        insert itemManutencao;
    }

    @isTest
    public static void deveDispararWebHookDeFaturaPagaComSucessoTest() {
        Opportunity opp = TestUtils.obterPrimeiraOportunidadeEncontrada();
        String idassinaturavindi = opp.Account.Id_Assinatura_Vindi__c;
        String payload = '{"event":{"type":"bill_paid","data":{"bill":{"payment_condition":null,"payment_profile":{"payment_company":{"code":"visa","name":"Visa","id":13},"created_at":"2024-04-10T17:22:58.000-03:00","token":"33104d69-7961-46b4-b758-86045ed2735e","card_renewed_at":null,"renewed_card":{"card_expiration":null,"card_number_last_four":null},"card_number_last_four":"4448","card_number_first_six":"444444","allow_as_fallback":null,"card_expiration":"2027-12-31T23:59:59.000-03:00","bank_account":null,"bank_branch":null,"registry_code":null,"holder_name":"TESTE LB WEBHOOK","id":1326244},"metadata":{},"subscription":{"customer":{"code":null,"email":"testelb@webhook.com","name":"Teste LB webhook","id":1},"plan":{"code":null,"name":"Montreal Viagens","id":63984},"code":null,"id":1},"period":{"duration":2591999,"end_at":"2024-05-09T23:59:59.000-03:00","start_at":"2024-04-10T00:00:00.000-03:00","cycle":1,"billing_at":"2024-04-10T00:00:00.000-03:00","id":12868556},"customer":{"code":null,"email":"testelb@webhook.com","name":"Teste LB webhook","id":1890535},"bill_affiliates":[],"charges":[{"payment_method":{"type":"PaymentMethod::CreditCard","code":"credit_card","name":"Cartão de crédito","public_name":"Cartão de crédito","id":6182},"last_transaction":{"payment_profile":{"payment_company":{"code":"visa","name":"Visa","id":13},"created_at":"2024-04-10T17:22:58.000-03:00","token":"33104d69-7961-46b4-b758-86045ed2735e","card_renewed_at":null,"renewed_card":{"card_expiration":null,"card_number_last_four":null},"card_number_last_four":"4448","card_number_first_six":"444444","allow_as_fallback":null,"card_expiration":"2027-12-31T23:59:59.000-03:00","bank_account":null,"bank_branch":null,"registry_code":null,"holder_name":"TESTE LB WEBHOOK","id":1326244},"gateway":{"connector":"fake","id":3130},"created_at":"2024-04-10T17:24:26.000-03:00","fraud_detector_id":null,"fraud_detector_status":null,"fraud_detector_score":null,"gateway_response_fields":{"nsu":"C57E1A187116BF22A628CA0FD45EAE3C"},"gateway_transaction_id":"7f6216d1-0345-4afd-b66f-1ff0fd577e63","gateway_authorization":"EC8D2856BAF77143E0A70D452A37BBAD","gateway_response_code":null,"gateway_message":"Transacao aprovada","installments":1,"amount":"382.69","status":"success","transaction_type":"charge","id":14625299},"updated_at":"2024-04-10T17:24:26.000-03:00","created_at":"2024-04-10T17:24:26.000-03:00","print_url":null,"next_attempt":null,"attempt_count":1,"installments":1,"paid_at":"2024-04-10T17:24:26.000-03:00","due_at":"2024-04-10T23:59:59.000-03:00","status":"paid","amount":"382.69","id":12354255}],"bill_items":[{"discount":{"cycles":12,"quantity":null,"amount":"50.0","percentage":null,"discount_type":"amount","id":150103},"product_item":{"product":{"code":null,"name":"Ideal Duplo","id":172750},"id":1257960},"product":{"code":null,"name":"Ideal Duplo","id":172750},"pricing_schema":{"created_at":"2024-04-10T17:24:26.000-03:00","pricing_ranges":[],"schema_type":"per_unit","minimum_price":null,"price":"54.67","short_format":"R$ 54,67 / unidade","id":897429},"description":null,"pricing_range_id":null,"quantity":7,"amount":"382.69","id":21079456}],"updated_at":"2024-04-10T17:24:26.000-03:00","created_at":"2024-04-10T17:24:26.000-03:00","url":"https://sandbox-app.vindi.com.br/customer/bills/12775830?token=5b07684b-af3d-4b01-ac95-8e874ab7ba46","due_at":null,"billing_at":null,"seen_at":null,"status":"paid","installments":1,"amount":"382.69","code":null,"id":1}}}}';

        RestRequest request = new RestRequest();
        RestResponse response = new RestResponse();

        request.requestUri = '/services/apexrest/montreal/pushwebhook';
        request.httpMethod = 'POST';
        request.addHeader('Content-Type', 'application/json');
        request.requestBody  = Blob.valueOf(payload);
        RestContext.request = request;
        RestContext.response = response;

        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();

        StaticResourceCalloutMock token = new StaticResourceCalloutMock();
        token.setStaticResource('TokenResource');
        multiStaticMock.addRequestMock('https://test.salesforce.com/services/oauth2/token?grant_type=password&client_id=id&client_secret=secret&username=username&password=password', token);

        StaticResourceCalloutMock ganharOportunidade = new StaticResourceCalloutMock();
        ganharOportunidade.setStaticResource('GanharOportunidadeResource');
        ganharOportunidade.setStatusCode(200);
        multiStaticMock.addRequestMock(Url.getOrgDomainUrl().toExternalForm() + '/services/apexrest/v1/ganhar-oportunidade/' + opp.Id + '-2024-04-10', ganharOportunidade);
        
        Test.setMock(HttpCalloutMock.class, multiStaticMock);

        Test.startTest();
        WebHookController.handleNotification();
        Test.stopTest();

        Case casoAtualizado = [SELECT Id, Status FROM Case LIMIT 1];

        Assert.isTrue(casoAtualizado.Status == CasePickListsValues.FINALIZADO);
    }
}