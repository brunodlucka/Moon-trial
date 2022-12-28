@isTest
public class WebHookCobrancaInadimplenciaUseCaseTest {

    @testSetup
    public static void criarDadosTest() {
        Account conta = TestUtils.criarConta(true);
        Contact contato = TestUtils.criarContato(conta, true);
        Entitlement direito = TestUtils.criarDireito(true, conta);
        Administracao_de_Assuntos__c assunto = TestUtils.criarAssunto(true, direito);
        
        List<Empresa__c> configs = new List<Empresa__c>();
		Empresa__c config = new Empresa__c();        
        config = new Empresa__c();
        config.Name = 'TentativaConsultaCartaoCredito';
        config.Valor__c = '5';
        configs.add(config);
        
        config = new Empresa__c();
        config.Name = 'TentativaConsultaCartaoDebito';
        config.Valor__c = '1';
        configs.add(config);

        insert configs;
    }

    @isTest
    public static void envioWebHookCartaoDeCreditoECincoTentativasDeveGerarCasoTest() {
        Account conta = [SELECT Id, Name FROM Account];
        Contact contato = [SELECT Id, Name FROM Contact];
        Administracao_de_Assuntos__c assunto = [SELECT Id, Name FROM Administracao_de_Assuntos__c];

        String payload = '{"event":{"type":"charge_rejected","created_at":"2020-08-21T10:54:19.965-03:00","data":{"charge": {"updated_at": "2021-11-11T18:38:36.000Z","status": "pending","attempt_count": 5,"amount": "296.45","bill": {"id": 5990103,"code": null},"customer": {"name": "Test Account","id": "1260087","email": "email@test.com"},"payment_method": {"type": "PaymentMethod::CreditCard","public_name": "Cartão de crédito","name": "Cartão de crédito","id": 6182,"code": "credit_card"},"next_attempt": "2021-11-14T03:00:00.000Z","last_transaction": {"transaction_type": "charge","status": "rejected","installments": 1,"id": 5771561,"gateway_transaction_id": "6707435f-a5ac-4043-9f5f-5eb1857c4a3c","gateway_response_code": "51","gateway_message": "Saldo insuficiente","gateway_authorization": "","created_at": "2021-11-11T18:46:26.000Z","amount": "296.45"},"installments": 1,"id": 5849059,"due_at": "2021-10-16T02:59:59.000Z"}}}}';

        RestRequest request = new RestRequest(); 
        RestResponse response = new RestResponse();

        request.requestUri = '/services/apexrest/montreal/pushwebhook';
        request.httpMethod = 'POST';
        request.addHeader('Content-Type', 'application/json');
        request.requestBody  = Blob.valueOf(payload);
        RestContext.request = request;
        RestContext.response = response;
        System.debug('RestContext.request >>> ' + RestContext.request);

        WebHookController.handleNotification();
		
        Case caso = [SELECT Id, Assunto__c, Categoria__c, Id_Fatura_Vindi__c, AccountId FROM Case];
        System.debug('Caso gerado: ' + caso);
        System.assert(caso != null, 'Deveria ter gerado um caso');
		
        Log__c log = [SELECT Id, Name, Tipo__c  FROM Log__c WHERE Tipo__c =: LogTipo.WEBHOOK_COBRANCA_REJEITADA];
        System.debug('Log de Cobrança Rejeitada: ' + log);
        System.assert(log != null, 'Deveria ter gerado um log do tipo WebHook Cobrança Rejeitada');
    }

