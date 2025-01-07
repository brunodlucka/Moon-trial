trigger GerarPDFCartaDeCreditoEventHandler on Gerar_PDF_Event__e (after insert) {
    Map<Id, Id> mapResgatesCredito = new Map<Id, Id>();

    for (Gerar_PDF_Event__e event : Trigger.New) {    
        if (event.ResgateCreditoId__c != null) {
            Id resgateCreditoId = event.ResgateCreditoId__c;
            Id cartaDeCreditoId = event.Carta_de_credito_ID__c;
            mapResgatesCredito.put(resgateCreditoId, cartaDeCreditoId);
        } else if (event.Carta_de_credito_ID__c != null) {
            Id cartaDeCreditoId = event.Carta_de_credito_ID__c;

            Map<Id, Carta_de_Credito__c> mapCartaDeCredito = new Map<Id, Carta_de_Credito__c>();
            mapCartaDeCredito.put(cartaDeCreditoId, null);
    
            new CartaCreditoPdfUseCase(mapCartaDeCredito).executar();
        } 
    }        

    if (!mapResgatesCredito.isEmpty()) { new ResgateCreditoPdfUseCase(mapResgatesCredito).executar(); }
}