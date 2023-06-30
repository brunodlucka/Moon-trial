public class CancelarAssinaturaSAPUseCase {

    public Map<Id, SBQQ__Subscription__c> mapAssinaturas;

    public CancelarAssinaturaSAPUseCase(Map<Id, SBQQ__Subscription__c> mapAssinaturas) {
        this.mapAssinaturas = mapAssinaturas;
    }

    public void executar() {
        System.enqueueJob(new CancelarAssinaturaSAPQueueable(mapAssinaturas));
    }

    public class CancelarAssinaturaSAPQueueable implements Queueable, Database.AllowsCallouts {
        Map<Id, SBQQ__Subscription__c> mapAssinaturasQ;

        Log log;
        AssinaturaSAPCallout assinaturaSAPCallout;
        
        public CancelarAssinaturaSAPQueueable(Map<Id, SBQQ__Subscription__c> mapAssinaturas) {
            this.mapAssinaturasQ = mapAssinaturas;
            this.log = new Log();
            this.assinaturaSAPCallout = new AssinaturaSAPCallout(this.log);
        }

        public void execute(QueueableContext context) {
            try {
                cancelarAssinaturaSAP();
                this.log.salvar();
            }
            catch (Exception e) {
                new Log().excecao(e);
            }
        }

        private void cancelarAssinaturaSAP() {
            for (SBQQ__Subscription__c assinatura : this.mapAssinaturasQ.values()) {
                String assinaturaSapId = assinatura?.SBQQ__Contract__r?.Id_Assinatura_SAP__c;
                Account conta = new Account(Id = assinatura.SBQQ__Account__c);

                try {
                    if (String.isNotEmpty(assinaturaSapId)) {
                        AssinaturaSAPCallout.SubscriptionResponse subscriptionResponse = this.assinaturaSAPCallout.consultar(assinaturaSapId);
    
                        // atualiza a assinatura para aberta
                        AssinaturaSAPCallout.Subscription subscriptionStatus = new AssinaturaSAPCallout.Subscription();
                        subscriptionStatus.Status = 'asOnHold';
                        this.assinaturaSAPCallout.atualizar(assinaturaSapId, subscriptionStatus);
    
                        AssinaturaSAPCallout.Subscription subscriptionDados = new AssinaturaSAPCallout.Subscription();
                        List<AssinaturaSAPCallout.BlanketAgreementsItemsLine> listaItemsLine = new List<AssinaturaSAPCallout.BlanketAgreementsItemsLine>();
                        for (AssinaturaSAPCallout.BlanketAgreementsItemsLine item : subscriptionResponse.getItensAssinatura()) {
                            if(item.ItemNo == assinatura.SBQQ__Product__r.IdSAP__c){
                                listaItemsLine.add(new AssinaturaSAPCallout.BlanketAgreementsItemsLine().criar(1, 0.0, 0.0, item));
                                break;
                            }
                        }
    
                        // insere os itens com a assinatura em aberto
                        subscriptionDados.BlanketAgreements_ItemsLines = listaItemsLine;
                        this.assinaturaSAPCallout.atualizar(assinaturaSapId, subscriptionDados);
    
                        // atualiza a assinatura para encerrado
                        subscriptionStatus.Status = 'asTerminated';
                        subscriptionStatus.U_CancMemo = 'Cancelamento a pedido';
                        subscriptionStatus.TerminateDate = String.valueOf(Date.today());
                        this.assinaturaSAPCallout.atualizar(assinaturaSapId, subscriptionStatus);
    
                        this.log.setConta(conta);
                    }
                } catch (Exception ex) {
                    new Log().excecao(ex, conta);
                }
            }
        }
    }
}