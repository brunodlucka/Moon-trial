@isTest
public class CobrancaVindiCalloutTest {

    @TestSetup
    public static void criarDadosTest() {
        Account conta = TestUtils.criarConta(true);
        Contrato_Pai__c contratoPai = TestUtils.criarContratoPai(conta, true);

        Request_Parameters__c request = new Request_Parameters__c();
        request.Name = 'ReemiteCobrancaVindi';
        request.Endpoint__c = '/charges/';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'POST';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'Vindi';
        insert request;

        Request_Parameters__c request2 = new Request_Parameters__c();
        request2.Name = 'ConsultaCobrancaVindi';
        request2.Endpoint__c = '/charges/';
        request2.Content_Type__c = 'Application/json';
        request2.Method__c = 'GET';
        request2.TimeOut__c = 20000;
        request2.Named_Credential__c = 'Vindi';
        insert request2;

        Request_Parameters__c request3 = new Request_Parameters__c();
        request3.Name = 'VerificarAdimplenciaVindi';
        request3.Named_Credential__c = 'Vindi';
        request3.Endpoint__c = '/charges';
        request3.Content_Type__c = 'Application/json';
        request3.Method__c = 'GET';
        request3.TimeOut__c = 20000;
        insert request3;

        Empresa__c empresa = new Empresa__c();

        empresa.Name = 'ConsultaAdimplenciaDias';
        empresa.Valor__c = '3';

        insert empresa;
    }

    @isTest
    public static void reemitirCobrancaTest() {
        String idCobranca = '6156432';
        CobrancaVindiCallout.Charge charge = new CobrancaVindiCallout.Charge();
        charge.payment_method_code = 'bank_slip';

        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('PostReissueResource');
        mock.setStatusCode(200);
        Test.setMock(HttpCalloutMock.class, mock);

        Test.startTest();
        CobrancaVindiCallout vindiCallOut = new CobrancaVindiCallout();
        CobrancaVindiCallout.ChargeResponse chargeResponse = vindiCallOut.reemitirCobranca(charge, idCobranca);
        vindiCallOut.salvarLogs();
        Test.stopTest();

        System.assertEquals('6156435', chargeResponse.charge.id, 'O id da cobrança deveria ser 6156435');
        System.assertEquals('3016.44', chargeResponse.charge.amount, 'O valor da cobrança deveria ser 3016.44');
        System.assertEquals('pending', chargeResponse.charge.status, 'O status da cobrança deveria ser pending');
        System.assert(chargeResponse.charge.due_at != null, 'A data de vencimento da cobrança deveria ser 2022-01-10T23:59:59.000-03:00');
        System.assertEquals(null, chargeResponse.charge.paid_at, 'A data de pagamento da cobrança deveria ser nula');
        System.assertEquals(1, chargeResponse.charge.installments, 'O installments da cobrança deveria ser 1');
        System.assertEquals(0, chargeResponse.charge.attempt_count, 'O attempt_count da cobrança deveria ser 0');
        System.assertEquals('https://sandbox-app.vindi.com.br/customer/charges/6156435?b=5751777&m=6236&t=5098c7fe-0ec4-49cc-a226-b9c4e6ff9912', chargeResponse.charge.print_url, 'O link do boleto deveria ser https://sandbox-app.vindi.com.br/customer/charges/6156435?b=5751777&m=6236&t=5098c7fe-0ec4-49cc-a226-b9c4e6ff9912');
        System.assertEquals('2022-01-04T15:03:10.000-03:00', chargeResponse.charge.created_at, 'A data de criação da cobrança deveria ser 2022-01-04T15:03:10.000-03:00');
        System.assertEquals('2022-01-04T15:03:10.000-03:00', chargeResponse.charge.updated_at, 'A data de atualização da cobrança deveria ser 2022-01-04T15:03:10.000-03:00');
        System.assertEquals('bank_slip', chargeResponse.charge.payment_method.code, 'O método de pagamento da cobrança deveria ser boleto');
        System.assertEquals('6236', chargeResponse.charge.payment_method.id, 'O id método de pagamento da cobrança deveria ser 6236');
        System.assertEquals('Boleto bancario', chargeResponse.charge.payment_method.public_name, 'O método de pagamento da cobrança deveria ser boleto');
        System.assertEquals('Boleto Bancario', chargeResponse.charge.payment_method.name, 'O método de pagamento da cobrança deveria ser boleto');
        System.assertEquals(5751777, chargeResponse.charge.bill.id, 'O id da fatura da cobrança deveria ser 5751777');
        System.assertEquals(1145125, chargeResponse.charge.customer.id, 'O id do cliente da cobrança deveria ser 1145125');
        System.assertEquals('Gabriel Teste 28 AssinaturaMontrealViaSiteUseCase', chargeResponse.charge.customer.name, 'O nome do cliente da cobrança deveria ser Gabriel Teste 28 AssinaturaMontrealViaSiteUseCase');
        System.assertEquals('gabrieltesteint28@teste.com', chargeResponse.charge.customer.email, 'O email do cliente da cobrança deveria ser gabrieltesteint28@teste.com');
        System.assertEquals('34191.75009 00011.951118 11111.160005 1 88610000301644', chargeResponse.charge.last_transaction.gateway_response_fields.typable_barcode, 'O código de barras deveria ser esse');
        System.assert(chargeResponse.charge.isBoleto(), 'Deveria ser boleto');
    }

