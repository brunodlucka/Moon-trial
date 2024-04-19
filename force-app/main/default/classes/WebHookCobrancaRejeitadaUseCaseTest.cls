@isTest
public class WebHookCobrancaRejeitadaUseCaseTest {

    @TestSetup
    static void makeData() {
        Account conta = TestUtils.criarConta(true);
        Contact contato = TestUtils.criarContato(conta, true);
        
        Opportunity opp = TestUtils.criarOportunidade(conta, 'Cartão de Crédito', false);
        opp.StageName = OpportunityPickListsValues.VALIDACAO_DADOS_BANCARIOS;
        opp.Tipo_da_Oportunidade__c = OpportunityPickListsValues.ADESAO;
        insert opp;

        Entitlement direito = TestUtils.criarDireito(true, conta);
        Administracao_de_Assuntos__c assunto = TestUtils.criarAssunto(true, direito);

        Request_Parameters__c request = new Request_Parameters__c();
        request.Name = 'DeletaAssinaturaVindi';
        request.Endpoint__c = '/subscriptions/';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'DELETE';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'Vindi';
        insert request;

        List<Empresa__c> configs = new List<Empresa__c>();
		Empresa__c config = new Empresa__c();        
        config = new Empresa__c();
        config.Name = 'TentativaConsultaCartaoCredito';
        config.Valor__c = '1';
        configs.add(config);
        
        config = new Empresa__c();
        config.Name = 'TentativaConsultaCartaoDebito';
        config.Valor__c = '1';
        configs.add(config);

        insert configs;
    }

    @isTest
    public static void deveChamarWebHookDeCobrancaRejeitadaComSucesso() {
        StaticResourceCalloutMock mockDeletaAssinaturaVindi = new StaticResourceCalloutMock();
        mockDeletaAssinaturaVindi.setStaticResource('DeleteAssinaturaVindiResource');
        Test.setMock(HttpCalloutMock.class, mockDeletaAssinaturaVindi);
        
        String payload = '{"event":{"type":"charge_rejected","created_at":"2020-08-21T10:54:19.965-03:00","data":{"charge": {"updated_at": "2021-11-11T18:38:36.000Z","status": "pending","attempt_count": 5,"amount": "296.45","bill": {"id": 5990103,"code": null},"customer": {"name": "Test Account","id": "1260087","email": "email@test.com"},"payment_method": {"type": "PaymentMethod::CreditCard","public_name": "Cartão de crédito","name": "Cartão de crédito","id": 6182,"code": "credit_card"},"next_attempt": "2021-11-14T03:00:00.000Z","last_transaction": {"transaction_type": "charge","status": "rejected","installments": 1,"id": 5771561,"gateway_transaction_id": "6707435f-a5ac-4043-9f5f-5eb1857c4a3c","gateway_response_code": "51","gateway_message": "Saldo insuficiente","gateway_authorization": "","created_at": "2021-11-11T18:46:26.000Z","amount": "296.45"},"installments": 1,"id": 5849059,"due_at": "2021-10-16T02:59:59.000Z"}}}}';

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

        Account contaAtualizada = [SELECT Id, Id_Assinatura_Vindi__c FROM Account LIMIT 1];
        Opportunity oppAtualizada = [SELECT Id, StageName FROM Opportunity LIMIT 1];
        Case casoCobranca = [SELECT Id, Id_Fatura_Vindi__c FROM Case LIMIT 1];

        Assert.isNull(contaAtualizada.Id_Assinatura_Vindi__c);
        Assert.isTrue(oppAtualizada.StageName == OpportunityPickListsValues.PENDENTE);
        Assert.isNotNull(casoCobranca.Id_Fatura_Vindi__c);
    }
}