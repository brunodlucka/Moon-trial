trigger GerarPDFCartaDeCreditoEventHandler on Gerar_PDF_Event__e (after insert) {
    try {
        for (Gerar_PDF_Event__e event : Trigger.New) {
            Id cartaDeCreditoId = event.Carta_de_credito_ID__c;

            Map<Id, Carta_de_Credito__c> mapCartaDeCredito = new Map<Id, Carta_de_Credito__c>();
            mapCartaDeCredito.put(cartaDeCreditoId, null);

            new CartaCreditoPdfUseCase(mapCartaDeCredito).executar();
        }        
    } catch (Exception e) {
        new Log().excecao(e);
    }
}