/**
 * @Author: Gabriel Oliveira
 * @Descrição: Trigger Handler do objeto Resgate
 * @Data: 01/02/2022
 */

public class ResgateTriggerHandler {

    public Map<Id, Resgate__c> oldRecordMap;
    public List<Resgate__c> newRecordList;

    public ResgateTriggerHandler() {
        this.oldRecordMap = new Map<Id, Resgate__c>();
        this.newRecordList = new List<Resgate__c>();
    }

    public void onAfterUpdate() {
        new FaturaVindiConversaoUseCase(newRecordList, oldRecordMap).executar();
        new EfetuarProcessosResgateCanceladoUseCase(newRecordList, oldRecordMap).executar();
        new GerarPedidosConversaoSAPUseCase(newRecordList, oldRecordMap).executar();
        new GerarPedidosRessarcimentoSAPUseCase(newRecordList, oldRecordMap).executar();
    }
    
    public void onBeforeUpdate() {
        new FinalizarProcessoConversaoUseCase(newRecordList, oldRecordMap).executar();
    }

    public void onAfterInsert() {
        new ExcluirCarrinhosDeReservaUseCase(newRecordList).executar();
        new CartaExpiradaIntegracaoSAPUseCase(newRecordList).executar();
        new DiariasExpiradasIntegracaoSAPUseCase(newRecordList).executar();
        new RDStationEnviarDadosDeReservaUseCase(newRecordList).executar();
    }
}