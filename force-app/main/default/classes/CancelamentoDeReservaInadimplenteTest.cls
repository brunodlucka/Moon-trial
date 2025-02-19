@isTest
public class CancelamentoDeReservaInadimplenteTest {
    
    @TestSetup
    static void makeData() {

        TriggerFlow__c caseTrigger = new TriggerFlow__c();
        caseTrigger.Caso_Trigger__c = true;        
        insert caseTrigger;

        Account conta = TestUtils.criarConta(true);

        Contact contato = TestUtils.criarContato(conta, true);

        Entitlement direito = TestUtils.criarDireito(true, conta);
        
        Administracao_de_Assuntos__c assuntoCobranca = TestUtils.criarAssunto(false, direito);
        assuntoCobranca.Id_externo__c = 'AS-0083';
        insert assuntoCobranca;

        Administracao_de_Assuntos__c assuntoCancelamentoDeReserva = TestUtils.criarAssuntoCancelamentoDeReservaInadimplente(true);

        Case casoAbertoDeCobranca = TestUtils.criarCaso(false, conta, contato, assuntoCobranca);
        casoAbertoDeCobranca.Status = CasePickListsValues.NOVO;
        casoAbertoDeCobranca.RecordTypeId = CasoTipoDeRegistro.COBRANCA;
        casoAbertoDeCobranca.QuantidadeDeFaturas__c = 1;
        casoAbertoDeCobranca.ValorTotalEmAtraso__c = 100;
        casoAbertoDeCobranca.VencimentoDaFaturaMaisAntiga__c = System.today().addDays(-10);
        casoAbertoDeCobranca.Ids_Faturas_Inadimplentes_Vindi__c = '12345678#2025-02-17,';
        insert casoAbertoDeCobranca;
        
        Resgate__c resgate = new Resgate__c();
        resgate.Conta__c = conta.Id;
        resgate.Status__c = ResgatePickListsValues.CONFIRMADO;
        resgate.RecordTypeId = ResgateTipoDeRegistro.RESERVA;
        resgate.Check_in__c = System.today().addDays(10);
        insert resgate;
    }

    @isTest
    public static void cancelamentoDeReservaInadimplenteTeste() {

        String payload = '{"event":{"type":"charge_rejected","created_at":"2025-02-17T16:55:25.310-03:00","data":{"charge":{"id":14931458,"amount":"100.0","status":"pending","due_at":"2025-02-17T23:59:59.000-03:00","bill":{"id":12345679},"customer":{"id":1260087,"name":"Test Account","email":"email@test.com"},"payment_method":{"type":"PaymentMethod::CreditCard","public_name":"Cartão de crédito","name":"Cartão de crédito","id":6182,"code":"credit_card"}}}}}';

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

        Administracao_de_Assuntos__c assuntoCancelamentoDeReserva = [
            SELECT Id 
            FROM Administracao_de_Assuntos__c 
            WHERE Id_externo__c = 'AS-0102' 
            AND Ativo__c = true 
            LIMIT 1
        ];

        List<Case> casosGerados = [SELECT Id FROM Case WHERE Assunto__c =: assuntoCancelamentoDeReserva.Id];

        Assert.areEqual(1, casosGerados.size(), 'Um caso de cancelamento de reserva deveria ter sido criado. Quantidade atual criada: ' + casosGerados.size());
    }
}