    @isTest
    public static void consultarCobrancaTest() {
        String idCobranca = '6156432';

        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('GetChargeResource');
        mock.setStatusCode(200);
        Test.setMock(HttpCalloutMock.class, mock);

        Test.startTest();
        CobrancaVindiCallout vindiCallOut = new CobrancaVindiCallout();
        CobrancaVindiCallout.ChargeResponse chargeResponse = vindiCallOut.consultarCobranca(idCobranca);
        vindiCallOut.salvarLogs();
        Test.stopTest();

        System.assertEquals('6156432', chargeResponse.charge.id, 'O id da cobrança deveria ser 6156435');
        System.assertEquals('3016.44', chargeResponse.charge.amount, 'O valor da cobrança deveria ser 3016.44');
        System.assertEquals('canceled', chargeResponse.charge.status, 'O status da cobrança deveria ser canceled');
        System.assert(chargeResponse.charge.due_at != null, 'A data de vencimento da cobrança deveria ser 2022-01-10T23:59:59.000-03:00');
        System.assertEquals(null, chargeResponse.charge.paid_at, 'A data de pagamento da cobrança deveria ser nula');
        System.assertEquals(1, chargeResponse.charge.installments, 'O installments da cobrança deveria ser 1');
        System.assertEquals(1, chargeResponse.charge.attempt_count, 'O attempt_count da cobrança deveria ser 1');
        System.assertEquals(null, chargeResponse.charge.print_url, 'O link do boleto deveria ser nulo');
        System.assertEquals('2022-01-04T14:57:01.000-03:00', chargeResponse.charge.created_at, 'A data de criação da cobrança deveria ser 2022-01-04T14:57:01.000-03:00');
        System.assertEquals('2022-01-04T15:03:09.000-03:00', chargeResponse.charge.updated_at, 'A data de atualização da cobrança deveria ser 2022-01-04T15:03:09.000-03:00');
        System.assertEquals('bank_debit', chargeResponse.charge.payment_method.code, 'O método de pagamento da cobrança deveria ser débito');
        System.assertEquals('6556', chargeResponse.charge.payment_method.id, 'O id método de pagamento da cobrança deveria ser 6556');
        System.assertEquals('Debito em conta', chargeResponse.charge.payment_method.public_name, 'O método de pagamento da cobrança deveria ser débito');
        System.assertEquals('Debito em Conta (Todos os Bancos)', chargeResponse.charge.payment_method.name, 'O método de pagamento da cobrança deveria ser débito');
        System.assertEquals(5751777, chargeResponse.charge.bill.id, 'O id da fatura da cobrança deveria ser 5751777');
        System.assertEquals(1145125, chargeResponse.charge.customer.id, 'O id do cliente da cobrança deveria ser 1145125');
        System.assertEquals('Gabriel Teste 28 AssinaturaMontrealViaSiteUseCase', chargeResponse.charge.customer.name, 'O nome do cliente da cobrança deveria ser Gabriel Teste 28 AssinaturaMontrealViaSiteUseCase');
        System.assertEquals('gabrieltesteint28@teste.com', chargeResponse.charge.customer.email, 'O email do cliente da cobrança deveria ser gabrieltesteint28@teste.com');
    }

