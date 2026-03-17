public class EmitirCobrancaNaFaturaUseCase {

    public void enfileirarIntegracao(List<String> billIdsParaEmitirCobranca, Id contaId){
        Id jobId = System.enqueueJob(new EmitirCobrancaNaFaturaQueueable(billIdsParaEmitirCobranca, contaId));
        System.debug('[EmitirCobrancaNaFaturaUseCase] Integração enfileirada com Id: ' + jobId);
    }

    public class EmitirCobrancaNaFaturaQueueable implements Queueable, Database.AllowsCallouts {

        List<String> billIdsParaEmitirCobranca;
        Log log;
        Id contaId;
        FaturaVindiCallout faturaVindiCallout;

        public EmitirCobrancaNaFaturaQueueable(List<String> billIdsParaEmitirCobranca, Id contaId) {
            this.billIdsParaEmitirCobranca = billIdsParaEmitirCobranca;
            this.log = new Log();
            this.contaId = contaId;
            this.faturaVindiCallout = new FaturaVindiCallout(log);
        }

        public void execute(QueueableContext context) {

            try {
                
                for (String billId : billIdsParaEmitirCobranca) {
                    FaturaVindiCallout.BillResponse billResponse = faturaVindiCallout.emitirCobrancaNaFatura(billId);
                }

            } catch (Exception ex) {
                this.log.excecao(ex);
            }finally{
                if(this.contaId != null) log.setContaId(this.contaId);
                log.salvar();
            }

        }

    }
}