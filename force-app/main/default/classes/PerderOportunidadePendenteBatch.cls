/**
 * Classe Batch que realiza o processo de perda automática de oportunidades pendentes.
 * Atualmente está processando 1 oportunidade por vez dentro do método execute da classe PerderOportunidadeInativaJob.
 * Autor: Leonardo Barão
 * Data: 12/04/2024
 */
public class PerderOportunidadePendenteBatch implements Database.Batchable<sObject>, Database.AllowsCallouts {
    OpportunityRepository oppRepo;

    public PerderOportunidadePendenteBatch() {
        this.oppRepo = new OpportunityRepository();
    }

    public List<Opportunity> start(Database.BatchableContext bc) {
        return this.oppRepo.buscarOportunidadesInativasParaPerdaAutomatica();
    }
    
    public void execute(Database.BatchableContext bc, List<Opportunity> oportunidades) {
        if (!oportunidades.isEmpty()) {
            Opportunity oportunidade = oportunidades.get(0);
            System.debug('Oportunidade ' + oportunidade.Name + ' iniciando processamento de perda...');
            System.enqueueJob(new PerderOportunidadePendenteUseCase(oportunidade));
        }
    }   
    
    public void finish(Database.BatchableContext bc) {
        System.debug('Batch de perda automatica de oportunidades inativas finalizado.');
    }
}