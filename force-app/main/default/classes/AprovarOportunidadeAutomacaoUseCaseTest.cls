@isTest
public class AprovarOportunidadeAutomacaoUseCaseTest {
    @TestSetup
    static void makeData(){
        Account conta = TestUtils.criarConta(true);
        Contact contato = TestUtils.criarContato(conta, true);
        Opportunity oportunidade = TestUtils.criarOportunidadeEmAnaliseDeCredito(conta.Id, contato, false);
        oportunidade.ScoreBiometrico__c = OpportunityPickListsValues.ALTA_PROBABILIDADE;
        oportunidade.StageName = OpportunityPickListsValues.ANALISE_CREDITO;
        oportunidade.Tipo_da_Oportunidade__c = OpportunityPickListsValues.REATIVACAO;
        oportunidade.Forma_de_Pagamento__c = OpportunityPickListsValues.CARTAO_CREDITO;
        insert oportunidade;
    }

    @isTest 
    static void AprovarOportunidadeAutomacaoUseCaseTest(){

        List<Opportunity> oportunidadeLista = [SELECT Id, StageName, ScoreBiometrico__c, Tipo_da_Oportunidade__c FROM Opportunity];

        Opportunity novaOportunidade = new Opportunity();
        novaOportunidade.ScoreBiometrico__c = OpportunityPickListsValues.RESULTADO_PENDENTE;

        Map<Id,Opportunity> oportunidadeMap = new Map<Id,Opportunity>();
        oportunidadeMap.put(oportunidadeLista[0].Id, novaOportunidade);

        Approval.ProcessSubmitRequest submitRequest = new Approval.ProcessSubmitRequest();
        submitRequest.setComments('Enviando para aprovação via Apex');
        submitRequest.setObjectId(oportunidadeLista[0].Id);
        Approval.ProcessResult result = Approval.process(submitRequest);

        Test.startTest();
            new AprovarOportunidadeAutomacaoUseCase(oportunidadeMap,oportunidadeLista).executar();
        Test.stopTest();

        List<ProcessInstanceWorkitem> processInstanceWorkitemLista = [SELECT Id
                                                                            FROM ProcessInstanceWorkitem 
                                                                            WHERE ProcessInstance.TargetObjectId = :oportunidadeLista[0].Id];

        System.assertEquals(true, processInstanceWorkitemLista.size() ==  0);
    }
}