public class ProcessoRetryObterParcelaSAPUseCase {

    public ProcessoRetryParcelaSAP__e event;

    public ProcessoRetryObterParcelaSAPUseCase(ProcessoRetryParcelaSAP__e event) {
        this.event = event;
    }

    public void executar() {
        ProcessoRetryObterParcelaAsync(this.event.CardCode__c, this.event.NumAtCard__c, this.event.QuoteLineId__c, this.event.UCategory__c, this.event.UnitPrice__c, this.event.Tentativa__c);
    }

    @future(callout=true)
    public static void ProcessoRetryObterParcelaAsync(String cardCode, String numAtCard, String quoteLineId, String uCategory, Decimal unitPrice, Decimal tentativa){

        QuoteLineRepository quoteLineRepo = new QuoteLineRepository();
        Log log = new Log();
        TokenSAP token = new TokenSAP(log);
        ParcelaSAPCallout parcelaSAPCallout = new ParcelaSAPCallout(log, token);

        ProcessoRetryParcelaSAP__e event = new ProcessoRetryParcelaSAP__e();
                                   event.QuoteLineId__c = quoteLineId;
                                   event.CardCode__c    = cardCode;
                                   event.NumAtCard__c   = numAtCard;
                                   event.UCategory__c   = uCategory;
                                   event.UnitPrice__c   = unitPrice;

        String filter = 'CardCode eq \'' + event.CardCode__c + '\' and NumAtCard eq \'' + event.NumAtCard__c + '\'';
        String selectProperties = 'DocEntry,DocNum,TransNum,DocDate,DocDueDate,DocumentLines';

        try {
            List<ParcelaSAPCallout.Parcela> parcelas = parcelaSAPCallout.recuperarParcelas(filter, selectProperties);

            ParcelaSAPCallout.Parcela parcelaEncontrada = null;
            
            for (ParcelaSAPCallout.Parcela invoice : parcelas) {
                for (ParcelaSAPCallout.ItemParcela documentLine : invoice.DocumentLines) {
                    if(documentLine.U_Category == event.UCategory__c && documentLine.UnitPrice == event.UnitPrice__c){
                        parcelaEncontrada = invoice;
                        break;
                    }
                }
            }

            if(parcelaEncontrada != null) {

                SBQQ__QuoteLine__c linha = new SBQQ__QuoteLine__c();
                linha.Id                 = event.QuoteLineId__c;
                linha.TransNum__c        = parcelaEncontrada.TransNum;
                linha.DocEntry__c        = parcelaEncontrada.DocEntry;
                linha.DocNum__c          = parcelaEncontrada.DocNum;

                quoteLineRepo.atualizar(linha);

            }else {                
                Decimal tentativaIncrementada = tentativa + 1;

                if(tentativaIncrementada < 10){
                    event.Tentativa__c = tentativaIncrementada;
                    EventBus.publish(event);
                }
            }
        } catch (Exception ex) {
            String message = ex.getMessage();
            log.excecao(ex);

            if (message.contains('Read timed out')) {

                Decimal tentativaIncrementada = tentativa + 1;

                if(tentativaIncrementada < 10){
                    event.Tentativa__c = tentativaIncrementada;
                    EventBus.publish(event);
                }
            }
        }
        
    }
}