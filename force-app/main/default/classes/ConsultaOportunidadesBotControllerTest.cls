@isTest
public class ConsultaOportunidadesBotControllerTest {

    @isTest
    public static void iniciarTest() {
        Empresa__c empresa = new Empresa__c();
        empresa.Name = 'QtdDiasParaBuscarOportunidadesFechadas';
        empresa.Valor__c = '5';
        insert empresa; 

        Account conta = TestUtils.criarConta(true);

        Product2 basico = TestUtils.criarProdutoBasicoDuplo();
        basico.SBQQ__SubscriptionTerm__c = 12;
        Product2 completo = TestUtils.criarProdutoCompletoDuplo();
        completo.SBQQ__SubscriptionTerm__c = 12;
        Product2 multa = TestUtils.criarProdutoMulta();
        multa.SBQQ__SubscriptionTerm__c = 12;
        insert new List<Product2>{basico, completo, multa};
    
        PricebookEntry entrada = TestUtils.criarPricebookEntry(Test.getStandardPricebookId(), basico, 200);
        PricebookEntry entrada2 = TestUtils.criarPricebookEntry(Test.getStandardPricebookId(), completo, 300.45);
        PricebookEntry entrada3 = TestUtils.criarPricebookEntry(Test.getStandardPricebookId(), multa, 400.3);
        List<PricebookEntry> entradas = new List<PricebookEntry>{entrada, entrada2, entrada3};
        insert entradas;

        Opportunity opp = TestUtils.criarOportunidade(conta, OpportunityPickListsValues.CARTAO_CREDITO, false);
        opp.StageName = OpportunityPickListsValues.NEGOCIACAO;
        opp.Tipo_da_Oportunidade__c = OpportunityPickListsValues.ADESAO;

        Opportunity opp2 = TestUtils.criarOportunidade(conta, OpportunityPickListsValues.CARTAO_CREDITO, false);
        opp2.StageName = OpportunityPickListsValues.NEGOCIACAO;
        opp2.Tipo_da_Oportunidade__c = OpportunityPickListsValues.ADESAO;

        Opportunity opp3 = TestUtils.criarOportunidade(conta, OpportunityPickListsValues.CARTAO_CREDITO, false);
        opp3.StageName = OpportunityPickListsValues.NEGOCIACAO;
        opp3.Tipo_da_Oportunidade__c = OpportunityPickListsValues.ADESAO;

        List<Opportunity> oportunidades = new List<Opportunity>{opp, opp2, opp3};
        insert oportunidades;
    
        SBQQ__Quote__c cotacao = TestUtils.criarCotacao(opp, OpportunityPickListsValues.CARTAO_CREDITO, false);
        SBQQ__Quote__c cotacao2 = TestUtils.criarCotacao(opp2, OpportunityPickListsValues.CARTAO_CREDITO, false);
        SBQQ__Quote__c cotacao3 = TestUtils.criarCotacao(opp3, OpportunityPickListsValues.CARTAO_CREDITO, false);
        List<SBQQ__Quote__c> cotacoes = new List<SBQQ__Quote__c>{cotacao, cotacao2, cotacao3};
        insert cotacoes;
    
        SBQQ__QuoteLine__c linha = TestUtils.criarLinhaDeCotacao(cotacao, basico, entrada, 7);
        SBQQ__QuoteLine__c linha2 = TestUtils.criarLinhaDeCotacao(cotacao2, completo, entrada2, 7);
        SBQQ__QuoteLine__c linha3 = TestUtils.criarLinhaDeCotacao(cotacao3, multa, entrada3, 7);
        List<SBQQ__QuoteLine__c> linhas = new List<SBQQ__QuoteLine__c>{linha, linha2, linha3};
        insert linhas;

        ConsultaOportunidadesBotController.BotInput input = new ConsultaOportunidadesBotController.BotInput();
        input.idConta = conta.Id;
        input.tipoOperacao = 'CONSULTAR DETALHES';

        List<ConsultaOportunidadesBotController.BotOutput> outputs = ConsultaOportunidadesBotController.iniciar (
            new List<ConsultaOportunidadesBotController.BotInput>{input});

        System.debug('Outputs na classe de teste >>>>' + outputs);

        ConsultaOportunidadesBotController.BotOutput output = outputs.get(0);

        Opportunity oppParaBuscarCampoCreatedDate = [SELECT Id, Name, CreatedDate FROM Opportunity LIMIT 1];

        System.assertEquals(3, output.oportunidades.size(), 'Deveria ter 3 oportunidades');

        System.assertEquals(opp.Id, output.oportunidades[0].id, 'O id da oportunidade personalizada deveria ser igual a opp.Id');
        System.assertEquals(opp.Name, output.oportunidades[0].nome, 'O nome da oportunidade personalizada deveria ser igual a opp.Name');
        System.assertEquals(opp.StageName, output.oportunidades[0].fase, 'A fase da oportunidade personalizada deveria ser igual a opp.StageName');
        System.assertEquals(opp.Tipo_da_Oportunidade__c, output.oportunidades[0].tipoOportunidade, 'O tipo da oportunidade personalizada deveria ser igual a opp.Tipo_da_Oportunidade__c');
        System.assertEquals('R$ 1.400,00', output.oportunidades[0].valor, 'O valor da oportunidade personalizada deveria ser igual a R$ 1.400,00');
        System.assertEquals(oppParaBuscarCampoCreatedDate.CreatedDate.format().substringBefore(' '), output.oportunidades[0].dataCriacao, 'A data de criação da oportunidade personalizada deveria ser igual a opp.CreatedDate');

        System.assertEquals(opp2.Id, output.oportunidades[1].id, 'O id da oportunidade personalizada deveria ser igual a opp.Id');
        System.assertEquals(opp2.Name, output.oportunidades[1].nome, 'O nome da oportunidade personalizada deveria ser igual a opp.Name');
        System.assertEquals(opp2.StageName, output.oportunidades[1].fase, 'A fase da oportunidade personalizada deveria ser igual a opp.StageName');
        System.assertEquals(opp2.Tipo_da_Oportunidade__c, output.oportunidades[1].tipoOportunidade, 'O tipo da oportunidade personalizada deveria ser igual a opp.Tipo_da_Oportunidade__c');
        System.assertEquals('R$ 2.103,15', output.oportunidades[1].valor, 'O valor da oportunidade personalizada deveria ser igual a R$ R$ 2.103,15');
        System.assertEquals(oppParaBuscarCampoCreatedDate.CreatedDate.format().substringBefore(' '), output.oportunidades[1].dataCriacao, 'A data de criação da oportunidade personalizada deveria ser igual a opp.CreatedDate');

        System.assertEquals(opp3.Id, output.oportunidades[2].id, 'O id da oportunidade personalizada deveria ser igual a opp.Id');
        System.assertEquals(opp3.Name, output.oportunidades[2].nome, 'O nome da oportunidade personalizada deveria ser igual a opp.Name');
        System.assertEquals(opp3.StageName, output.oportunidades[2].fase, 'A fase da oportunidade personalizada deveria ser igual a opp.StageName');
        System.assertEquals(opp3.Tipo_da_Oportunidade__c, output.oportunidades[2].tipoOportunidade, 'O tipo da oportunidade personalizada deveria ser igual a opp.Tipo_da_Oportunidade__c');
        System.assertEquals('R$ 2.802,10', output.oportunidades[2].valor, 'O valor da oportunidade personalizada deveria ser igual a R$ R$ 2.802,10');
        System.assertEquals(oppParaBuscarCampoCreatedDate.CreatedDate.format().substringBefore(' '), output.oportunidades[2].dataCriacao, 'A data de criação da oportunidade personalizada deveria ser igual a opp.CreatedDate');
    }

