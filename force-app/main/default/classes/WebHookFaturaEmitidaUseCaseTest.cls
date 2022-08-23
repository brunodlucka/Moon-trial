@isTest
public class WebHookFaturaEmitidaUseCaseTest {

    @testSetup
    public static void criarDadosTest() {
        Account conta = TestUtils.criarConta(true);
        Opportunity opp = TestUtils.criarOportunidade(conta, OpportunityPickListsValues.DEBITO_CONTA, true);
        TestUtils.criarCotacao(opp, OpportunityPickListsValues.DEBITO_CONTA, true);
    }

    @isTest
    public static void recebimentoWebHookFaturaEmitidaComInformacoesDeBillsDeveRegistrarLogVinculadoACotacaoTest() {
        Opportunity opp = TestUtils.obterPrimeiraOportunidadeEncontrada();
        opp.Epoch_Vindi_Fatura__c = '1.637.083.956.628';
        opp.IdVindiFatura__c = '3821392';
        opp.Bypass_Validacao__c = true;
        update opp;

        String payload = '{"event": {"type": "bill_created","created_at": "2020-08-21T15:54:38.963-03:00","data": {"bill": {"id": 3821392,"code": "1.637.083.956.628","status": "paid","bill_items": [{"amount": "-5.0","quantity": null,"pricing_range_id": null,"description": null,"pricing_schema": null,"product": {"id": 57690,"name": "curso 1","code": null},"discount": {"amount": null}}]}}}}';

        RestRequest request = new RestRequest();
        RestResponse response = new RestResponse();

        request.requestUri = '/services/apexrest/montreal/pushwebhook';
        request.httpMethod = 'POST';
        request.addHeader('Content-Type', 'application/json');
        request.requestBody  = Blob.valueOf(payload);
        RestContext.request = request;
        RestContext.response = response;

        WebHookController.handleNotification();

        Log__c log = [SELECT Id, Cotacao__c  FROM Log__c WHERE Tipo__c =: LogTipo.WEBHOOK_FATURA_EMITIDA];

        System.assert(log != null, 'Deveria ter gerado um log do tipo WebHook Fatura Emitida');
        System.assert(log.Cotacao__c != null, 'Deveria ter vinculado o log a cotação');
    }

    @isTest
    public static void recebimentoWebHookFaturaEmitidaSemInformacoesDeBillsNaoDeveRegistrarLogVinculadoACotacaoTest() {
        Opportunity opp = TestUtils.obterPrimeiraOportunidadeEncontrada();
        opp.Epoch_Vindi_Fatura__c = '1.637.083.956.628';
        opp.IdVindiFatura__c = '3821392';
        opp.Bypass_Validacao__c = true;
        update opp;

        String payload = '{"event": {"type": "bill_created","created_at": "2020-08-21T15:54:38.963-03:00","data": {"bill": {"id":"" ,"code": "","status": "paid","bill_items": [{"amount": "-5.0","quantity": null,"pricing_range_id": null,"description": null,"pricing_schema": null,"product": {"id": 57690,"name": "curso 1","code": null},"discount": {"amount": null}}]}}}}';

        RestRequest request = new RestRequest();
        RestResponse response = new RestResponse();

        request.requestUri = '/services/apexrest/montreal/pushwebhook';
        request.httpMethod = 'POST';
        request.addHeader('Content-Type', 'application/json');
        request.requestBody  = Blob.valueOf(payload);
        RestContext.request = request;
        RestContext.response = response;

        WebHookController.handleNotification();

        Log__c log = [SELECT Id, Cotacao__c  FROM Log__c WHERE Tipo__c =: LogTipo.WEBHOOK_FATURA_EMITIDA];

        System.assert(log != null, 'Deveria ter gerado um log do tipo WebHook Fatura Emitida');
        System.assert(log.Cotacao__c == null, 'Não deveria ter vinculado o log a cotação');
    }

    @isTest
    public static void cobrirCamposGravadosNoLogTest() {

        String payload = '{"bill": {"id":"" ,"code": "","status": "paid","bill_items": [{"amount": "-5.0","quantity": "1","pricing_range_id": "100","description": "desc","pricing_schema": "schema","product": {"id": 57690,"name": "curso 1","code": "100"},"discount": {"amount": 100}}]}}';

        WebHookFaturaEmitidaUseCase.Data data = (WebHookFaturaEmitidaUseCase.Data)Json.deserialize(payload, WebHookFaturaEmitidaUseCase.Data.class);

        System.assert(data.bill != null);
        System.assert(data.bill.id != null);
        System.assert(data.bill.code != null);
        System.assert(data.bill.status != null);
        System.assert(data.bill.bill_items != null);
        System.assert(data.bill.bill_items[0].discount.amount != null);
        System.assert(data.bill.bill_items[0].product.Id != null);
        System.assert(data.bill.bill_items[0].product.Name != null);
        System.assert(data.bill.bill_items[0].description != null);
        System.assert(data.bill.bill_items[0].pricing_range_id != null);
        System.assert(data.bill.bill_items[0].quantity != null);
        System.assert(data.bill.bill_items[0].amount != null);
    }

}