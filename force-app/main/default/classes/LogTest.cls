@isTest
public  class LogTest {

    @isTest
    public static void gerarLogsTest() {
        Account conta = TestUtils.criarConta(true);
        Contact contato = TestUtils.criarContato(conta, true);
        Opportunity opp = TestUtils.criarOportunidade(conta, contato, OpportunityPickListsValues.CARTAO_CREDITO, true);
        SBQQ__Quote__c cotacao = TestUtils.criarCotacao(opp,  OpportunityPickListsValues.CARTAO_CREDITO, true);

        Log log = new Log();
        log.add(LogTipo.INTEGRACAO_VINDI, 'request body', cotacao.Id, 'response body');
        log.add(LogTipo.INTEGRACAO_VINDI, 'request body', 'response body');
        log.add(conta, LogTipo.INTEGRACAO_VINDI, 'request body', 'response body');
        log.setConta(conta);
        log.salvar();

        List<Log__c> logs = [SELECT Id FROM Log__c];
        System.assertEquals(3, logs.size());
    }

    @isTest
    public static void deveAdicionarLogSalvandoTest() {
        Test.startTest();
        Log log = new Log();
        log.adicionaLog(LogTipo.PONTUACAO_RESERVA_OMNIBEES, 'request', 'response', null, null);
        Test.stopTest();

        List<Log__c> logs = [SELECT Id FROM Log__c WHERE Tipo__c =: LogTipo.PONTUACAO_RESERVA_OMNIBEES];
        System.assert(!logs.isEmpty());
    }

    @isTest
    public static void gerarLogsRequisicaoTest() {
        Account conta = TestUtils.criarConta(true);
        Contact contato = TestUtils.criarContato(conta, true);
        Opportunity opp = TestUtils.criarOportunidade(conta, contato, OpportunityPickListsValues.CARTAO_CREDITO, true);
        SBQQ__Quote__c cotacao = TestUtils.criarCotacao(opp,  OpportunityPickListsValues.CARTAO_CREDITO, true);

        Test.startTest();
        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();

        StaticResourceCalloutMock clienteGetMock = new StaticResourceCalloutMock();
        clienteGetMock.setStaticResource('GetCustomerEmpty');
        multiStaticMock.addRequestMock('https://vindi.com.br/customers?query=registry_code:40048847054', clienteGetMock);

        Test.setMock(HttpCalloutMock.class, multiStaticMock);

        String endpoint = 'https://vindi.com.br/customers?query=registry_code:40048847054';
        HttpRequest req = new HttpRequest();
        HttpResponse res = new HttpResponse();
        req.setEndpoint(endpoint);
        req.setMethod('POST');
        Http h = new Http();
        res = h.send(req);
        Test.stopTest();

        Log log = new Log();
        log.add(req, res, LogTipo.INTEGRACAO_VINDI);
        log.setCotacao(cotacao.Id);
        log.setContaId(conta.id);
        log.setConta(conta);
        log.salvar();

        List<Log__c> logs = [SELECT Id FROM Log__c];
        System.assertEquals(1, logs.size());
    }

    @isTest
    public static void gerarLogsExcecaoTest() {
        try{
            Account a;
            a.Name = 'Teste';
        }catch(Exception ex) {
            new Log().excecao(ex);
        }

        List<Log__c> logs = [SELECT Id FROM Log__c];
        System.assertEquals(1, logs.size());
    }

    @isTest
    public static void gerarLogsExcecaoSemSalvarTest() {
        try{
            Account a;
            a.Name = 'Teste';
        }catch(Exception ex) {
            new Log().excecaoSemSalvar(ex);
        }

        List<Log__c> logs = [SELECT Id FROM Log__c];
        System.assertEquals(0, logs.size());
    }