    @isTest
    public static void erroServicoAoReemitirCobrancaTest() {
        String idCobranca = '123';
        CobrancaVindiCallout.Charge charge = new CobrancaVindiCallout.Charge();
        charge.payment_method_code = 'bank_slip';

        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('PostReissueFailResource');
        mock.setStatusCode(500);
        Test.setMock(HttpCalloutMock.class, mock);

        try {
            Test.startTest();
            CobrancaVindiCallout vindiCallOut = new CobrancaVindiCallout();
            CobrancaVindiCallout.ChargeResponse chargeResponse = vindiCallOut.reemitirCobranca(charge, idCobranca);
            Test.stopTest();
        } catch (Exception e) {
            System.assert(e.getMessage().contains('id":"not_found"'));
        }
    }

    @isTest
    public static void erroServicoAoConsultarCobrancaTest() {
        String idCobranca = '123';

        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('PostReissueFailResource');
        mock.setStatusCode(500);
        Test.setMock(HttpCalloutMock.class, mock);

        try {
            Test.startTest();
            CobrancaVindiCallout vindiCallOut = new CobrancaVindiCallout();
            CobrancaVindiCallout.ChargeResponse chargeResponse = vindiCallOut.consultarCobranca(idCobranca);
            Test.stopTest();
        } catch (Exception e) {
            System.assert(e.getMessage().contains('id":"not_found"'));
        }
    }

    @isTest
    public static void verificarClienteInadimplenteTest() {

        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        conta.Id_Vindi__c = '1260087';
        conta.Name = 'Gabriel Teste 2 Webhook';
        conta.Email__c = 'gabrielteste2webhook@teste.com';
        update conta;

        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('GetConsultaInadimplenciaVindi');
        mock.setStatusCode(200);
        Test.setMock(HttpCalloutMock.class, mock);


        Test.startTest();
        CobrancaVindiCallout vindiCallOut = new CobrancaVindiCallout();
        CobrancaVindiCallout.ChargeResponse chargeResponse = vindiCallOut.consultarCobrancasAbertasPeloIdDoCliente(conta.Id_Vindi__c);
        vindiCallOut.salvarLogs();
        Test.stopTest();
        
        System.assertEquals('5849059', chargeResponse.charges[0].id);
        System.assertEquals('pending', chargeResponse.charges[0].status);
        System.assertEquals(null, chargeResponse.charges[0].paid_at);
    }

    @isTest
    public static void erroAoVerificarClienteAdimplenteTest() {

        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        conta.Id_Vindi__c = '1260087';
        conta.Name = 'Gabriel Teste 2 Webhook';
        conta.Email__c = 'gabrielteste2webhook@teste.com';
        update conta;

        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('PostReissueFailResource');
        mock.setStatusCode(500);
        Test.setMock(HttpCalloutMock.class, mock);

        Boolean exceptionWasThrown = false;

        try {
            Test.startTest();
            CobrancaVindiCallout vindiCallOut = new CobrancaVindiCallout();
            CobrancaVindiCallout.ChargeResponse chargeResponse = vindiCallOut.consultarCobrancasAbertasPeloIdDoCliente(conta.Id_Vindi__c);
            Test.stopTest();
        } catch (Exception e) {
            exceptionWasThrown = true;
        }

        System.assert(exceptionWasThrown);
    }
    
    @isTest
    public static void consultarFaturaPorCustomerIdVindiTest() {

        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        conta.Id_Vindi__c = '1260087';
        conta.Name = 'Gabriel Teste 2 Webhook';
        conta.Email__c = 'gabrielteste2webhook@teste.com';
        update conta;

        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('GetConsultaInadimplenciaVindi');
        mock.setStatusCode(200);
        Test.setMock(HttpCalloutMock.class, mock);


        Test.startTest();
        CobrancaVindiCallout vindiCallOut = new CobrancaVindiCallout();
        CobrancaVindiCallout.ChargeResponse chargeResponse = vindiCallOut.consultarCobrancaPor(conta.Id_Vindi__c, Date.today());
        vindiCallOut.salvarLogs();
        Test.stopTest();
        
        System.assertEquals('5849059', chargeResponse.charges[0].id);
        System.assertEquals('pending', chargeResponse.charges[0].status);
        System.assertEquals(null, chargeResponse.charges[0].paid_at);
    }
}