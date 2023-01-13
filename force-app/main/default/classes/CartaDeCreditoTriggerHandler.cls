public class CartaDeCreditoTriggerHandler {
    public void onAfterInsert (
        List<Carta_de_Credito__c> cartasDeCredito,
        Map<Id, Carta_de_Credito__c> mapaDeCartasDeCredito
    ) {
        Log log = new Log();
        
        CriarCartaDeCreditoSAPUseCase criarCartaDeCreditoSAPUseCase = new CriarCartaDeCreditoSAPUseCase(
            new CartaDeCreditoRepository(),
            new CriarCartaDeCreditoSAPCallout(log),
            new ReconciliacaoSAPCallOut(log),
            log
        );

        criarCartaDeCreditoSAPUseCase.executar(cartasDeCredito);

        CartaCreditoPdfUseCase cartaCreditoPdfUseCase = new CartaCreditoPdfUseCase(mapaDeCartasDeCredito);

        cartaCreditoPdfUseCase.executar();
    }
}