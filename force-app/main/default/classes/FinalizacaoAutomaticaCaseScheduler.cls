public class FinalizacaoAutomaticaCaseScheduler implements Schedulable, Database.Batchable<SObject> {

    CaseRepository caseRepository;
    
    public FinalizacaoAutomaticaCaseScheduler(){
        this.caseRepository = new CaseRepository();
    }
    
    public List<Case> start(Database.BatchableContext bc) {
        System.debug('start FinalizacaoAutomaticaCaseScheduler.');
        
        Integer qtd = ConfiguracaoEmpresaUtils.obterDiasInatividadeFinalizacaoAutomaticaCaso();
        Date dataCorteInativos = null;
        if ( qtd == 0 ){
            dataCorteInativos = Date.today();
        } else {
            dataCorteInativos = Date.today().addDays(-qtd);
        }

        return this.caseRepository.obterCasosInativosParaFinalizacao(dataCorteInativos);
    }

    public void execute(Database.BatchableContext bc, List<Case> cases) {
        System.debug('execute FinalizacaoAutomaticaCaseScheduler');
        
        System.debug('FinalizacaoAutomaticaCaseScheduler:atualizaStatusParaFinalizado');
        
        for ( Case caseForUpdate : cases ) {
            caseForUpdate.Status = CasePickListsValues.FINALIZADO;
            caseForUpdate.Motivo_da_finalizacao__c = CasePickListsValues.MOTIVO_FINALIZACAO_INATIVIDADE;   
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