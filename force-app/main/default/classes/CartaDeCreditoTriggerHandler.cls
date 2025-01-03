public class CartaDeCreditoTriggerHandler {

    public void onAfterInsert(List<Carta_de_Credito__c> cartasDeCredito, Map<Id, Carta_de_Credito__c> mapaDeCartasDeCredito) {
        for (Carta_de_Credito__c carta : cartasDeCredito) {
            // integração da carta de crédito com o SAP
            if (!Test.isRunningTest()) { CriarCartaDeCreditoSAPUseCase.executarAsync(carta.Id); }

            // geração do PDF da carta de crédito
            Gerar_PDF_Event__e event = new Gerar_PDF_Event__e();
            event.Carta_de_credito_ID__c = carta.Id;
            Eventbus.publish(event);
        }
    }
}