    @isTest
    public static void verificarFaseGanhaTest() {
        ConsultaOportunidadesBotController.BotInput input = new ConsultaOportunidadesBotController.BotInput();
        input.oportunidadeEscolhida = montarOpp(OpportunityPickListsValues.FECHADOGANHO);
        input.tipoOperacao = 'VERIFICAR FASE';

        List<ConsultaOportunidadesBotController.BotOutput> outputs = ConsultaOportunidadesBotController.iniciar (
            new List<ConsultaOportunidadesBotController.BotInput>{input});
    
        System.assertEquals('Ganha', outputs[0].fase, 'A fase deveria ser Ganha');
    }

    @isTest
    public static void verificarFasePerdidaTest() {
        ConsultaOportunidadesBotController.BotInput input = new ConsultaOportunidadesBotController.BotInput();
        input.oportunidadeEscolhida = montarOpp(OpportunityPickListsValues.FECHADOPERDIDO);
        input.tipoOperacao = 'VERIFICAR FASE';

        List<ConsultaOportunidadesBotController.BotOutput> outputs = ConsultaOportunidadesBotController.iniciar (
            new List<ConsultaOportunidadesBotController.BotInput>{input});
    
        System.assertEquals('Perdida', outputs[0].fase, 'A fase deveria ser Perdida');
    }

    @isTest
    public static void verificarFaseEmAnaliseTest() {
        ConsultaOportunidadesBotController.BotInput input = new ConsultaOportunidadesBotController.BotInput();
        input.oportunidadeEscolhida = montarOpp(OpportunityPickListsValues.ANALISE_CREDITO);
        input.tipoOperacao = 'VERIFICAR FASE';

        List<ConsultaOportunidadesBotController.BotOutput> outputs = ConsultaOportunidadesBotController.iniciar (
            new List<ConsultaOportunidadesBotController.BotInput>{input});

        System.assertEquals('Analise', outputs[0].fase, 'A fase deveria ser Analise');
    }

    @isTest
    public static void cenarioExcecaoTest() {
        ConsultaOportunidadesBotController.BotInput input = new ConsultaOportunidadesBotController.BotInput();

        List<ConsultaOportunidadesBotController.BotOutput> outputs = ConsultaOportunidadesBotController.iniciar (
            new List<ConsultaOportunidadesBotController.BotInput>());

        System.assert(outputs.isEmpty(), 'A lista de outputs deveria estar vazia');

        Log__c log = [SELECT Id, Name, Tipo__c FROM Log__c WHERE Tipo__c =: LogTipo.EXCECAO LIMIT 1];
        System.assert(log != null, 'Deveria ter gerado um log de exceção');
    }


    // método auxiliar
    private static ConsultaOportunidadesBotUseCase.Oportunidade montarOpp(String fase) {
        ConsultaOportunidadesBotUseCase.Oportunidade opp = new ConsultaOportunidadesBotUseCase.Oportunidade();
        opp.id = '12465465465';
        opp.nome = 'Oportunidade qualquer';
        opp.tipoOportunidade = 'Adesão';
        opp.dataCriacao = '29/08/2022';
        opp.valor = 'R$ 1200,00';
        opp.planos = 'Plano: Básico Duplo, Quantidade de Diárias: 7, Valor Mensal: R$ 100,00';
        opp.fase = fase;

        return opp;
    }
}