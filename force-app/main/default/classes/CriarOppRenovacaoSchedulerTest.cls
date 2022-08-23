/**
 * @Author: Bruno Pereira
 * @Descrição: Classe Scheduler que efetua a criação de Oportunidades 
 *             de Renovação.
 * @Data: 23/03/2022
 */

@isTest
public class CriarOppRenovacaoSchedulerTest {
    public static final Decimal PRECO = 30.0;
    public static final Integer DIARIAS = 7;
    public static final String FORMA_PAGAMENTO = 'Cartão de Crédito';
    public static String CRON_EXP = '0 0 1 ? * FRI *';
    public static final Integer QUANTIDADE_REGISTRO = 10;

    @testSetup 
    static void criarDados() {
        List<Empresa__c> configs = new List<Empresa__c>();
        Empresa__c config = new Empresa__c();
        config.Name = 'CriarOppRenovacaoSchedulerBatchSize';
        config.Valor__c = '40';
        configs.add(config);

        config = new Empresa__c();
        config.Name = 'CriarQuoteRenovacaoSchedulerBatchSize';
        config.Valor__c = '40';
        configs.add(config);
        
        config = new Empresa__c();
        config.Name = 'GanharOppRenovacaoSchedulerBatchSize';
        config.Valor__c = '10';
        configs.add(config);
        insert configs;

        Id catalogoId = Test.getStandardPricebookId();
        Product2 produto = TestUtils.criarProdutoBasicoDuplo();
                 produto.SBQQ__SubscriptionPricing__c = 'Fixed Price';
        insert produto;

        PricebookEntry entradaTabelaPreco = TestUtils.criarPricebookEntry(catalogoId, produto, PRECO);

        List<SOBject> lista1 = new List<SObject>();

        for(Integer i = 1; i<=QUANTIDADE_REGISTRO; i++) {
            Account conta = TestUtils.criarConta(false);
                    conta.Email__c = 'testequantidade'+i+'@gmail.com.res';
                    conta.Numero_do_Documento_1__c = '75848676429';
                    conta.Name ='Teste '+i;
            lista1.add(conta);
         }
        lista1.sort();
        insert lista1;

        List<Account> contas = [SELECT ID,Numero_do_Documento_1__c, Email__c FROM Account];//inserindo contrato Pai e Contatos
        for(Account conta : contas){
            Contrato_Pai__c contratoPai = TestUtils.criarContratoPai(conta, false);
            lista1.add(contratoPai);

            Contact contato = TestUtils.criarContato(conta,false);
            contato.Email = conta.Email__c;
            lista1.add(contato);
        }
        lista1.sort();
        upsert lista1;

        List<Contrato_Pai__c> contratosPai = [SELECT ID,Conta__c FROM Contrato_Pai__c];
        List<Account> todasAsContas = [SELECT ID, (SELECT ID FROM Contacts) FROM Account];
        Map<String, Account> mapaContas = new Map<String, Account>();
        for(Account conta : todasAsContas){
            mapaContas.put(conta.id, conta);
        }

        List<Contact> todosContatos = [SELECT ID, AccountId FROM Contact];
        Map<String, Contact> mapaContatos = new Map<String, Contact>();
        for(Contact contato : todosContatos){
            mapaContatos.put(contato.id, contato);
        }

        for(Contrato_Pai__c contratoPai : contratosPai) {
            Account conta = mapaContas.get(String.valueOf(contratoPai.Conta__c));
            Contract contrato = TestUtils.criarContratoFilho(false, conta, contratoPai, catalogoId);
                     contrato.StartDate = Date.Today().addYears(-1).addDays(30);
            lista1.add(contrato);
        }
        lista1.sort();
        upsert lista1;

        List<Contract> contratos = [SELECT ID, AccountId FROM Contract];
        for(Contract contrato : contratos) {
            Account conta = mapaContas.get(String.valueOf(contrato.AccountId));
            Contact contato = mapaContatos.get(String.valueOf(conta.contacts[0].id));

            SBQQ__Subscription__c assinatura = TestUtils.criarAssinatura(false, conta, produto, contrato);
            Opportunity opp = TestUtils.criarOportunidade(conta, contato, FORMA_PAGAMENTO, false);
            lista1.add(opp);
        }
        lista1.sort();
        upsert lista1;

        List<Opportunity> oportunidades = [SELECT ID,AccountId, Account.Id From Opportunity];
        for(Opportunity opp : oportunidades) {
            SBQQ__Quote__c cotacao = TestUtils.criarCotacaoComPricebookId(opp, catalogoId, false);
                           cotacao.SBQQ__Account__c = opp.AccountId;
        }
        lista1.sort();
        upsert lista1;

        List<SBQQ__Quote__c> cotacoes = [SELECT ID From SBQQ__Quote__c];
        for(SBQQ__Quote__c cotacao : cotacoes) {
            SBQQ__QuoteLine__c linhaCotacao = TestUtils.criarLinhaDeCotacao(cotacao, produto, entradaTabelaPreco, DIARIAS);
            lista1.add(cotacao);
            lista1.add(linhaCotacao);
        }
        lista1.sort();
        upsert lista1;
    }

