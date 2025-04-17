/**
 * Classe de JOB que realiza chamada da UseCase de integração de carta de crédito no SAP.
 * Autor: Leonardo Barão
 * Data: 17/04/2025
 */
public class CriarCartaDeCreditoSAPScheduler implements Schedulable, Database.Batchable<SObject>, Database.AllowsCallouts {
    Log log;
    TokenSAP token;

    CartaDeCreditoRepository cartaRepo;

    public CriarCartaDeCreditoSAPScheduler() {
        this.log = new Log();
        this.token = new TokenSAP(this.log);
        this.cartaRepo = new CartaDeCreditoRepository();
    }

    public void execute(SchedulableContext ctx) {
        Database.executeBatch(this, 50);
    }

    public List<Carta_de_Credito__c> start(Database.BatchableContext bc) {
        return this.cartaRepo.obterCartasSemVinculoSAP();
    }

    public void execute(Database.BatchableContext bc, List<Carta_de_Credito__c> cartas) {
        List<Log__c> logs = new List<Log__c>();

        for (Carta_de_Credito__c carta : cartas) {
            System.debug('Iniciando integração da carta de crédito -> ' + carta.Name);
            this.log.logs.clear();

            try {
                new CriarCartaDeCreditoSAPUseCase(carta, this.log, this.token);
            } catch (Exception ex) {
                System.debug('Falha na integração da carta de crédito -> ' + carta.Name);
                this.log.excecaoSemSalvar(ex);
            } finally {
                this.log.setContaId(carta.Conta__c);
                logs.addAll(this.log.logs);
            }
        }

        update cartas;
        insert logs;
    }
    
    public void finish(Database.BatchableContext bc) {
        System.debug('Finalizou JOB de criar carta de crédito no SAP.');
    }
}