public class FinalizacaoAutomaticaCaseScheduler implements Schedulable, Database.Batchable<SObject> {

    CaseRepository caseRepository;
    
    public FinalizacaoAutomaticaCaseScheduler(){
        this.caseRepository = new CaseRepository();
    }
    
    public List<Case> start(Database.BatchableContext bc) {
        System.debug('start FinalizacaoAutomaticaCaseScheduler.');
        
        return this.caseRepository.obterCasosInativosInativosAMaisDe5DiasParaFinalizacao();
    }

    public void execute(Database.BatchableContext bc, List<Case> cases) {
        System.debug('execute FinalizacaoAutomaticaCaseScheduler');
        
        System.debug('FinalizacaoAutomaticaCaseScheduler:atualizaStatusParaFinalizado');
        
        for ( Case caseForUpdate : cases ) {
            caseForUpdate.Status = CasePickListsValues.FINALIZADO;
            caseForUpdate.Motivo_da_Finalizacao__c = CasePickListsValues.MOTIVO_FINALIZACAO_INATIVIDADE;   
        }
        
        Database.update(cases, false);
    }
    
    public void finish(Database.BatchableContext bc){
        System.debug('finish FinalizacaoAutomaticaCaseScheduler.');
    }

    public void execute(SchedulableContext ctx) {
        System.debug('execute 2 FinalizacaoAutomaticaCaseScheduler.');
        Database.executeBatch(this);
    }
    
}