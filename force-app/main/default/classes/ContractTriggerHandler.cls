/**
 * @Author: Bruno Pereira
 * @Descrição: TriggerHandler de Disparo dos Contratos
 * @Data: 07/01/2022
 */
public class ContractTriggerHandler {
    public List<Contract> newRecordList;
    public Map<Id, Contract> oldRecordMap;

    public ContractTriggerHandler() {
        this.newRecordList = new List<Contract>();
        this.oldRecordMap = new Map<Id, Contract>();
    }

    public void onAfterInsert() {
        new EfetuarProcessosContratoCriadoUseCase(newRecordList).executar();
    }

    public void onAfterUpdate() {
        new EfetuarProcessosContratoUpdateUseCase(newRecordList, oldRecordMap).executar();
    }
}