    @isTest
    public static void envioWebHookDebitoEmContaEUmaTentativaDeveGerarCasoTest() {
        Account conta = [SELECT Id, Name FROM Account];
        Contact contato = [SELECT Id, Name FROM Contact];
        Administracao_de_Assuntos__c assunto = [SELECT Id, Name FROM Administracao_de_Assuntos__c];

        String payload = '{"event":{"type":"charge_rejected","created_at":"2020-08-21T10:54:19.965-03:00","data":{"charge": {"updated_at": "2021-11-11T18:38:36.000Z","status": "pending","attempt_count": 1,"amount": "296.45","bill": {"id": 5990103,"code": null},"customer": {"name": "Test Account","id": 1260087,"email": "email@test.com"},"payment_method": {"type": "PaymentMethod::BankDebit","public_name": "Débito em Conta","name": "Débito em Conta","code": "bank_debit"},"next_attempt": "2021-11-14T03:00:00.000Z","last_transaction": {"transaction_type": "charge","status": "rejected","installments": 1,"id": 5771561,"gateway_transaction_id": "6707435f-a5ac-4043-9f5f-5eb1857c4a3c","gateway_response_code": "51","gateway_message": "Saldo insuficiente","gateway_authorization": "","created_at": "2021-11-11T18:46:26.000Z","amount": "296.45"},"installments": 1,"id": 5849059,"due_at": "2021-10-16T02:59:59.000Z"}}}}';

        RestRequest request = new RestRequest();
        RestResponse response = new RestResponse();

        request.requestUri = '/services/apexrest/montreal/pushwebhook';
        request.httpMethod = 'POST';
        request.addHeader('Content-Type', 'application/json');
        request.requestBody  = Blob.valueOf(payload);
        RestContext.request = request;
        RestContext.response = response;
        System.debug('RestContext.request >>> ' + RestContext.request);

        WebHookController.handleNotification();

        Case caso = [SELECT Id, Assunto__c, Categoria__c, Id_Fatura_Vindi__c, AccountId FROM Case];
        System.debug('Caso gerado: ' + caso);
        System.assert(caso != null, 'Deveria ter gerado um caso');

        Log__c log = [SELECT Id, Name, Tipo__c  FROM Log__c WHERE Tipo__c =: LogTipo.WEBHOOK_COBRANCA_REJEITADA];
        System.debug('Log de Cobrança Rejeitada: ' + log);
        System.assert(log != null, 'Deveria ter gerado um log do tipo WebHook Cobrança Rejeitada');
    }

    @isTest
    public static void statusDoChargeDiferenteDePendenteNaoDeveGerarCasoTest() {
        Account conta = [SELECT Id, Name FROM Account];
        Contact contato = [SELECT Id, Name FROM Contact];
        Administracao_de_Assuntos__c assunto = [SELECT Id, Name FROM Administracao_de_Assuntos__c];

        String payload = '{"event":{"type":"charge_rejected","created_at":"2020-08-21T10:54:19.965-03:00","data":{"charge": {"updated_at": "2021-11-11T18:38:36.000Z","status": "batata","attempt_count": 1,"amount": "296.45","bill": {"id": 5990103,"code": null},"customer": {"name": "Test Account","id": 1260087,"email": "email@test.com"},"payment_method": {"type": "PaymentMethod::BankDebit","public_name": "Débito em Conta","name": "Débito em Conta","code": "bank_debit"},"next_attempt": "2021-11-14T03:00:00.000Z","last_transaction": {"transaction_type": "charge","status": "rejected","installments": 1,"id": 5771561,"gateway_transaction_id": "6707435f-a5ac-4043-9f5f-5eb1857c4a3c","gateway_response_code": "51","gateway_message": "Saldo insuficiente","gateway_authorization": "","created_at": "2021-11-11T18:46:26.000Z","amount": "296.45"},"installments": 1,"id": 5849059,"due_at": "2021-10-16T02:59:59.000Z"}}}}';

        RestRequest request = new RestRequest();
        RestResponse response = new RestResponse();

        request.requestUri = '/services/apexrest/montreal/pushwebhook';
        request.httpMethod = 'POST';
        request.addHeader('Content-Type', 'application/json');
        request.requestBody  = Blob.valueOf(payload);
        RestContext.request = request;
        RestContext.response = response;
        System.debug('RestContext.request >>> ' + RestContext.request);

        WebHookController.handleNotification();

        List<Case> casos = [SELECT Id, Assunto__c, Categoria__c, AccountId FROM Case];
        System.assertEquals(0, casos.size(), 'Não deveria ter gerado um caso');
    }

