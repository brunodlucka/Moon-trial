@isTest
public class BatchBOsMigracaoReSAPTest {

    @testSetup 
    static void makeData() {

        List<Request_Parameters__c> requests = new List<Request_Parameters__c>();

        Request_Parameters__c request = new Request_Parameters__c();
        request.name = 'ConsultaItensAssinaturaVindi';
        request.Endpoint__c = '/product_items';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'GET';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'Vindi';
        requests.add(request);

        Request_Parameters__c request1 = new Request_Parameters__c();
        request1.name = 'AdicionarDescontoNaAssinaturaVindi';
        request1.Endpoint__c = '/discounts';
        request1.Content_Type__c = 'Application/json';
        request1.Method__c = 'POST';
        request1.TimeOut__c = 20000;
        request1.Named_Credential__c = 'Vindi';
        requests.add(request1);

        Request_Parameters__c request2 = new Request_Parameters__c();
        request2.name = 'ObterDescontoVindi';
        request2.Endpoint__c = '/discounts';
        request2.Content_Type__c = 'Application/json';
        request2.Method__c = 'GET';
        request2.TimeOut__c = 20000;
        request2.Named_Credential__c = 'Vindi';
        requests.add(request2);

        Request_Parameters__c request3 = new Request_Parameters__c();
        request3.name = 'MigraçãoRESAP';
        request3.Endpoint__c = '/subscriptions/data';
        request3.Method__c = 'GET';
        request3.TimeOut__c = 20000;
        request3.Named_Credential__c = 'Migracao_RESAP';
        requests.add(request3);

        insert requests;

        insert FaturaVindiCalloutFixtures.criarParametroDeConsultaDeFatura();

        Account conta = TestUtils.criarConta(false);
        conta.Id_Assinatura_Vindi__c = '904089';
        insert conta;
        Contact contato = TestUtils.criarContato(conta, true);

        Product2 basico = TestUtils.criarProdutoBasicoDuplo();
        insert basico;

        PricebookEntry entradaPadrao = TestUtils.criarPricebookEntry(Test.getStandardPricebookId(), basico, 150);
        insert entradaPadrao;

        Product2 completo = TestUtils.criarProdutoCompletoDuplo();
        insert completo;

        PricebookEntry entradaPadrao2 = TestUtils.criarPricebookEntry(Test.getStandardPricebookId(), completo, 300);
        insert entradaPadrao2;

        Opportunity opp = TestUtils.criarOportunidade(conta, OpportunityPickListsValues.CARTAO_CREDITO, true);
        opp.StageName = OpportunityPickListsValues.FECHADOGANHO;
        update opp;
        
        SBQQ__Quote__c quote = TestUtils.criarCotacao(opp, OpportunityPickListsValues.CARTAO_CREDITO, true);

        SBQQ__QuoteLine__c linhaBasico = TestUtils.criarLinhaDeCotacao(quote, basico, entradaPadrao, 7);
        linhaBasico.IdVindiItemAssinatura__c = '904089';
        insert linhaBasico;

        Contrato_Pai__c contratoPai = TestUtils.criarContratoPai(conta, true);

        Contract contratoFilho = TestUtils.criarContratoFilho(false, conta, contratoPai, Test.getStandardPricebookId(), quote.Id, opp.Id);
        contratoFilho.StartDate = Date.today().addMonths(-10);
        insert contratoFilho;

        SBQQ__Subscription__c assBasico = TestUtils.criarAssinatura(false, conta, basico, contratoFilho, linhaBasico);
        assBasico.DiariasNaoUtilizadas__c = 7;
        insert assBasico;

        Resgate__c resgateReserva = new Resgate__c();
        insert resgateReserva;

        Resgate__c resgateConversao = new Resgate__c();
        insert resgateConversao;

        List<Asset> ativos = new List<Asset>();
        ativos.add(TestUtils.criarAtivo(false, conta, basico, assBasico));
        ativos.add(TestUtils.criarAtivo(false, conta, basico, assBasico));
        ativos.add(TestUtils.criarAtivo(false, conta, basico, assBasico));
        ativos.add(TestUtils.criarAtivo(false, conta, basico, assBasico));
        ativos.add(TestUtils.criarAtivo(false, conta, basico, assBasico));
        ativos.add(TestUtils.criarAtivo(false, conta, basico, assBasico));
        ativos.add(TestUtils.criarAtivo(false, conta, basico, assBasico));

        ativos[0].Resgate__c = resgateReserva.Id;
        ativos[0].Status = 'Reservado';
        ativos[0].Valor_de_resgate__c = 100;

        ativos[1].Resgate__c = resgateConversao.Id;
        ativos[1].Status = 'Em conversão';
        ativos[1].Valor_de_resgate__c = 100;

        insert ativos;
    }

