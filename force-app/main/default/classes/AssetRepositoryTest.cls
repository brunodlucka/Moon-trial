@isTest
public class AssetRepositoryTest {

    @TestSetup
    public static void makeData() {
        TriggerFlow__c tf = new TriggerFlow__c();
        tf.Assinatura_Flow__c = true;
        insert tf;
        
        Account conta = TestUtils.criarConta(true);
        
        TestUtils.criarContato(conta, true);
        
        Product2 produto = TestUtils.criarProdutoBasicoDuplo();
        insert produto;
        
        Pricebook2 pricebook = TestUtils.criarPriceBookVazio();
        insert pricebook;
        
        SBQQ__Quote__c quote = TestUtils.criarCotacaoSemOpp(conta, OpportunityPickListsValues.CARTAO_CREDITO, false);
        quote.SBQQ__Type__c = 'Renewal';
        insert quote;
        
        PricebookEntry entradaTabelaPreco2 = TestUtils.criarPricebookEntry(Test.getStandardPricebookId(), produto, 200);
        insert entradaTabelaPreco2;

        SBQQ__QuoteLine__c linha = TestUtils.criarLinhaDeCotacao(quote, produto, entradaTabelaPreco2, 7);
        insert linha;

        Contrato_Pai__c contratoPai = TestUtils.criarContratoPai(conta, true);
        Contract contratoFilho = TestUtils.criarContratoFilho(true, conta, contratoPai, pricebook.Id, quote.Id);
        
        SBQQ__Subscription__c assinatura = TestUtils.criarAssinatura(true, conta, produto, contratoFilho, linha);
    }
    
     @isTest 
    public static void obterTotalDeAtivosProrrogadosTest() {
        List<String> listaIdTeste = new List<String>();
        SBQQ__Subscription__c assinatura = TestUtils.obterPrimeiraAssinaturaEncontrada();
        listaIdTeste.add(assinatura.Id);

        Test.startTest();
        Integer total = new AssetRepository().obterTotalDeAtivosProrrogados(listaIdTeste);
        Test.stopTest();

        System.assertEquals(0, total);
    }
    
    @isTest
    public static void obterDisponiveisPorContaComLimiteTest(){
		Account conta = TestUtils.obterPrimeiraContaEncontrada();

        Test.startTest();
        List<Asset> listaAssets = new AssetRepository().obterDisponiveisPorContaComLimite(conta.Id, 1);
        Test.stopTest();

        System.assert(listaAssets.size() == 1);        
    }
    
    @isTest 
    public static void obterPorAssinaturaIdTest() {
        SBQQ__Subscription__c assinatura = TestUtils.obterPrimeiraAssinaturaEncontrada();

        Test.startTest();
        List<Asset> listaAssets = new AssetRepository().obterPor(assinatura.Id);
        Test.stopTest();

        System.assert(listaAssets.size() > 0);
    }

    @isTest 
    public static void obterPorContratoTest() {
        List<Id> listaIdTeste = new List<Id>();
        Contract contrato = TestUtils.obterPrimeiroContratoEncontrado();

        Test.startTest();
        List<Asset> listaAssets = new AssetRepository().obterPorContrato(new Set<Id>{contrato.Id}, new List<String>{AssetPickListsValues.DISPONIVEL});
        Test.stopTest();

        System.assert(listaAssets.size() > 0);
    }
    
    @isTest 
    public static void obterPorListaAssinaturaIdTest() {
        List<Id> listaIdTeste = new List<Id>();
        SBQQ__Subscription__c assinatura = TestUtils.obterPrimeiraAssinaturaEncontrada();
        listaIdTeste.add(assinatura.Id);

        Test.startTest();
        List<Asset> listaAssets = new AssetRepository().obterPor(listaIdTeste);
        System.debug(listaAssets);
        Test.stopTest();

        System.assertEquals(7, listaAssets.size());
    }

    @isTest
    public static void obterPorListaAssinaturaIdEStatusTest() {
        List<Id> listaIdTeste = new List<Id>();
        SBQQ__Subscription__c assinatura = TestUtils.obterPrimeiraAssinaturaEncontrada();
        listaIdTeste.add(assinatura.Id);

        Test.startTest();
        List<Asset> listaAssets = new AssetRepository().obterPor(listaIdTeste, new List<String>{AssetPickListsValues.DISPONIVEL});
        System.debug(listaAssets);
        Test.stopTest();

        System.assertEquals(7, listaAssets.size());
    }

