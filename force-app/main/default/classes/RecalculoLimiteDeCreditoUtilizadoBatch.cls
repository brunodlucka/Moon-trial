// RecalculoLimiteCreditoUtilizadoBatchTest
public without sharing class RecalculoLimiteDeCreditoUtilizadoBatch implements Database.Batchable<sObject> {

    private String query;

    public RecalculoLimiteDeCreditoUtilizadoBatch(String query) {
        this.query = query;
    }

    public RecalculoLimiteDeCreditoUtilizadoBatch() {}

    public Database.QueryLocator start(Database.BatchableContext bc) {
        if (query == null){
            query = 'SELECT Id FROM Account WHERE Type = \'Cliente\'';
        }

        return Database.getQueryLocator(query);
    }

    public void execute(Database.BatchableContext bc, List<Account> accountList){

        List<Id> accountIds = new List<Id>();

        for (Account account : accountList) {
            accountIds.add(account.Id);
        }

        List<SBQQ__Subscription__c> subsList = [SELECT Id, SBQQ__Account__c, Valor_Total_Liquido_da_Assinatura__c FROM SBQQ__Subscription__c WHERE Status__c = 'Ativo' AND SBQQ__EndDate__c >= TODAY AND SBQQ__RenewedDate__c = null AND SBQQ__Account__c IN :accountIds];


        Map<Id,Decimal> accountValorMap = new Map<Id,Decimal>();

        for (SBQQ__Subscription__c sub : subsList) {
            
            if(accountValorMap.containsKey(sub.SBQQ__Account__c)){

                Decimal valorAtual = accountValorMap.get(sub.SBQQ__Account__c);
                Decimal valorIncrementado = valorAtual + sub.Valor_Total_Liquido_da_Assinatura__c;

                accountValorMap.put(sub.SBQQ__Account__c, valorIncrementado);
                
            }else {
                accountValorMap.put(sub.SBQQ__Account__c, sub.Valor_Total_Liquido_da_Assinatura__c);
            }        
        }

        List<Account> contasParaAtualizar = new List<Account>();

        for (Id contaId : accountValorMap.keySet()) {

            Account conta = new Account();
            conta.Id = contaId;
            conta.Limite_de_Credito_Utilizado__c = accountValorMap.get(contaId);

            contasParaAtualizar.add(conta);
            
        }

        if(contasParaAtualizar.size() > 0) update contasParaAtualizar;
    }

    public void finish(Database.BatchableContext bc) {}

}