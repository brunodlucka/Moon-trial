global class BatchEmptyRecycleBinLog implements Database.Batchable<SObject> {

    global Database.QueryLocator start(Database.BatchableContext bc) {
        // Consulta apenas registros do tipo Log__c que estão na lixeira
        return Database.getQueryLocator([
            SELECT Id FROM Log__c WHERE IsDeleted = TRUE ALL ROWS
        ]);
    }

    global void execute(Database.BatchableContext bc, List<SObject> scope) {
        // Exclusão permanente dos registros
        try {
            List<SObject> toDelete = new List<SObject>();
            for (SObject s : scope) {
                toDelete.add(s);
            }

            // Apaga definitivamente
            Database.emptyRecycleBin(toDelete);
        } catch (Exception e) {
            System.debug('Erro ao apagar registros: ' + e.getMessage());
        }
    }

    global void finish(Database.BatchableContext bc) {
        System.debug('Batch finalizado. Registros apagados permanentemente.');

        LogRepository logRepo = new LogRepository();
        Log__c log = logRepo.obterLogDeControle();

        if(log != null){
            log.DataDoEsvaziamentoDaLixeira__c = Date.today();
            logRepo.atualizar(log);
        }
    }
}