/**
 * @Author: Bruno Pereira
 * @Descrição: Trigger de Disparo das Oportunidades
 * @Data: 04/10/2021
 */
public class OpportunityTriggerHandler {
    public Map<Id, Opportunity> oldRecordMap;
    public List<Opportunity> newRecordList;

    public OpportunityTriggerHandler(){
        this.oldRecordMap = new Map<Id, Opportunity>();
        this.newRecordList = new List<Opportunity>();
    }

    public void onAfterUpdate(){
        new EnviarOppValidacaoBancariaUseCase(oldRecordMap, newRecordList).executar();
        new DeletaClienteVindiUseCase(oldRecordMap, newRecordList).executar();
        new ConversaoOportunidadeTipoUpgradeUseCase(oldRecordMap,newRecordList).executar();
        new AnaliseCreditoClearSaleUseCase(oldRecordMap,newRecordList).executar();
        new FinalizarLeadsDuplicadosUseCase(oldRecordMap,newRecordList).executar();
        new ReprovarOppUpgradeComunidadeUseCase(oldRecordMap,newRecordList).executar();
        new PerderOppPorInadimplenciaUseCase(oldRecordMap,newRecordList).executar();
        new LimiteDeCreditoPosValorUseCase(oldRecordMap,newRecordList).executar();
        new AprovarOportunidadeAutomacaoUseCase(oldRecordMap,newRecordList).executar();
        new AtualizarLeadAposFechamentoDeOppUseCase(oldRecordMap, newRecordList).executar();
        
    }

    public void onBeforeUpdate(){
        new OpportunityValidation(oldRecordMap, newRecordList).executar();
    }
}