@isTest
public class ConsultaOportunidadesBotUseCaseTest {

    @isTest
    public static void consultarDaContaTest() {
        Account conta = TestUtils.criarConta(true);

        Product2 basico = TestUtils.criarProdutoBasicoDuplo();
        Product2 completo = TestUtils.criarProdutoCompletoDuplo();
        Product2 multa = TestUtils.criarProdutoMulta();
        List<Product2> produtos = new List<Product2>{basico, completo, multa};
        insert produtos;
    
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

        ConsultaOportunidadesBotUseCase.DetalhesOportunidades detalhesOportunidades = new ConsultaOportunidadesBotUseCase().consultarDa(conta);

        Opportunity oppParaBuscarCampoCreatedDate = [SELECT Id, Name, CreatedDate FROM Opportunity LIMIT 1];

        System.assertEquals(3, detalhesOportunidades.oportunidades.size(), 'Deveria ter 3 oportunidades');

        System.assertEquals(opp.Id, detalhesOportunidades.oportunidades[0].id, 'O id da oportunidade personalizada deveria ser igual a opp.Id');
        System.assertEquals(opp.Name, detalhesOportunidades.oportunidades[0].nome, 'O nome da oportunidade personalizada deveria ser igual a opp.Name');
        System.assertEquals(opp.StageName, detalhesOportunidades.oportunidades[0].fase, 'A fase da oportunidade personalizada deveria ser igual a opp.StageName');
        System.assertEquals(opp.Tipo_da_Oportunidade__c, detalhesOportunidades.oportunidades[0].tipoOportunidade, 'O tipo da oportunidade personalizada deveria ser igual a opp.Tipo_da_Oportunidade__c');
        System.assertEquals('R$ 1.400,00', detalhesOportunidades.oportunidades[0].valor, 'O valor da oportunidade personalizada deveria ser igual a R$ 200,00');
        System.assertEquals(oppParaBuscarCampoCreatedDate.CreatedDate.format().substringBefore(' '), detalhesOportunidades.oportunidades[0].dataCriacao, 'A data de criação da oportunidade personalizada deveria ser igual a opp.CreatedDate');

        System.assertEquals(opp2.Id, detalhesOportunidades.oportunidades[1].id, 'O id da oportunidade personalizada deveria ser igual a opp.Id');
        System.assertEquals(opp2.Name, detalhesOportunidades.oportunidades[1].nome, 'O nome da oportunidade personalizada deveria ser igual a opp.Name');
        System.assertEquals(opp2.StageName, detalhesOportunidades.oportunidades[1].fase, 'A fase da oportunidade personalizada deveria ser igual a opp.StageName');
        System.assertEquals(opp2.Tipo_da_Oportunidade__c, detalhesOportunidades.oportunidades[1].tipoOportunidade, 'O tipo da oportunidade personalizada deveria ser igual a opp.Tipo_da_Oportunidade__c');
        System.assertEquals('R$ 2.103,15', detalhesOportunidades.oportunidades[1].valor, 'O valor da oportunidade personalizada deveria ser igual a R$ 200,00');
        System.assertEquals(oppParaBuscarCampoCreatedDate.CreatedDate.format().substringBefore(' '), detalhesOportunidades.oportunidades[1].dataCriacao, 'A data de criação da oportunidade personalizada deveria ser igual a opp.CreatedDate');

        System.assertEquals(opp3.Id, detalhesOportunidades.oportunidades[2].id, 'O id da oportunidade personalizada deveria ser igual a opp.Id');
        System.assertEquals(opp3.Name, detalhesOportunidades.oportunidades[2].nome, 'O nome da oportunidade personalizada deveria ser igual a opp.Name');
        System.assertEquals(opp3.StageName, detalhesOportunidades.oportunidades[2].fase, 'A fase da oportunidade personalizada deveria ser igual a opp.StageName');
        System.assertEquals(opp3.Tipo_da_Oportunidade__c, detalhesOportunidades.oportunidades[2].tipoOportunidade, 'O tipo da oportunidade personalizada deveria ser igual a opp.Tipo_da_Oportunidade__c');
        System.assertEquals('R$ 2.802,10', detalhesOportunidades.oportunidades[2].valor, 'O valor da oportunidade personalizada deveria ser igual a R$ 200,00');
        System.assertEquals(oppParaBuscarCampoCreatedDate.CreatedDate.format().substringBefore(' '), detalhesOportunidades.oportunidades[2].dataCriacao, 'A data de criação da oportunidade personalizada deveria ser igual a opp.CreatedDate');
    }
}