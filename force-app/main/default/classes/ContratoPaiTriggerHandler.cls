/**
 * @Author: David Ferreira
 * @Descrição: Trigger de Disparo do Contrato Pai
 * @Data: 03/12/2021
 */
public  class ContratoPaiTriggerHandler {

    public Map<Id, Contrato_Pai__c> oldRecordMap;
    public List<Contrato_Pai__c> newRecordList;

    public ContratoPaiTriggerHandler() {
        this.oldRecordMap = new Map<Id, Contrato_Pai__c>();
        this.newRecordList = new List<Contrato_Pai__c>();
    }

    public void onAfterUpdate(){
        new AtualizarDiaVencimentoVindiUseCase(newRecordList, oldRecordMap).executar();
    }
}