    @isTest
    public static void obterPorAssinaturaTest() {

        Test.setMock(HttpCalloutMock.class, new MockResponseMigracaoRESAP());
        
        Test.startTest();

            Database.executeBatch(new BatchBOsMigracaoReSAP(), 1);
        
        Test.stopTest();
    }

    @isTest
    public static List<ManipulacaoMassivaAuxiliarBO__b> obterManipulacaoMassivaAuxiliarBOTeste(){

        Account conta = [SELECT Id, Id_Assinatura_Vindi__c FROM Account LIMIT 1];

        List<ManipulacaoMassivaAuxiliarBO__b> auxiliarLista = new List<ManipulacaoMassivaAuxiliarBO__b>(); 

        ManipulacaoMassivaAuxiliarBO__b auxiliar = new ManipulacaoMassivaAuxiliarBO__b();
        auxiliar.Cliente__c = conta.Id;
        auxiliarLista.add(auxiliar);

        return auxiliarLista;
    }
    
    public class MockResponseMigracaoRESAP implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');

            String responseBody = '{"results":[{"discounts":[],"bills":[{"id":6061715,"code":null,"amount":"296.45","installments":1,"status":"pending","seen_at":null,"billing_at":null,"due_at":"2021-11-24T23:59:59.000-03:00","payment_method_code":"bank_debit","url":"https://sandbox-app.vindi.com.br/customer/bills/6061715?token=b9f03b3e-f3a3-4930-91da-a0509c17bb4f","created_at":"2021-11-24T11:34:12.000-03:00","updated_at":"2021-11-24T11:34:12.000-03:00","bill_items":[{"id":12426045,"amount":"296.45","quantity":7,"pricing_schema":{"price":"42.35","schema_type":"per_unit"},"product":{"id":172750,"name":"Ideal Duplo","code":null},"product_item":{"id":904089,"product":{"id":172760,"name":"Black Triplo","code":null}},"discount":{"id":69588,"discount_type":"amount","percentage":null,"amount":"600.0","quantity":null,"cycles":1}}],"charges":[{"id":"6156432","status":"paid","due_at":"2021-11-24T23:59:59.000-03:00","paid_at":"2021-11-25T23:59:59.000-03:00","print_url":null,"payment_method_code":"bank_debit","payment_method":{"id":6556,"public_name":"Dï¿½bito em conta","name":"Dï¿½bito em Conta (Todos os Bancos)","code":"bank_debit","type":"PaymentMethod::BankDebit"}},{"id":"6156433","status":"pending","due_at":"2021-11-24T23:59:59.000-03:00","paid_at":"2021-11-25T23:59:59.000-03:00","print_url":"https://sandbox-app.vindi.com.br/customer/charges/5924665?b=6065734&m=6236&t=5b7fda48-1e7c-44a2-a658-ae9c2d3f6059","payment_method":{"id":6556,"public_name":"Dï¿½bito em conta","name":"Dï¿½bito em Conta (Todos os Bancos)","code":"bank_debit","type":"PaymentMethod::BankDebit"}}],"customer":{"id":1270757,"name":"Teste Cotacao 6","email":"teste@cotacao6.com","code":null},"period":{"id":6025798,"billing_at":"2021-11-24T00:00:00.000-03:00","cycle":1,"start_at":"2021-12-10T00:00:00.000-03:00","end_at":"2022-01-09T23:59:59.000-03:00","duration":2678399},"subscription":{"id":566857,"code":null,"plan":{"id":63984,"name":"Montreal Viagens","code":null},"customer":{"id":1270757,"name":"Teste Cotacao 6","email":"teste@cotacao6.com","code":null}}}],"product_items":[{"id":904089,"status":"active","uses":2,"cycles":12,"quantity":3,"created_at":"2022-05-18T11:17:21.000-03:00","updated_at":"2022-06-20T10:33:44.000-03:00","product":{"id":172760,"name":"Black Triplo","code":null},"pricing_schema":{"id":584194,"short_format":"R$ 136,23 / unidade","price":"136.23","minimum_price":null,"schema_type":"per_unit","pricing_ranges":[],"created_at":"2022-05-18T11:17:21.000-03:00"},"discounts":[{"id":69587,"discount_type":"amount","percentage":null,"amount":"600.0","quantity":null,"cycles":1}]}],"subscription_id":"904089"}]}';
            res.setBody(responseBody);
            res.setStatusCode(200);
            return res;
        }
    }
}