@isTest
public class OpportunityRepositoryTest {

    private static final String IDS_TESTE = '3214';
    private static final String ID_INEXISTENTE = 'a1c05000000qAZlAAM';
    private static final String FORMA_PAGAMENTO = 'Cartão de Crédito';
	private static final String TIPO = 'Adesão';

    @TestSetup 
    static void setup(){
        Account conta = TestUtils.criarConta(true);
        Contact contato = TestUtils.criarContato(conta, true);
        Opportunity oportunidade = TestUtils.criarOportunidade(conta, OpportunityPickListsValues.CARTAO_CREDITO, false);
        Contrato_Pai__c contratoPai = TestUtils.criarContratoPai(conta, true);
        Contract contrato = TestUtils.criarContratoFilho(true, conta, contratoPai, Test.getStandardPricebookId());
        oportunidade.IdVindiFatura__c = IDS_TESTE;
        oportunidade.Epoch_Vindi_Fatura__c = IDS_TESTE;
        oportunidade.StageName = OpportunityPickListsValues.OPORTUNIDADE_NOVA;
        oportunidade.AccountId = conta.Id;
        oportunidade.SBQQ__RenewedContract__c = contrato.Id;
        insert oportunidade;
    }

    @isTest 
    static void obterPorIdTest() {
        Opportunity oportunidade = TestUtils.obterPrimeiraOportunidadeEncontrada();
        Opportunity oportunidadeResposta = new OpportunityRepository().obterPorId(oportunidade.Id);
        System.assertEquals(OpportunityPickListsValues.CARTAO_CREDITO, oportunidadeResposta.Forma_de_Pagamento__c);
    }

    @isTest 
    static void obterPorIdsTest() {
        Opportunity oportunidade = TestUtils.obterPrimeiraOportunidadeEncontrada();
        List<Opportunity> oportunidadesResposta = new OpportunityRepository().obterPorIds(new List<String>{oportunidade.Id});
        System.assert(oportunidadesResposta.size() == 1);
    }
    
    @isTest 
    static void obterPorTest_NULL() {
        Opportunity oportunidadeResposta = new OpportunityRepository().obterPor(ID_INEXISTENTE);
        System.assert(oportunidadeResposta == null);
    }

    @isTest 
    static void obterPorOportunidadeIdTest() {
        Opportunity oportunidade = TestUtils.obterPrimeiraOportunidadeEncontrada();
        Opportunity oportunidadeResposta = new OpportunityRepository().obterPor(oportunidade.Id);
        System.assertEquals(OpportunityPickListsValues.CARTAO_CREDITO, oportunidadeResposta.Forma_de_Pagamento__c);
    }

    @isTest 
    static void obterPorContaEFasesTest() {
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        List<String> fases = new List<String>();
        fases.add(OpportunityPickListsValues.OPORTUNIDADE_NOVA);
        fases.add(OpportunityPickListsValues.NEGOCIACAO);
        List<Opportunity> listaOpt = new OpportunityRepository().obterPor(conta.Id, fases);
        System.assertEquals(1, listaOpt.size());
    }

    @isTest 
    static void obterPorContaETiposTest() {
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        List<String> tipos = new List<String>();
        tipos.add(OpportunityPickListsValues.ADESAO);
        List<Opportunity> listaOpt = new OpportunityRepository().obterPorTipo(conta.Id, tipos);
        System.assertEquals(1, listaOpt.size());
    }

    @isTest 
    static void obterPorIdFaturaEIdentificadorTest() {	
        Opportunity opt = new OpportunityRepository().obterPor(IDS_TESTE, IDS_TESTE);
        System.assert(opt != null);
    }
    
    @isTest
    static void oportunidadesRenovacaoQueEncerraramOntemTest() {
        Account conta2 = TestUtils.criarConta(false);
        		conta2.Email__c = 'teste@teste.cpm.br';
        		conta2.Numero_do_Documento_1__c = '64180286009';
        insert conta2;
        Contact contato = TestUtils.criarContato(conta2, false);
        		contato.Email = conta2.Email__c;
        		contato.CPF__c = conta2.Numero_do_Documento_1__c;
        insert contato;
        
        SBQQ__Quote__c quoteRenovacao = TestUtils.criarCotacaoSemOpp(conta2,OpportunityPickListsValues.CARTAO_CREDITO, true);
        
        Opportunity opRenovacao = TestUtils.criarOportunidade(conta2, contato, OpportunityPickListsValues.CARTAO_CREDITO, false);
                    opRenovacao.Name = 'Oportunidade de renovação';
                    opRenovacao.CloseDate = Date.today().addDays(-1);
                    opRenovacao.SBQQ__PrimaryQuote__c = quoteRenovacao.Id;
                    opRenovacao.Tipo_da_Oportunidade__c = 'Renovação';
                    opRenovacao.Bypass_Validacao__c = true;
                    opRenovacao.StageName = 'Em Renovação';
                    opRenovacao.RecordTypeId = Schema.SObjectType.Opportunity.getRecordTypeInfosByDeveloperName().get('Renovacao').getRecordTypeId();
        insert opRenovacao;
        
      Test.startTest();
      List<Opportunity> ops = new OpportunityRepository().oportunidadesRenovacaoQueEncerraramOntem();
      Test.stopTest();
        
      System.assert(ops != null);
    }

    @isTest
    static void obterOportunidadesAbertasOuFechadasRecentementeDaContaTest() {
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        Opportunity oportunidade = TestUtils.obterPrimeiraOportunidadeEncontrada();

        Opportunity oportunidade2 = TestUtils.criarOportunidade(conta, OpportunityPickListsValues.CARTAO_CREDITO, false);
        oportunidade2.StageName = OpportunityPickListsValues.FECHADOGANHO;
        oportunidade2.CloseDate = Date.today();

        Opportunity oppQueNaoDeveSerEncontradaNaQuery = TestUtils.criarOportunidade(conta, OpportunityPickListsValues.CARTAO_CREDITO, false);
        oppQueNaoDeveSerEncontradaNaQuery.StageName = OpportunityPickListsValues.FECHADOGANHO;
        oppQueNaoDeveSerEncontradaNaQuery.CloseDate = Date.today().addDays(-16);

        List<Opportunity> opps = new List<Opportunity>{oportunidade2, oppQueNaoDeveSerEncontradaNaQuery};
        insert opps;

        List<Opportunity> oppsRetorno = new OpportunityRepository().obterOportunidadesAbertasOuFechadasRecentementeDa(conta, Date.today().addDays(-15));

        System.assertEquals(2, oppsRetorno.size());
    }
    
    @isTest
    static void buscarOportunidadesDeRenovacaoDeContratosCanceladosTest(){
       List<Contract> contratos = [SELECT ID FROM Contract];
        
       Test.startTest();
       List<Opportunity> oportunidades = new OpportunityRepository().obterOportunidadesDeRenovacaoDeContratosCancelados(contratos);
       Test.stopTest();
        
       System.assertEquals(1, oportunidades.size());
    }
}