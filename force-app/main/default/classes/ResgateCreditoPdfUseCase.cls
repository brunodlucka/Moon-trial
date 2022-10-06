public class ResgateCreditoPdfUseCase {
    public List<Resgate_de_Credito__c> newRecordList;
    public Map<Id, Id> mapResgateToCarta;

    public ResgateCreditoPdfUseCase(List<Resgate_de_Credito__c> newRecordList) {
        this.newRecordList = newRecordList;
        this.mapResgateToCarta = new Map<Id, Id>();
    }

    public void executar() {
        try{
            for(Resgate_de_Credito__c itemResgate : newRecordList){
                mapResgateToCarta.put(itemResgate.Id, itemResgate.Carta_de_Credito__c);
            }
            if(mapResgateToCarta.size() != 0){
                System.enqueueJob(new CriarNovoPdfQueueable(mapResgateToCarta));
            }
        }
        catch (Exception e) {
            System.debug(e);
            new Log().excecao(e);
        }
    }

    public class CriarNovoPdfQueueable implements Queueable, Database.AllowsCallouts {

        Map<Id, Id> mapResgateToCarta;
        Map<Id, ContentVersion> mapIdResgateParaContentVersion;

        public criarNovoPdfQueueable(Map<Id, Id> mapResgateToCarta) {
            this.mapResgateToCarta = mapResgateToCarta;
            this.mapIdResgateParaContentVersion = new Map<Id, ContentVersion>();
        }

        public void execute(QueueableContext context) {
            try{
                criarNovoPdf(mapResgateToCarta.keySet());
            }
            catch (Exception e) {
                System.debug(e);
                new Log().excecao(e);
            }
        }

        private void criarNovoPdf(Set<Id> resgateCreditoIdSet){
            for(Id resgateCreditoId : resgateCreditoIdSet){
                PageReference pageRef = page.CartaCreditoPdf;
                pageRef.getParameters().put('cartaCreditoId', mapResgateToCarta.get(resgateCreditoId));
                mapIdResgateParaContentVersion = PdfUtils.criarPdf(pageRef, 
                                                                   'Resgate de Crédito.pdf', 
                                                                   resgateCreditoId,
                                                                   mapIdResgateParaContentVersion);
            }
            Set<Id> contentVersionIds = PdfUtils.criarContentVersion(mapIdResgateParaContentVersion);
            PdfUtils.vincularPdfNoObjeto(contentVersionIds, mapResgateToCarta.keySet(), mapIdResgateParaContentVersion);
        }
    }
}