    @isTest
    public static void gerarLogsExcecaoComCotacaoTest() {
        Account conta = TestUtils.criarConta(true);
        Contact contato = TestUtils.criarContato(conta, true);
        Opportunity opp = TestUtils.criarOportunidade(conta, contato, OpportunityPickListsValues.CARTAO_CREDITO, true);
        SBQQ__Quote__c cotacao = TestUtils.criarCotacao(opp,  OpportunityPickListsValues.CARTAO_CREDITO, true);

        try{
            Account a;
            a.Name = 'Teste';
        }catch(Exception ex) {
            new Log().excecao(ex, cotacao);
        }

        List<Log__c> logs = [SELECT Id FROM Log__c];
        System.assertEquals(1, logs.size());
    }
    
    @isTest
    public static void gerarLogsExcecaoComAssinaturaTest() {
        Account conta = TestUtils.criarConta(true);
        Contrato_Pai__c contratoPai = TestUtils.criarContratoPai(conta, true);
        Id bookPadraoId = Test.getStandardPricebookId();
        Contract contratoFilho = TestUtils.criarContratoFilho(false, conta, contratoPai, bookPadraoId);
        Product2 produto = TestUtils.criarProdutoCompletoDuplo();

        SBQQ__Subscription__c assinatura = TestUtils.criarAssinatura(false, conta, produto, contratoFilho);

        try{
            Account a;
            a.Name = 'Teste';
        }catch(Exception ex) {
            new Log().excecao(ex, assinatura);
        }

        List<Log__c> logs = [SELECT Id FROM Log__c];
        System.assertEquals(1, logs.size());
    }
    
    @isTest
    public static void gerarLogsExcecaoComResgateTest() {
        configurarCenarioComCriacaoDeResgate();
        Resgate__c resgate = TestUtils.obterPrimeiroResgateEncontrado();
        Case caso = TestUtils.obterPrimeiroCasoEncontrado();

        try{
            Account a;
            a.Name = 'Teste';
        }catch(Exception ex) {
            Log log = new Log();
            log.excecao(ex, resgate);
            log.setResgateId(resgate.id);
            log.setCasoId(caso.id);
        }

        List<Log__c> logs = [SELECT Id FROM Log__c];
        System.assertEquals(1, logs.size());
    }
    
    @isTest
    public static void execucaoAgendadaTest() {
        String classe = 'ClasseTestExecucaoAgendada';
        List<Account> contas = new List<Account>();

        Account conta = TestUtils.criarConta(true);
        conta.Name = 'Teste update';
        Account conta2 = TestUtils.criarConta(false);
        conta2.Email__c = 'testeup@teste.com';
        conta2.Numero_do_Documento_1__c = '74051974855';
        conta2.Name = 'Teste update2';
        insert conta2;
        contas.add(conta);
        contas.add(conta2);

        List<Database.SaveResult> resultados = Database.update(contas,false);   

        SObjectRepository.CustomSaveResult csResult = new SObjectRepository.CustomSaveResult(resultados);
        Test.startTest();
        new Log().execucaoAgendada(classe, csResult);
        Test.StopTest();
        
        List<Log__c> logs = [SELECT Id ,tipo__c FROM Log__c WHERE tipo__c =: LogTipo.TAREFAS_AGENDADAS];
        System.assertEquals(1, logs.size());
    }

    // método auxiliar
    private static void configurarCenarioComCriacaoDeResgate() {
        Account conta = TestUtils.criarConta(true);
        Contact contato = TestUtils.criarContato(conta, true);
        Opportunity opp = TestUtils.criarOportunidade(conta, contato, OpportunityPickListsValues.CARTAO_CREDITO, true);
        SBQQ__Quote__c cotacao = TestUtils.criarCotacao(opp,  OpportunityPickListsValues.CARTAO_CREDITO, true);
        Entitlement direito = TestUtils.criarDireito(true, conta);
        Administracao_de_Assuntos__c assunto = TestUtils.criarAssunto(true, direito);
        Case caso = TestUtils.criarCaso(true, conta, contato, assunto);
        Resgate__c resgate = TestUtils.criarResgate(true, conta, caso);
    }

}