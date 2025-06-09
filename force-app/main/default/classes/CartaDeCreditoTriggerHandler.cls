public class CartaDeCreditoTriggerHandler {

    public List<Carta_de_Credito__c> cartasDeCredito;
    public Map<Id, Carta_de_Credito__c> mapaDeCartasDeCredito; //oldMAP

    public CartaDeCreditoTriggerHandler(List<Carta_de_Credito__c> cartasDeCredito, Map<Id, Carta_de_Credito__c> mapaDeCartasDeCredito){
        this.cartasDeCredito = cartasDeCredito;
        this.mapaDeCartasDeCredito = mapaDeCartasDeCredito;
    }

    public void onAfterInsert() {

        List<String> cartasDeCreditoPorObitoIds = new List<String>();

        for (Carta_de_Credito__c carta : cartasDeCredito) {    
            // geração do PDF da carta de crédito
            Gerar_PDF_Event__e event = new Gerar_PDF_Event__e();
            event.Carta_de_credito_ID__c = carta.Id;
            EventBus.publish(event);

            if(cartaDeCreditoPorObitoCriada(carta)){
                cartasDeCreditoPorObitoIds.add(carta.Id);
            }
        }

        if(cartasDeCreditoPorObitoIds.size() > 0) new CartaDeCreditoPorObitoUseCase(cartasDeCreditoPorObitoIds, null).criarCartaDeCreditoSAP();
    }

    public void onAfterUpdate() {

        List<Carta_de_Credito__c> cartasDeCreditoPorObito = new List<Carta_de_Credito__c>();

        for (Carta_de_Credito__c carta : cartasDeCredito) {
            if(cartaDeCreditoTransferidaPorObito(carta)){
                cartasDeCreditoPorObito.add(carta);
            }
        } 

        if(cartasDeCreditoPorObito.size() > 0) new CartaDeCreditoPorObitoUseCase(null, cartasDeCreditoPorObito).cancelarCartaDeCreditoSAP();
    }

    private Boolean cartaDeCreditoPorObitoCriada(Carta_de_Credito__c carta){
        return carta.CartaDeCreditoOriginal__c != null && carta.Origem__c == CartaDeCreditoPickListsValues.COMUNICADO_OBITO && carta.Valor_inicial__c > 0;
    }
    private Boolean cartaDeCreditoTransferidaPorObito(Carta_de_Credito__c carta){
        return carta.CartaDeCreditoOriginal__c == null && carta.Origem__c == CartaDeCreditoPickListsValues.COMUNICADO_OBITO 
            && carta.CartaTransferida__c == true && mapaDeCartasDeCredito.get(carta.Id).CartaTransferida__c == false
            && carta.DocEntry_SAP__c != null && carta.CanceladoNoSAP__c == false;
    }
}