    @isTest 
    public static void obterPorStatusEAssinaturaIdTest() {
        List<String> listaStatusTeste = new List<String>{AssetPickListsValues.DISPONIVEL};
        SBQQ__Subscription__c assinatura = TestUtils.obterPrimeiraAssinaturaEncontrada();

        Test.startTest();
        List<Asset> listaAssets = new AssetRepository().obterPor(assinatura.Id, listaStatusTeste, 7);
        Test.stopTest();

        System.assert(listaAssets.size() == 7);
    }

    @isTest 
    public static void obterPorContaEStatusTest() {
        List<String> listaStatusTeste = new List<String>{AssetPickListsValues.DISPONIVEL};
        Account conta = TestUtils.obterPrimeiraContaEncontrada();

        Test.startTest();
        List<Asset> listaAssets = new AssetRepository().obterPor(conta.Id, listaStatusTeste);
        Test.stopTest();

        System.assert(listaAssets.size() > 0);
    }

    @isTest
    public static void obterPorResgate() {
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        Contact contato = TestUtils.obterPrimeiroContatoEncontrado();
        Entitlement direito = TestUtils.criarDireito(true, conta);
        Administracao_de_Assuntos__c assunto = TestUtils.criarAssunto(true, direito);

        Case caso = TestUtils.criarCaso(true, conta, contato, assunto);
        Resgate__c resgate = TestUtils.criarResgate(true, conta, caso);
        Item_de_resgate__c itemResgate = TestUtils.criarItemDeResgate(true, resgate);

        List<Asset> ativos = [SELECT Id, Name, Resgate__c, Status FROM Asset];
        for(Asset ativo : ativos) {
            ativo.Resgate__c = resgate.Id;
            ativo.Status = AssetPickListsValues.EM_CONVERSAO;
        }
        update ativos;

        Test.startTest();
        List<Asset> listaAssets = new AssetRepository().obterPor(resgate, new List<String>{AssetPickListsValues.EM_CONVERSAO});
        Test.stopTest();

        System.assert(listaAssets.size() == 7);
    }

    @isTest
    public static void obterPorListaDeResgates() {
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        Contact contato = TestUtils.obterPrimeiroContatoEncontrado();
        Entitlement direito = TestUtils.criarDireito(true, conta);
        Administracao_de_Assuntos__c assunto = TestUtils.criarAssunto(true, direito);

        Case caso = TestUtils.criarCaso(true, conta, contato, assunto);
        Resgate__c resgate = TestUtils.criarResgate(true, conta, caso);
        Item_de_resgate__c itemResgate = TestUtils.criarItemDeResgate(true, resgate);

        List<Asset> ativos = [SELECT Id, Name, Resgate__c FROM Asset];
        for(Asset ativo : ativos) {
            ativo.Resgate__c = resgate.Id;
            ativo.Status = AssetPickListsValues.EM_CONVERSAO;
        }
        update ativos;

        Test.startTest();
        List<Asset> listaAssets = new AssetRepository().obterPorResgates(new List<String>{resgate.Id}, new List<String>{AssetPickListsValues.EM_CONVERSAO});
        Test.stopTest();

        System.assert(listaAssets.size() == 7);
    }

    @isTest
    public static void obterPorResgatesParaPedidos() {
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        Contact contato = TestUtils.obterPrimeiroContatoEncontrado();
        Entitlement direito = TestUtils.criarDireito(true, conta);
        Administracao_de_Assuntos__c assunto = TestUtils.criarAssunto(true, direito);

        Case caso = TestUtils.criarCaso(true, conta, contato, assunto);
        Resgate__c resgate = TestUtils.criarResgate(true, conta, caso);
        Item_de_resgate__c itemResgate = TestUtils.criarItemDeResgate(true, resgate);

        List<Asset> ativos = [SELECT Id, Name, Resgate__c FROM Asset];

        for(Asset ativo : ativos) {
            ativo.Resgate__c = resgate.Id;
            ativo.Status = AssetPickListsValues.EM_CONVERSAO;
        }
        update ativos;

        Test.startTest();
        List<Asset> listaAssets = new AssetRepository().obterPorResgatesParaPedidos(new List<String>{resgate.Id}, new List<String>{AssetPickListsValues.EM_CONVERSAO});
        Test.stopTest();

        System.assert(!listaAssets.isEmpty());
    }

