public class ResgateCreditoTriggerHandler {
    public List<Resgate_de_Credito__c> newRecordList;

    public ResgateCreditoTriggerHandler() {
        this.newRecordList = new List<Resgate_de_Credito__c>();
    }
    
    public void onAfterInsert() {
        List<Gerar_PDF_Event__e> listEvent = new List<Gerar_PDF_Event__e>();

        for (Resgate_de_Credito__c resgateCredito : this.newRecordList) {
            Gerar_PDF_Event__e event = new Gerar_PDF_Event__e();
            event.Carta_de_credito_ID__c = resgateCredito.Carta_de_credito__c;
            event.ResgateCreditoId__c = resgateCredito.Id;
            listEvent.add(event);
        }

        if (!listEvent.isEmpty()) { EventBus.publish(listEvent); }
    }
}