global class BatchBOsMigracaoReSAP implements Database.Batchable<SObject>, Database.AllowsCallouts{
    public List<Account> start(Database.BatchableContext bc) {
        return obterRegistrosParaProcessamento();
    }

    public void execute(Database.BatchableContext bc, List<Account> scope) {

        if (!scope.isEmpty()) {

            try {

                List<Account> contasParaAtualizar = new List<Account>();

                System.debug('<<<< Iniciando preenchimento migracao ReSAP. >>>>');

                for (Account conta : scope) {
                    System.debug('Conta --> ' + conta.Id);
                    new PopularObjetosMigracaoReSAP(conta).executar();

                    Account contaParaAtualizar = new Account();
                    contaParaAtualizar.Id = conta.Id;
                    contaParaAtualizar.ProcessadoCriacaoBOsMigracaoReSAP__c = true;
                    contasParaAtualizar.add(contaParaAtualizar);
                }

                if(contasParaAtualizar.size() > 0) update contasParaAtualizar; 

                System.debug('<<<< Finalizando preenchimento migracao ReSAP. >>>>');

            } catch(Exception ex) {
                System.debug('Exception Message -> ' + ex.getMessage());
                System.debug('Exception StackTrace -> ' + ex.getStackTraceString());
                new Log().excecao(ex);
            }

        }
    }

    public void finish(Database.BatchableContext bc) { 
        List<Account> registrosParaProcessar = obterRegistrosParaProcessamento();

        if (!registrosParaProcessar.isEmpty()) {
            if (!Test.isRunningTest()) System.scheduleBatch(new BatchBOsMigracaoReSAP(), 'Job Migracao ReSAP - Dinamico', 2, 1);
        }
    }

    private List<Account> obterRegistrosParaProcessamento() {
        return [SELECT Id, Id_Assinatura_Vindi__c FROM Account WHERE ProcessadoCriacaoBOsMigracaoReSAP__c = false AND Id_Assinatura_Vindi__c != null AND Type = 'Cliente' AND Id = '0018800000RzBvDAAV' LIMIT 5];
    }
}