    @isTest
    public static void statusDaLastTransactionDiferenteDeRejeitadaNaoDeveGerarCasoTest() {
        Account conta = [SELECT Id, Name FROM Account];
        Contact contato = [SELECT Id, Name FROM Contact];
        Administracao_de_Assuntos__c assunto = [SELECT Id, Name FROM Administracao_de_Assuntos__c];

        String payload = '{"event":{"type":"charge_rejected","created_at":"2020-08-21T10:54:19.965-03:00","data":{"charge": {"updated_at": "2021-11-11T18:38:36.000Z","status": "pending","attempt_count": 1,"amount": "296.45","bill": {"id": 5990103,"code": null},"customer": {"name": "Test Account","id": 1260087,"email": "email@test.com"},"payment_method": {"type": "PaymentMethod::BankDebit","public_name": "Débito em Conta","name": "Débito em Conta","code": "bank_debit"},"next_attempt": "2021-11-14T03:00:00.000Z","last_transaction": {"transaction_type": "charge","status": "batata","installments": 1,"id": 5771561,"gateway_transaction_id": "6707435f-a5ac-4043-9f5f-5eb1857c4a3c","gateway_response_code": "51","gateway_message": "Saldo insuficiente","gateway_authorization": "","created_at": "2021-11-11T18:46:26.000Z","amount": "296.45"},"installments": 1,"id": 5849059,"due_at": "2021-10-16T02:59:59.000Z"}}}}';

        RestRequest request = new RestRequest();
        RestResponse response = new RestResponse();

        request.requestUri = '/services/apexrest/montreal/pushwebhook';
        request.httpMethod = 'POST';
        request.addHeader('Content-Type', 'application/json');
        request.requestBody  = Blob.valueOf(payload);
        RestContext.request = request;
        RestContext.response = response;
        System.debug('RestContext.request >>> ' + RestContext.request);

        WebHookController.handleNotification();

        List<Case> casos = [SELECT Id, Assunto__c, Categoria__c, AccountId FROM Case];
        System.assertEquals(0, casos.size(), 'Não deveria ter gerado um caso');
    }

    @isTest
    public static void contaSemIdAssinaturaNaoDeveGerarCasoTest() {
        Account conta = [SELECT Id, Name FROM Account];
        Contact contato = [SELECT Id, Name FROM Contact];
        conta.Id_Assinatura_Vindi__c = '';
        update conta;
        Administracao_de_Assuntos__c assunto = [SELECT Id, Name FROM Administracao_de_Assuntos__c];

        String payload = '{"event":{"type":"charge_rejected","created_at":"2020-08-21T10:54:19.965-03:00","data":{"charge": {"updated_at": "2021-11-11T18:38:36.000Z","status": "pending","attempt_count": 1,"amount": "296.45","bill": {"id": 5990103,"code": null},"customer": {"name": "Test Account","id": 1260087,"email": "email@test.com"},"payment_method": {"type": "PaymentMethod::BankDebit","public_name": "Débito em Conta","name": "Débito em Conta","code": "bank_debit"},"next_attempt": "2021-11-14T03:00:00.000Z","last_transaction": {"transaction_type": "charge","status": "rejected","installments": 1,"id": 5771561,"gateway_transaction_id": "6707435f-a5ac-4043-9f5f-5eb1857c4a3c","gateway_response_code": "51","gateway_message": "Saldo insuficiente","gateway_authorization": "","created_at": "2021-11-11T18:46:26.000Z","amount": "296.45"},"installments": 1,"id": 5849059,"due_at": "2021-10-16T02:59:59.000Z"}}}}';

        RestRequest request = new RestRequest();
        RestResponse response = new RestResponse();

        request.requestUri = '/services/apexrest/montreal/pushwebhook';
        request.httpMethod = 'POST';
        request.addHeader('Content-Type', 'application/json');
        request.requestBody  = Blob.valueOf(payload);
        RestContext.request = request;
        RestContext.response = response;
        System.debug('RestContext.request >>> ' + RestContext.request);

        WebHookController.handleNotification();

        List<Case> casos = [SELECT Id, Assunto__c, Categoria__c, AccountId FROM Case];
        System.assertEquals(0, casos.size(), 'Não deveria ter gerado um caso');
    }

    @isTest
    public static void casoAbertoParaFaturaExistenteNaoDeveGerarNovoCasoTest() {
        Account conta = [SELECT Id, Name FROM Account];
        Contact contato = [SELECT Id, Name FROM Contact];
        Administracao_de_Assuntos__c assunto = [SELECT Id, Name, Direito__c FROM Administracao_de_Assuntos__c];
        Case caso = TestUtils.criarCaso(true, conta, contato, assunto);
        caso.Id_Fatura_Vindi__c = '5990103';
        update caso;
        System.debug('Caso já aberto para essa Fatura: ' + caso);

        String payload = '{"event":{"type":"charge_rejected","created_at":"2020-08-21T10:54:19.965-03:00","data":{"charge": {"updated_at": "2021-11-11T18:38:36.000Z","status": "pending","attempt_count": 1,"amount": "296.45","bill": {"id": 5990103,"code": null},"customer": {"name": "Test Account","id": 1260087,"email": "email@test.com"},"payment_method": {"type": "PaymentMethod::BankDebit","public_name": "Débito em Conta","name": "Débito em Conta","code": "bank_debit"},"next_attempt": "2021-11-14T03:00:00.000Z","last_transaction": {"transaction_type": "charge","status": "rejected","installments": 1,"id": 5771561,"gateway_transaction_id": "6707435f-a5ac-4043-9f5f-5eb1857c4a3c","gateway_response_code": "51","gateway_message": "Saldo insuficiente","gateway_authorization": "","created_at": "2021-11-11T18:46:26.000Z","amount": "296.45"},"installments": 1,"id": 5849059,"due_at": "2021-10-16T02:59:59.000Z"}}}}';

        RestRequest request = new RestRequest();
        RestResponse response = new RestResponse();

        request.requestUri = '/services/apexrest/montreal/pushwebhook';
        request.httpMethod = 'POST';
        request.addHeader('Content-Type', 'application/json');
        request.requestBody  = Blob.valueOf(payload);
        RestContext.request = request;
        RestContext.response = response;
        System.debug('RestContext.request >>> ' + RestContext.request);

        WebHookController.handleNotification();

        List<Case> casos = [SELECT Id, Assunto__c, Categoria__c, AccountId FROM Case];
        System.assertEquals(1, casos.size(), 'Não deveria ter gerado mais de um caso');
    }