    @isTest
    public static void obterDaContaTest() {
        Account conta = TestUtils.obterPrimeiraContaEncontrada();

        Test.startTest();
        List<Asset> assets = new AssetRepository().obterDaConta(conta.Id, Date.today(), Date.today());
        Test.stopTest();

        System.assert(assets.size() == 7);
    }

    @isTest
    public static void obterDaAssinaturaTest() {
        SBQQ__Subscription__c assinatura = TestUtils.obterPrimeiraAssinaturaEncontrada();

        Test.startTest();
        List<Asset> assets = new AssetRepository().obterDaAssinatura(assinatura.Id, Date.today(), Date.today());
        Test.stopTest();

        System.assert(assets.size() == 7);
    }
    
    @isTest
    public static void obterDiariasQueVaoExpirarTest() {
         Account acc = TestUtils.obterPrimeiraContaEncontrada();
		 List<Asset> diarias = new List<Asset>{
            	new Asset(AccountId = acc.id, Name = 'Credito1', Status = AssetPickListsValues.DISPONIVEL, Price = 1200, Data_Validade_Inicio__c = Date.today().addYears(-2), Data_Validade_Fim__c = Date.Today().addDays(1)),
          		new Asset(AccountId = acc.id, Name = 'Credito2', Status = AssetPickListsValues.DISPONIVEL, Price = 1200, Data_Validade_Inicio__c = Date.today().addYears(-2), Data_Validade_Fim__c = Date.Today().addDays(1)),
           		new Asset(AccountId = acc.id, Name = 'Credito3', Status = AssetPickListsValues.DISPONIVEL, Price = 1200, Data_Validade_Inicio__c = Date.today().addYears(-2), Data_Validade_Fim__c = Date.Today().addDays(-1)),
                new Asset(AccountId = acc.id, Name = 'Credito4', Status = AssetPickListsValues.DISPONIVEL, Price = 1200, Data_Validade_Inicio__c = Date.today().addYears(-2), Data_Validade_Fim__c = Date.Today().addDays(-1)),
                new Asset(AccountId = acc.id, Name = 'Credito5', Status = AssetPickListsValues.DISPONIVEL, Price = 1200, Data_Validade_Inicio__c = Date.today().addYears(-2), Data_Validade_Fim__c = Date.Today().addDays(-1)),
                new Asset(AccountId = acc.id, Name = 'Credito6', Status = AssetPickListsValues.DISPONIVEL, Price = 1200, Data_Validade_Inicio__c = Date.today().addYears(-2), Data_Validade_Fim__c = Date.Today().addDays(2)),
                new Asset(AccountId = acc.id, Name = 'Credito7', Status = AssetPickListsValues.DISPONIVEL, Price = 1200, Data_Validade_Inicio__c = Date.today().addYears(-2), Data_Validade_Fim__c = Date.Today().addDays(2)),
                new Asset(AccountId = acc.id, Name = 'Credito8', Status = AssetPickListsValues.DISPONIVEL, Price = 1200, Data_Validade_Inicio__c = Date.today().addYears(-2), Data_Validade_Fim__c = Date.Today().addDays(3)),
                new Asset(AccountId = acc.id, Name = 'Credito9', Status = AssetPickListsValues.DISPONIVEL, Price = 1200, Data_Validade_Inicio__c = Date.today().addYears(-2), Data_Validade_Fim__c = Date.Today()),
                new Asset(AccountId = acc.id, Name = 'Credito10', Status = AssetPickListsValues.DISPONIVEL, Price = 1200, Data_Validade_Inicio__c = Date.today().addYears(-2), Data_Validade_Fim__c = Date.Today())
        };
        insert diarias;

        Test.startTest();
        List<Asset> assets = new AssetRepository().diariasQueVaoExpirar();
        Test.stopTest();

        System.assert(assets.size() == 3);
    }

