@isTest
public class FaturaCanceladaTaxaVerificUseCaseTest {
    
    @TestSetup
    public static void criarDados() {

        Account conta = TestUtils.criarConta(true);
        conta.Numero_do_Documento_1__c = '40048847054';
        update conta;
        TestUtils.criarContato(conta, true);
        TestUtils.criarContratoPai(conta, true);
        Opportunity opp = TestUtils.criarOportunidade(conta, OpportunityPickListsValues.DEBITO_CONTA, false);
        opp.IdVindiFatura__c = '3821392';
        opp.Epoch_Vindi_Fatura__c = '1.637.083.956.628';
        insert opp;

    }

    @isTest
    public static void webHookFaturaCanceladaTaxaVerificacaoTest() {
        
        String payload = '{"event":{"type": "bill_canceled","created_at": "2020-08-21T15:54:38.963-03:00","data": {"bill": {"id": 3821392,"code": "1.637.083.956.628","status": "canceled","subscription": {"id": null,"code": "1.637.083.956.628","bill_items": [{"amount": "-5.0","quantity": null,"pricing_range_id": null,"description": null,"pricing_schema": null,"product": {"id": 57690,"name": "curso 1","code": null},"discount": {"amount": null}}]}}}}}';

        RestRequest request = new RestRequest();
        RestResponse response = new RestResponse();

        request.requestUri = '/services/apexrest/montreal/pushwebhook';
        request.httpMethod = 'POST';
        request.addHeader('Content-Type', 'application/json');
        request.requestBody  = Blob.valueOf(payload);
        RestContext.request = request;
        RestContext.response = response;

        Test.startTest();
        WebHookController.handleNotification();
        Test.stopTest();


        Opportunity opportunity = [SELECT 
                                                Tipo_de_Pendencia__c,
                                                Retorno_Vindi__c,
                                                IdVindiFatura__c,
                                                Epoch_Vindi_Fatura__c,
                                                StageName
                                            FROM Opportunity
                                            LIMIT 1];

        System.AssertEquals(OpportunityPickListsValues.VALIDACAO_DADOS_BANCARIOS, opportunity.Tipo_de_Pendencia__c);
        System.AssertEquals('Fatura cancelada', opportunity.Retorno_Vindi__c);
        System.AssertEquals(null, opportunity.IdVindiFatura__c);
        System.AssertEquals(null, opportunity.Epoch_Vindi_Fatura__c);
        System.AssertEquals(OpportunityPickListsValues.PENDENTE, opportunity.StageName);

    }

}