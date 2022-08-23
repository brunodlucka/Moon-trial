global class CancelamentoInvoluntarioScheduler implements Schedulable {
    
    global void execute(SchedulableContext sc) {
        try {
            new CancelamentoInvoluntarioUseCase().iniciar();
        } catch (Exception ex) {
            new Log().excecao(ex);
        }
    }   
}