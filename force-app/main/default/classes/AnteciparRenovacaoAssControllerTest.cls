@isTest
public class AnteciparRenovacaoAssControllerTest {
    
    @TestSetup
    public static void criarDados() {
        TriggerFlow__c checkBoxTrigger = new TriggerFlow__c();
        checkBoxTrigger.Contrato_Trigger__c = true;
        checkBoxTrigger.SBQQ_Quote_Trigger__c = true;
        checkBoxTrigger.Contrato_Flow__c = false;
        checkBoxTrigger.Oportunidade_Trigger__c = true;
        insert checkBoxTrigger;

        Account conta = TestUtils.criarConta(false);
        conta.Limite_de_Credito__c = 500000;
        conta.Data_Ulitma_Analise_Credito__c = Date.today();
        insert conta;

        Contact contato = TestUtils.criarContato(conta, true);

        Opportunity opp = TestUtils.criarOportunidade(conta, OpportunityPickListsValues.CARTAO_CREDITO, true);
        opp.StageName =OpportunityPickListsValues.FECHADOGANHO;
        update opp;
        
        SBQQ__Quote__c quote = TestUtils.criarCotacao(opp, OpportunityPickListsValues.CARTAO_CREDITO, true);

        Product2 basico = TestUtils.criarProdutoBasicoDuplo();
        basico.Valor_Maximo__c = 161.37;
        basico.IdVindi__c = '172758';
        insert basico;

        Pricebook2 catalogoRenovacao = new Pricebook2();
        catalogoRenovacao.Name = 'Renovação';
        catalogoRenovacao.IsActive = true;
        insert catalogoRenovacao;

        PricebookEntry entradaPadrao = TestUtils.criarPricebookEntry(Test.getStandardPricebookId(), basico, 300.90);
        PricebookEntry entradaRenovacao = TestUtils.criarPricebookEntry(catalogoRenovacao.Id, basico, 310.90);
        insert new List<PricebookEntry>{entradaPadrao, entradaRenovacao};

        SBQQ__QuoteLine__c linhaBasico = TestUtils.criarLinhaDeCotacao(quote, basico, entradaRenovacao, 7);
        linhaBasico.IdVindiItemAssinatura__c = '799523';
        insert linhaBasico;

        Contrato_Pai__c contratoPai = TestUtils.criarContratoPai(conta, true);
        Contract contratoFilho = TestUtils.criarContratoFilho(false, conta, contratoPai, catalogoRenovacao.Id, quote.Id, opp.Id);
        contratoFilho.StartDate = Date.today().addMonths(-10);
        insert contratoFilho;

        SBQQ__Subscription__c assBasico = TestUtils.criarAssinatura(false, conta, basico, contratoFilho, linhaBasico);
        assBasico.DiariasNaoUtilizadas__c = 7;
        insert assBasico;

        List<Asset> ativos = new List<Asset>();
        ativos.add(TestUtils.criarAtivo(false, conta, basico, assBasico));
        ativos.add(TestUtils.criarAtivo(false, conta, basico, assBasico));
        ativos.add(TestUtils.criarAtivo(false, conta, basico, assBasico));
        ativos.add(TestUtils.criarAtivo(false, conta, basico, assBasico));
        ativos.add(TestUtils.criarAtivo(false, conta, basico, assBasico));
        ativos.add(TestUtils.criarAtivo(false, conta, basico, assBasico));
        ativos.add(TestUtils.criarAtivo(false, conta, basico, assBasico));
        insert ativos;

        Entitlement direito = TestUtils.criarDireito(true, conta);
        Administracao_de_Assuntos__c assunto = TestUtils.criarAssunto(true, direito);

        Case caso = TestUtils.criarCaso(true, conta, contato, assunto);
    }

    @isTest
    public static void sucessoNaAntecipacaoDeRenovacaoTest() {
        AnteciparRenovacaoAssinaturaController.FlowInput entrada = new AnteciparRenovacaoAssinaturaController.FlowInput();
        entrada.assinatura = TestUtils.obterPrimeiraAssinaturaEncontrada();
        entrada.caso = TestUtils.obterPrimeiroCasoEncontrado();
        entrada.pricebookEntryId = [SELECT Id FROM PricebookEntry WHERE UnitPrice = 310.90 LIMIT 1].Id;
        entrada.adimplente = true;

        Test.startTest();
        List<AnteciparRenovacaoAssinaturaController.FlowOutput> outputs = AnteciparRenovacaoAssinaturaController.executar (
            new List<AnteciparRenovacaoAssinaturaController.FlowInput>{entrada}
        );
        Test.stopTest();

        AnteciparRenovacaoAssinaturaController.FlowOutput output = outputs.get(0);

        Assert.isTrue(output.limiteCreditoSuficiente, 'Deveria ser retornado verdadeiro');
        Assert.isNotNull(output.oportunidadeId, 'O id da oportunidade criada não deveria ser nulo');
        Assert.isNull(output.ocorreuExcecao, 'A variável deveria ser nula');
    }

    @isTest
    public static void cenarioDeExcecaoTest() {
        AnteciparRenovacaoAssinaturaController.FlowInput entrada = new AnteciparRenovacaoAssinaturaController.FlowInput();
        entrada.assinatura = null;
        entrada.caso = TestUtils.obterPrimeiroCasoEncontrado();
        entrada.pricebookEntryId = [SELECT Id FROM PricebookEntry WHERE UnitPrice = 310.90 LIMIT 1].Id;

        Test.startTest();
        List<AnteciparRenovacaoAssinaturaController.FlowOutput> outputs = AnteciparRenovacaoAssinaturaController.executar (
            new List<AnteciparRenovacaoAssinaturaController.FlowInput>{entrada}
        );
        Test.stopTest();

        Assert.isNotNull(outputs.get(0).ocorreuExcecao, 'Deveria ter ocorrido uma exceção');

        Log__c log = [SELECT Id, Name, Tipo__c FROM Log__c WHERE Tipo__c =: LogTipo.EXCECAO LIMIT 1];
        Assert.isNotNull(log, 'Deveria ter gerado um log de exceção');
    }
}