    @isTest
    static void testeCPQgrandeQuantidade_Test() {
        Test.startTest();
        String jobId = System.schedule('Criar Oportunidades de Renovacao',CRON_EXP, new CriarOportunidadeRenovacaoScheduler());
        CriarOportunidadeRenovacaoScheduler cc = new CriarOportunidadeRenovacaoScheduler();
        Id jobidBatch= Database.executeBatch(cc);
        Test.stopTest();

        List<Contract> contratos = [SELECT Id,SBQQ__RenewalForecast__c FROM Contract WHERE SBQQ__RenewalForecast__c = true];
        List<Opportunity> opts = [SELECT ID, Name FROM Opportunity WHERE Name =: 'Oportunidade de renovação'];
        List<Log__c> logs = [SELECT ID FROM Log__c];
        System.assertEquals(10, opts.size());
        System.assertEquals(10, contratos.size());
        System.assert(logs.size() != null);
    }

    @isTest
    static void testeCPQNenhumaQuantidade_Test() {
        List<Contract> contratos = [SELECT ID FROM Contract];
        for(Contract contrato : contratos) {
            contrato.StartDate= Date.Today();
        }
        update contratos;

        Test.startTest();
        String jobId = System.schedule('Criar Oporutnidades Renovacao',CRON_EXP, new CriarOportunidadeRenovacaoScheduler());
        CriarOportunidadeRenovacaoScheduler cc = new CriarOportunidadeRenovacaoScheduler();
        Id jobidBatch= Database.executeBatch(cc);
        Test.stopTest();

        List<Contract> contratosRenovaveis = [SELECT Id,SBQQ__RenewalForecast__c FROM Contract WHERE SBQQ__RenewalForecast__c = true];
        List<Opportunity> opts = [SELECT ID, Name FROM Opportunity WHERE Name =: 'Oportunidade de renovação'];
        System.assertEquals(0, opts.size());
        System.assertEquals(0, contratosRenovaveis.size());
    }
    
    /*@isTest
    static void testeCPQ_Catch_Test() {
        List<Empresa__c> configs = [SELECT Id, Name, Valor__c FROM Empresa__c]; 
        delete configs;

		configs = new List<Empresa__c>();
        Empresa__c config = new Empresa__c();
        config.Name = 'CriarOppRenovacaoSchedulerBatchSize';
        config.Valor__c = '40';
        configs.add(config);

        config = new Empresa__c();
        config.Name = 'CriarQuoteRenovacaoSchedulerBatchSize';
        config.Valor__c = '40';
        configs.add(config);
        
        config = new Empresa__c();
        config.Name = 'GanharOppRenovacaoSchedulerBatchSize';
        config.Valor__c = 'asd';
        configs.add(config);
        insert configs;

        Test.startTest();
        String jobId = System.schedule('Criar Oporutnidades Renovacao',CRON_EXP, new CriarOportunidadeRenovacaoScheduler());
        CriarOportunidadeRenovacaoScheduler cc = new CriarOportunidadeRenovacaoScheduler();
        Id jobidBatch= Database.executeBatch(cc);
        Test.stopTest();

        List<Contract> contratosRenovaveis = [SELECT Id,SBQQ__RenewalForecast__c FROM Contract WHERE SBQQ__RenewalForecast__c = true];
        List<Opportunity> opts = [SELECT ID, Name FROM Opportunity WHERE Name =: 'Oportunidade de renovação'];
        List<Log__c> logs = [SELECT ID FROM Log__c];
        System.assertEquals(0, opts.size());
        System.assertEquals(0, contratosRenovaveis.size());
        System.assert(logs.size() != null);
    }*/
}