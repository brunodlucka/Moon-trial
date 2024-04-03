/**
 * @Author: Bruno Pereira
 * @Descrição: Handler da Trigger de SBQQQuote
 * @Data: 13/12/2021
 */
public class SBQQQuoteTriggerHandler {
    public List<SBQQ__Quote__c> newRecordList;
    public Map<Id, SBQQ__Quote__c> oldRecordMap;

    public void onAfterUpdate() {
        new AprovarCotacaoDowngradeUseCase(oldRecordMap, newRecordList).executar();
        new AtualizarStageNameOportunidadeUseCase(newRecordList).executar();
    }
}