    @isTest
    public static void payloadIncompletoDeveGerarLogExcecaoTest() {
        Account conta = [SELECT Id, Name FROM Account];
        Contact contato = [SELECT Id, Name FROM Contact];
        Administracao_de_Assuntos__c assunto = [SELECT Id, Name FROM Administracao_de_Assuntos__c];

        String payload = '';

        RestRequest request = new RestRequest();
        RestResponse response = new RestResponse();

        request.requestUri = '/services/apexrest/montreal/pushwebhook';
        request.httpMethod = 'POST';
        request.addHeader('Content-Type', 'application/json');
        request.requestBody  = Blob.valueOf(payload);
        RestContext.request = request;
        RestContext.response = response;
        System.debug('RestContext.request >>> ' + RestContext.request);

        WebHookController.handleNotification();

        Log__c log = [SELECT Id, Name, Tipo__c FROM Log__c WHERE Tipo__c =: LogTipo.EXCECAO];
        System.debug('Log de Exceção: ' + log);
        System.assert(log != null, 'Deveria ter gerado um log de exceção');
    }

    @isTest
    public static void casoAbertoDeCobrancaManualDeveVincularOMesmoProtocoloEProprietario() {
        Account conta = [SELECT Id, Name FROM Account];
        Contact contato = [SELECT Id, Name FROM Contact];
        
        Administracao_de_Assuntos__c assunto = [SELECT Id, Name, Direito__c, Id_externo__c FROM Administracao_de_Assuntos__c];
        assunto.Id_externo__c = 'AS-0083';
        update assunto;

        Case caso = TestUtils.criarCaso(true, conta, contato, assunto);

        String payload = '{"event":{"type":"charge_rejected","created_at":"2020-08-21T10:54:19.965-03:00","data":{"charge": {"updated_at": "2021-11-11T18:38:36.000Z","status": "pending","attempt_count": 5,"amount": "296.45","bill": {"id": 5990103,"code": null},"customer": {"name": "Test Account","id": "1260087","email": "email@test.com"},"payment_method": {"type": "PaymentMethod::CreditCard","public_name": "Cartão de crédito","name": "Cartão de crédito","id": 6182,"code": "credit_card"},"next_attempt": "2021-11-14T03:00:00.000Z","last_transaction": {"transaction_type": "charge","status": "rejected","installments": 1,"id": 5771561,"gateway_transaction_id": "6707435f-a5ac-4043-9f5f-5eb1857c4a3c","gateway_response_code": "51","gateway_message": "Saldo insuficiente","gateway_authorization": "","created_at": "2021-11-11T18:46:26.000Z","amount": "296.45"},"installments": 1,"id": 5849059,"due_at": "2021-10-16T02:59:59.000Z"}}}}';

        RestRequest request = new RestRequest(); 
        RestResponse response = new RestResponse();

        request.requestUri = '/services/apexrest/montreal/pushwebhook';
        request.httpMethod = 'POST';
        request.addHeader('Content-Type', 'application/json');
        request.requestBody  = Blob.valueOf(payload);
        RestContext.request = request;
        RestContext.response = response;
        System.debug('RestContext.request >>> ' + RestContext.request);

        WebHookController.handleNotification();

        List<Case> casos = [SELECT Id, Assunto__c, Categoria__c, Id_Fatura_Vindi__c, AccountId, Protocolo__c FROM Case];
        System.assert(casos.size() == 2);
        System.assert(casos[0].Protocolo__c == casos[1].Protocolo__c);        
    }
}