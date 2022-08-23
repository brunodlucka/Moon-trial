/**
 * @Author: Bruno Pereira
 * @Descrição: Handler da Trigger de SBQQQuote
 * @Data: 13/12/2021
 */
public class SBQQQuoteTriggerHandler {
    public List<SBQQ__Quote__c> newRecordList;

    public void onAfterUpdate() {
        new AtualizarStageNameOportunidadeUseCase(newRecordList).executar();
    }
}