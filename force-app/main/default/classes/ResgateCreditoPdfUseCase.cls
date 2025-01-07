public class ResgateCreditoPdfUseCase {
    Map<Id, Id> mapResgatesCredito;

    public ResgateCreditoPdfUseCase(Map<Id, Id> mapResgatesCredito) {
        this.mapResgatesCredito = mapResgatesCredito;
    }

    public void executar() {
        try {
            if (!this.mapResgatesCredito.isEmpty()) {
                System.enqueueJob(new ResgateCreditoPdfQueueable(this.mapResgatesCredito));
            }
        } catch (Exception e) {
            System.debug(e);
            new Log().excecao(e);
        }
    }

    public class ResgateCreditoPdfQueueable implements Queueable, Database.AllowsCallouts {
        Map<Id, Id> mapResgatesCredito;
        Map<Id, ContentVersion> mapIdResgateParaContentVersion;

        public ResgateCreditoPdfQueueable(Map<Id, Id> mapResgatesCredito) {
            this.mapResgatesCredito = mapResgatesCredito;
            this.mapIdResgateParaContentVersion = new Map<Id, ContentVersion>();
        }

        public void execute(QueueableContext context) {
            try{
                criarNovoPdf();
            }
            catch (Exception e) {
                System.debug(e);
                new Log().excecao(e);
            }
        }

        private void criarNovoPdf() {
            for (Id resgateCreditoId : this.mapResgatesCredito.keySet()) {
                PageReference pageRef = page.CartaCreditoPdf;
                pageRef.getParameters().put('cartaCreditoId', this.mapResgatesCredito.get(resgateCreditoId));
                mapIdResgateParaContentVersion = PdfUtils.criarPdf(pageRef, 
                                                                   'Resgate de Crédito.pdf', 
                                                                   resgateCreditoId,
                                                                   mapIdResgateParaContentVersion);
            }
            Set<Id> contentVersionIds = PdfUtils.criarContentVersion(mapIdResgateParaContentVersion);
            PdfUtils.vincularPdfNoObjeto(contentVersionIds, this.mapResgatesCredito.keySet(), mapIdResgateParaContentVersion);
        }
    }
}