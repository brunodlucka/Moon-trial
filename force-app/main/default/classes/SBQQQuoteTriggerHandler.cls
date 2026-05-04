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
        new AprovarCotacaoBonificacaoUseCase(oldRecordMap, newRecordList).executar();
        new ReducaoAssinaturaAsyncUseCase(oldRecordMap, newRecordList).executar();
<<<<<<< HEAD
        new OrquestradorDiariasFuturasUseCase(newRecordList, oldRecordMap).executar();
=======
>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65
    }

    public void onBeforeUpsert() {
        // persiste a data atual se a data de inicio estiver vazia
        for (SBQQ__Quote__c quote : this.newRecordList) {
            if (quote.SBQQ__StartDate__c == null) {
                quote.SBQQ__StartDate__c = Date.today();
            }
        }
    }
}