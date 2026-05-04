/**
 * @Author: Junior Zandrowski
 * @Descrição: Use Case criada para tratativas pós cancelamento. É necessário ajustar o campo SBQQ__RenewalQuantity__c da Assinatura para que uma Assinatura Cancelada não renove. 
 * @Data: 17/04/2026
 */
public class AjustesPosCancelamentoUseCase {

    List<SBQQ__Subscription__c> newRecordList;
    Map<Id, SBQQ__Subscription__c> oldRecordMap;

    public AjustesPosCancelamentoUseCase(List<SBQQ__Subscription__c> newRecordList, Map<Id, SBQQ__Subscription__c> oldRecordMap) {
        this.newRecordList = newRecordList;
        this.oldRecordMap = oldRecordMap;
    }

    public void iniciar(){

        for (SBQQ__Subscription__c assinatura : this.newRecordList) {
            if(devePassarPeloFluxo(assinatura)){
                assinatura.SBQQ__TerminatedDate__c = Date.today();
            }
        }

    }

    public Boolean devePassarPeloFluxo(SBQQ__Subscription__c assinatura){

        String statusUpperCase = assinatura.Status__c.toUpperCase();
        String comparador = 'CANCELA';
        Boolean realizouCancelamento = statusUpperCase.startsWith(comparador);

        return (assinatura.Status__c != this.oldRecordMap.get(assinatura.Id).Status__c && realizouCancelamento);
    }

}