    @isTest
    public static void obterAtivosDisponiveis()
    {
        SBQQ__Subscription__c assinatura = TestUtils.obterPrimeiraAssinaturaEncontrada();
        Set<Id> setIdAssinaturas = new Set<Id>{assinatura.Id};



        Test.startTest();
        List<Asset> assets = new AssetRepository().obterDisponiveisPorAssinatura(setIdAssinaturas);
        List<AggregateResult> agResult = new AssetRepository().obterDisponiveisPorAssinaturaGroupBy(setIdAssinaturas);
        List<Asset> assetsDate = new AssetRepository().obterDisponiveisPorAssinatura(setIdAssinaturas, Date.today());
        List<AggregateResult> agResultDate = new AssetRepository().obterDisponiveisPorAssinaturaGroupBy(setIdAssinaturas, Date.today());

        Test.stopTest();

        System.assert(assets.size() > 0, String.valueOf(assets.size()));
        System.assert(assetsDate.size() > 0, String.valueOf(assetsDate.size()));
    }

    @isTest
    public static void obterAtivosReservadosOrdenadosPorOrdemDeClassificacaoTest() {
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        Contact contato = TestUtils.obterPrimeiroContatoEncontrado();
        Entitlement direito = TestUtils.criarDireito(true, conta);
        Administracao_de_Assuntos__c assunto = TestUtils.criarAssunto(true, direito);

        Case caso = TestUtils.criarCaso(true, conta, contato, assunto);
        Resgate__c resgate = TestUtils.criarResgate(true, conta, caso);
        Item_de_resgate__c itemResgate = TestUtils.criarItemDeResgate(true, resgate);

        List<Asset> ativos = [SELECT Id, Name, Resgate__c FROM Asset];
        for(Asset ativo : ativos) {
            ativo.Resgate__c = resgate.Id;
            ativo.Status = AssetPickListsValues.RESERVADO;
        }
        update ativos;

        Test.startTest();
        List<Asset> listaAssets = new AssetRepository().obterAtivosReservadosOrdenadosPorOrdemDeClassificacao (
            new Set<String>{resgate.Id}, 
            new Set<String>{AssetPickListsValues.RESERVADO}
        );
        Test.stopTest();

        System.assert(listaAssets.size() == 7);
    }

    @isTest
    public static void obterResgatesParaGerarPedidoDeVendaTest() {
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        Contact contato = TestUtils.obterPrimeiroContatoEncontrado();
        Entitlement direito = TestUtils.criarDireito(true, conta);
        Administracao_de_Assuntos__c assunto = TestUtils.criarAssunto(true, direito);

        Case caso = TestUtils.criarCaso(true, conta, contato, assunto);
        Resgate__c resgate = TestUtils.criarResgate(true, conta, caso);
        Item_de_resgate__c itemResgate = TestUtils.criarItemDeResgate(true, resgate);

        Test.startTest();
        List<Asset> listaAssets = new AssetRepository().obterResgatesParaGerarPedidoDeVenda(Date.today());
        Test.stopTest();

        System.assert(listaAssets.size() == 0);
    }

    @isTest
    public static void obterAtivosExpiradosParaApropriacaoTest() {
        Test.startTest();
        AggregateResult[] aggResult = new AssetRepository().obterAtivosExpiradosParaApropriacao();
        Test.stopTest();

        System.assert(aggResult != null);
    }

    @isTest
    public static void deveObterAtivosDisponiveisEIndisponiveisPorAssinaturaTest() {
        SBQQ__Subscription__c assinatura = TestUtils.obterPrimeiraAssinaturaEncontrada();

        Test.startTest();
        List<Asset> ativos = new AssetRepository().obterDisponiveisEIndisponiveisPorAssinatura(assinatura.Id);
        Test.stopTest();

        System.assert(ativos != null);
    }

    @isTest
    public static void deveObterDisponiveisEReservadosPorAssinatura() {
        SBQQ__Subscription__c assinatura = TestUtils.obterPrimeiraAssinaturaEncontrada();

        Set<Id> assinaturaIds = new Set<Id>{assinatura.Id};

        Test.startTest();
            List<Asset> ativos = new AssetRepository().obterDisponiveisEReservadosPorAssinatura(assinaturaIds);
        Test.stopTest();

        System.assert(ativos != null);
    }
}