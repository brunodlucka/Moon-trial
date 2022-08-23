@isTest
public class WebHookFVerificacaoRejeitadaUseCaseTest {

    @testSetup
    public static void criarDadosTest() {
        Account conta = TestUtils.criarConta(true);
        Opportunity opp = TestUtils.criarOportunidade(conta, OpportunityPickListsValues.DEBITO_CONTA, true);
        TestUtils.criarCotacao(opp, OpportunityPickListsValues.DEBITO_CONTA, true);
    }

    @isTest
    public static void recebimentoWebHookFaturaVerificacaoRejeitadaDeveAlterarOportunidadeParaFasePendenteTest() {
        Opportunity opp = TestUtils.obterPrimeiraOportunidadeEncontrada();
        opp.Epoch_Vindi_Fatura__c = '1.637.083.956.628';
        opp.IdVindiFatura__c = '3821392';
        opp.StageName = OpportunityPickListsValues.VALIDACAO_DADOS_BANCARIOS;
        opp.Bypass_Validacao__c = true;
        update opp;

        String payload = '{"event":{"type":"charge_rejected","created_at":"2020-08-21T10:54:19.965-03:00","data":{"charge": {"updated_at": "2021-11-11T18:38:36.000Z","status": "pending","attempt_count": 5,"amount": "296.45","bill": {"id": "3821392","code": "1.637.083.956.628"},"customer": {"name": "Test Account","id": "1260087","email": "email@test.com"},"payment_method": {"type": "PaymentMethod::CreditCard","public_name": "Cartão de crédito","name": "Cartão de crédito","id": 6182,"code": "credit_card"},"next_attempt": "2021-11-14T03:00:00.000Z","last_transaction": {"transaction_type": "charge","status": "rejected","installments": 1,"id": 5771561,"gateway_transaction_id": "6707435f-a5ac-4043-9f5f-5eb1857c4a3c","gateway_response_code": "51","gateway_message": "Saldo insuficiente","gateway_authorization": "","created_at": "2021-11-11T18:46:26.000Z","amount": "296.45"},"installments": 1,"id": 5849059,"due_at": "2021-10-16T02:59:59.000Z"}}}}';

        RestRequest request = new RestRequest();
        RestResponse response = new RestResponse();

        request.requestUri = '/services/apexrest/montreal/pushwebhook';
        request.httpMethod = 'POST';
        request.addHeader('Content-Type', 'application/json');
        request.requestBody  = Blob.valueOf(payload);
        RestContext.request = request;
        RestContext.response = response;

        WebHookController.handleNotification();

        Log__c log = [SELECT Id, Cotacao__c  FROM Log__c WHERE Tipo__c =: LogTipo.WEBHOOK_COBRANCA_REJEITADA];

        System.assert(log != null, 'Deveria ter gerado um log do tipo WebHook Fatura Emitida');
        System.assert(log.Cotacao__c != null, 'Deveria ter vinculado o log a cotação');

        opp = TestUtils.obterPrimeiraOportunidadeEncontrada();
        System.assertEquals(OpportunityPickListsValues.PENDENTE, opp.StageName);
        System.assertEquals(OpportunityPickListsValues.VALIDACAO_DADOS_BANCARIOS, opp.Tipo_de_Pendencia__c);
        System.assertEquals(null, opp.Epoch_Vindi_Fatura__c);
        System.assertEquals(null, opp.IdVindiFatura__c);
    }

    @isTest
    public static void recebimentoWebHookFaturaVerificacaoRejeitadaComStatusDeChargeELastTransactionDiferentesDoEsperado_NaoDeveAlterarOportunidadeParaFasePendenteTest() {
        Opportunity opp = TestUtils.obterPrimeiraOportunidadeEncontrada();
        opp.Epoch_Vindi_Fatura__c = '1.637.083.956.628';
        opp.IdVindiFatura__c = '3821392';
        opp.StageName = OpportunityPickListsValues.VALIDACAO_DADOS_BANCARIOS;
        opp.Bypass_Validacao__c = true;
        update opp;

        String payload = '{"event":{"type":"charge_rejected","created_at":"2020-08-21T10:54:19.965-03:00","data":{"charge": {"updated_at": "2021-11-11T18:38:36.000Z","status": "something","attempt_count": 5,"amount": "296.45","bill": {"id": "3821392","code": "1.637.083.956.628"},"customer": {"name": "Test Account","id": "1260087","email": "email@test.com"},"payment_method": {"type": "PaymentMethod::CreditCard","public_name": "Cartão de crédito","name": "Cartão de crédito","id": 6182,"code": "credit_card"},"next_attempt": "2021-11-14T03:00:00.000Z","last_transaction": {"transaction_type": "charge","status": "something","installments": 1,"id": 5771561,"gateway_transaction_id": "6707435f-a5ac-4043-9f5f-5eb1857c4a3c","gateway_response_code": "51","gateway_message": "Saldo insuficiente","gateway_authorization": "","created_at": "2021-11-11T18:46:26.000Z","amount": "296.45"},"installments": 1,"id": 5849059,"due_at": "2021-10-16T02:59:59.000Z"}}}}';

        RestRequest request = new RestRequest();
        RestResponse response = new RestResponse();

        request.requestUri = '/services/apexrest/montreal/pushwebhook';
        request.httpMethod = 'POST';
        request.addHeader('Content-Type', 'application/json');
        request.requestBody  = Blob.valueOf(payload);
        RestContext.request = request;
        RestContext.response = response;

        WebHookController.handleNotification();

        Log__c log = [SELECT Id, Cotacao__c  FROM Log__c WHERE Tipo__c =: LogTipo.WEBHOOK_COBRANCA_REJEITADA];

        System.assert(log != null, 'Deveria ter gerado um log do tipo WebHook Fatura Emitida');
        System.assert(log.Cotacao__c != null, 'Deveria ter vinculado o log a cotação');

        opp = TestUtils.obterPrimeiraOportunidadeEncontrada();
        System.assertNotEquals(OpportunityPickListsValues.PENDENTE, opp.StageName);
        System.assertNotEquals(OpportunityPickListsValues.VALIDACAO_DADOS_BANCARIOS, opp.Tipo_de_Pendencia__c);
        System.assertNotEquals(null, opp.Epoch_Vindi_Fatura__c);
        System.assertNotEquals(null, opp.IdVindiFatura__c);
    }

}