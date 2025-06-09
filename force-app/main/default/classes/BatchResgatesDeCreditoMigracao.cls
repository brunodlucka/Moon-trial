global class BatchResgatesDeCreditoMigracao implements Database.Batchable<SObject>{

    public List<Item_de_manutencao__c> start(Database.BatchableContext bc) {
        return obterRegistrosParaProcessamento();
    }

    public void execute(Database.BatchableContext bc, List<Item_de_manutencao__c> scope) {

        System.debug('Scope size::: ' + scope.size());

        if (!scope.isEmpty()) {
            new ResgatesDeCreditoMigracaoUseCase(scope).executar();
        }
    }

    public void finish(Database.BatchableContext bc) {}

    private List<Item_de_manutencao__c> obterRegistrosParaProcessamento(){
        return [SELECT Id, CartaDeCredito__c, RecordTypeId, Conta__c, DataCriacaoVindi__c, ValorTotal__c, IdVindi__c, Assinatura__r.SBQQ__OriginalQuoteLine__c
                FROM Item_de_manutencao__c 
                WHERE ((RecordTypeId = :ItemDeManutencaoTipoDeRegistro.ABATIMENTO_MENSALIDADE AND Assinatura__c != null) OR RecordTypeId = :ItemDeManutencaoTipoDeRegistro.ABATIMENTO_MULTA) AND CartaDeCredito__c = null AND DataCriacaoVindi__c <> null];
    }

}