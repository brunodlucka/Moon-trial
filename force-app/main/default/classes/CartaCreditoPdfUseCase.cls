public class CartaCreditoPdfUseCase {

    public Map<Id, Carta_de_Credito__c> newRecordMap;

    public CartaCreditoPdfUseCase(Map<Id, Carta_de_Credito__c> newRecordMap) {
        this.newRecordMap = newRecordMap;
    }

    public void executar() {
        System.enqueueJob(new CriarNovoPdfQueueable(newRecordMap.keySet()));
    }

    public class CriarNovoPdfQueueable implements Queueable, Database.AllowsCallouts {

        Set<Id> cartaCreditoIdsSet;
        Map<Id, ContentVersion> contentVersionPorIdCartaMap;

        public criarNovoPdfQueueable(Set<Id> cartaCreditoIdsSet) {
            this.cartaCreditoIdsSet = cartaCreditoIdsSet;
            this.contentVersionPorIdCartaMap = new Map<Id, ContentVersion>();
        }

        public void execute(QueueableContext context) {
            try{
                criarNovoPdf(cartaCreditoIdsSet);
            }
            catch (Exception e) {
                System.debug(e);
                new Log().excecao(e);
            }
        }

        private void criarNovoPdf(Set<Id> cartaCreditoIdsSet){
            for(Id cartaCreditoId : cartaCreditoIdsSet){
                PageReference pageRef = page.CartaCreditoPdf;
                pageRef.getParameters().put('cartaCreditoId',cartaCreditoId);
                contentVersionPorIdCartaMap = PdfUtils.criarPdf(pageRef, 
                                                                'Carta de Crédito.pdf', 
                                                                cartaCreditoId,
                                                                contentVersionPorIdCartaMap);

            }
            Set<Id> contentVersionIds = PdfUtils.criarContentVersion(contentVersionPorIdCartaMap);
            PdfUtils.vincularPdfNoObjeto(contentVersionIds, cartaCreditoIdsSet, contentVersionPorIdCartaMap);
        }
    }
}