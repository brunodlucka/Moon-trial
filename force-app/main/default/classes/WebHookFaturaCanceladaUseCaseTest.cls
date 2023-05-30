@isTest
public class WebHookFaturaCanceladaUseCaseTest {

    
    @TestSetup
    public static void criarDados() {

        Account conta = TestUtils.criarConta(false);
        conta.Limite_de_Credito__c = 500000;
        conta.Data_Ulitma_Analise_Credito__c = Date.today();
        insert conta;

        Contact contato = TestUtils.criarContato(conta, true);

        Entitlement direito = TestUtils.criarDireito(true, conta);
        Administracao_de_Assuntos__c assunto = TestUtils.criarAssunto(true, direito);

        Case caso = TestUtils.criarCaso(true, conta, contato, assunto);
    }

    @isTest
    public static void recebimentoWebHookFaturaCanceladaTest() {
        Case casoAberto = TestUtils.obterPrimeiroCasoEncontrado();
        casoAberto.Status = CasePickListsValues.NOVO;
        casoAberto.RecordTypeId = CasoTipoDeRegistro.COBRANCA;
        casoAberto.Assunto__r.Name = 'Cobrança Manual';
        casoAberto.Id_Fatura_Vindi__c = '3821392';
        update casoAberto;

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

        Case caseUpdated = [SELECT Id,
                Status
                FROM Case 
                WHERE Id =: casoAberto.Id
                LIMIT 1];

        System.AssertEquals(CasePickListsValues.FINALIZADO, caseUpdated.Status);
        
    }
}