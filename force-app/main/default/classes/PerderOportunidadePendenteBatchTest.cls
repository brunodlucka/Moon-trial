@isTest
public class PerderOportunidadePendenteBatchTest {

    @isTest
    public static void deveExecutarBatchDePerderOportunidadesPendentesComSucessoTest() {
        Empresa__c param = new Empresa__c();
        param.Name = 'DiasOportunidadePendente';
        param.Valor__c = '0';
        insert param;

        Account conta = TestUtils.criarConta(true);
        Opportunity oportunidadeInativa = TestUtils.criarOportunidade(conta, 'Cartão de Crédito', false);
        oportunidadeInativa.Tipo_da_Oportunidade__c = OpportunityPickListsValues.ADESAO;
        oportunidadeInativa.Tipo_de_Pendencia__c = OpportunityPickListsValues.VALIDACAO_DADOS_BANCARIOS;
        oportunidadeInativa.StageName = OpportunityPickListsValues.PENDENTE;
        insert oportunidadeInativa;

        Test.startTest();
        PerderOportunidadePendenteBatch batch = new PerderOportunidadePendenteBatch();
        Id batchJobId = Database.executeBatch(batch, 1);
        Test.stopTest();

        AsyncApexJob job = [SELECT Id FROM AsyncApexJob WHERE Id =: batchJobId];
        Assert.isNotNull(job);
    }
}