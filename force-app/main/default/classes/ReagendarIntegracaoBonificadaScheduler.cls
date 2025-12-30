//IntegracaoAssinaturaBonificadaSAPTest
public class ReagendarIntegracaoBonificadaScheduler implements Schedulable, Database.AllowsCallouts {

    private Map<Id, Case> centroDeCustoPorAssinaturaMap;
    Integer contadorReagendamentos;

    public ReagendarIntegracaoBonificadaScheduler(Map<Id, Case> centroDeCustoPorAssinaturaMap, Integer contadorReagendamentos) {
        this.centroDeCustoPorAssinaturaMap = centroDeCustoPorAssinaturaMap;
        this.contadorReagendamentos = contadorReagendamentos;
    }

    public void execute(SchedulableContext sc) {
        Integer contadorReagendamentosAtualizado = this.contadorReagendamentos + 1;
        System.enqueueJob(new IntegracaoAssinaturaBonificadaSAPUseCase(this.centroDeCustoPorAssinaturaMap, contadorReagendamentosAtualizado));
    }
}