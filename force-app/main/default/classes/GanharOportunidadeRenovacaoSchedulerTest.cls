/**
 * @Author: Bruno Pereira
 * @Descrição: Classe Scheduler que efetua a criação de Oportunidades 
 *             de Renovação.
 * @Data: 23/03/2022
 */

@isTest
public class GanharOportunidadeRenovacaoSchedulerTest {
 public static final Decimal PRECO = 30.0;
    public static final Integer DIARIAS = 7;
    public static final String FORMA_PAGAMENTO = 'Cartão de Crédito';
    public static final String TIPO = 'Adesão';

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

        Account conta = TestUtils.criarConta(true);
        Contact contato = TestUtils.criarContato(conta,true);
        Opportunity op = TestUtils.criarOportunidade(conta, contato, FORMA_PAGAMENTO, false);
                    op.StageName = 'Fechado e Ganho';
                    op.CloseDate = Date.Today().addYears(-1);
                    op.Bypass_Validacao__c = true;
        insert op;
        Contrato_Pai__c cp = TestUtils.criarContratoPai(conta, true);

        SBQQ__Quote__c quote = TestUtils.criarCotacao(op, FORMA_PAGAMENTO, TIPO, false);
                       quote.SBQQ__Type__c = 'Adesão';
                       quote.SBQQ__Primary__c = true;
        insert quote;
        TestUtils.criarLinhaDeCotacao(quote, produto, entradaTabelaPreco, DIARIAS);

        Contract contratoFilho = TestUtils.criarContratoFilho(false, conta, cp, catalogoId, quote.Id, op.Id);
                 contratoFilho.StartDate = Date.today().addYears(-1);
                 contratoFilho.SBQQ__RenewalForecast__c = true;
                 contratoFilho.SBQQ__RenewalQuoted__c = true;
        insert contratoFilho;

        SBQQ__Quote__c quoteRenovacao = TestUtils.criarCotacao(op, FORMA_PAGAMENTO, TIPO, false);
                       quoteRenovacao.SBQQ__Type__c = 'Adesão';
        insert quoteRenovacao;
        TestUtils.criarLinhaDeCotacao(quoteRenovacao, produto, entradaTabelaPreco, DIARIAS);

        Opportunity opRenovacao = TestUtils.criarOportunidade(conta, contato, FORMA_PAGAMENTO, false);
                    opRenovacao.Name = 'Oportunidade de renovação';
                    opRenovacao.CloseDate = Date.today().addDays(-1);
                    opRenovacao.SBQQ__PrimaryQuote__c = quoteRenovacao.Id;
                    opRenovacao.Tipo_da_Oportunidade__c = 'Renovação';
                    opRenovacao.Bypass_Validacao__c = true;
                    opRenovacao.StageName = 'Em Renovação';
                    opRenovacao.RecordTypeId = Schema.SObjectType.Opportunity.getRecordTypeInfosByDeveloperName().get('Renovacao').getRecordTypeId();
        insert opRenovacao;
    }

    @isTest
    static void ganharOportunidadeRenovacao_Test() {
        List<Opportunity> ops = [SELECT ID, CloseDate,SBQQ__PrimaryQuote__c,StageName,Tipo_da_Oportunidade__c, Bypass_Validacao__c FROM Opportunity WHERE Tipo_da_Oportunidade__c =: 'Renovação'];
        ops[0].StageName = 'Em Renovação';
        ops[0].Bypass_Validacao__c = true;
        update ops[0];

        System.debug(ops[0].CloseDate);
        System.debug(ops[0].SBQQ__PrimaryQuote__c);
        System.debug(ops[0].StageName);
        System.debug(ops[0].Tipo_da_Oportunidade__c);

        Test.startTest();
         GanharOportunidadeRenovacaoScheduler cc = new GanharOportunidadeRenovacaoScheduler();
         Id jobidBatch= Database.executeBatch(cc);
        Test.stopTest();

        Opportunity op = [SELECT Id, StageName FROM Opportunity WHERE StageName =: 'Fechado Ganho' LIMIT 1];
        System.assertEquals('Fechado Ganho', op.StageName);
    }
}