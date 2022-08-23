global class SincronizacaoHotelariaAgendada implements Schedulable {
    private Log log;
    private List<integer> codigoDosEstados;
    private SincronizarHotelariaUseCase sincronizarHotelariaUseCase;

    public SincronizacaoHotelariaAgendada (List<integer> codigoDosEstados) {
        this.log = new Log();
        this.sincronizarHotelariaUseCase = new SincronizarHotelariaUseCase(
            new PesquisarHoteisCalloutOmnibees(),
            new AdministracaoHotelariaRepository()
        );
        
        this.codigoDosEstados = codigoDosEstados;
    }

    global void execute (SchedulableContext context) {
        try {
            sincronizarHotelariaUseCase.executar(codigoDosEstados);
        } catch (Exception ex) {
            log.excecao(ex);
        }
    }
}