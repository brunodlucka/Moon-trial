public without sharing class CartaDeCancelamentoInvoluntarioScheduler implements Database.Batchable<sObject>, Database.AllowsCallouts, Schedulable{

    CartaDeCreditoRepository cartaRepo = new CartaDeCreditoRepository();

    public List<Carta_de_Credito__c> start(Database.BatchableContext bc) {
        List<Carta_de_Credito__c> cartasDeCredito = cartaRepo.obterCartasSemVinculoSAP();
        return cartasDeCredito;
    }

    public void execute(Database.BatchableContext bc, List<Carta_de_Credito__c> cartasDeCredito) {
        try{

            for (Carta_de_Credito__c carta : cartasDeCredito) {
                Log log = new Log();
                System.debug('CartaDeCancelamentoInvoluntarioScheduler ');
                CriarCartaDeCreditoSAPUseCase criarCartaDeCreditoSAPUseCase = new CriarCartaDeCreditoSAPUseCase(
                    new CartaDeCreditoRepository(),
                    new CriarCartaDeCreditoSAPCallout(log),
                    new ReconciliacaoSAPCallOut(log),
                    log
                );
        
                criarCartaDeCreditoSAPUseCase.executar(cartasDeCredito);

                Map<Id, Carta_de_Credito__c> mapaDeCartasDeCredito = new Map<Id, Carta_de_Credito__c>();

                for(Carta_de_Credito__c c : cartasDeCredito) {
                    mapaDeCartasDeCredito.put(c.Id, c);
                }

                CartaCreditoPdfUseCase cartaCreditoPdfUseCase = new CartaCreditoPdfUseCase(mapaDeCartasDeCredito);

                cartaCreditoPdfUseCase.executar();
            }

        } catch (Exception ex) {
            new Log().excecao(ex);
        }
    }

    public void finish(Database.BatchableContext bc) {
        System.debug('Processo de cancelamento involuntário finalizado');
    }

    public void execute(SchedulableContext sc) {
        Database.executeBatch(this, 1);
    }

}