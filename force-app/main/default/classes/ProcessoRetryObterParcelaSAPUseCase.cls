public class ProcessoRetryObterParcelaSAPUseCase {

    public ProcessoRetryParcelaSAP__e event;

    public ProcessoRetryObterParcelaSAPUseCase(ProcessoRetryParcelaSAP__e event) {
        this.event = event;
    }

    public void executar() {
        ProcessoRetryObterParcelaAsync(this.event.CardCode__c, this.event.NumAtCard__c, this.event.QuoteLineId__c, this.event.UCategory__c, this.event.UnitPrice__c, this.event.Tentativa__c, this.event.ItemDeManutencaoId__c);
    }

    @future(callout=true)
    public static void ProcessoRetryObterParcelaAsync(String cardCode, String numAtCard, String quoteLineId, String uCategory, Decimal unitPrice, Decimal tentativa, String itemManutencaoId){

        QuoteLineRepository quoteLineRepo = new QuoteLineRepository();
        ItemDeManutencaoRepository itemRepo = new ItemDeManutencaoRepository();
        Log log = new Log();
        TokenSAP token = new TokenSAP(log);
        ParcelaSAPCallout parcelaSAPCallout = new ParcelaSAPCallout(log, token);

        ProcessoRetryParcelaSAP__e event = new ProcessoRetryParcelaSAP__e();
                                   event.QuoteLineId__c = quoteLineId;
                                   event.CardCode__c    = cardCode;
                                   event.NumAtCard__c   = numAtCard;
                                   event.UCategory__c   = uCategory;
                                   event.UnitPrice__c   = unitPrice;
                                   event.ItemDeManutencaoId__c = itemManutencaoId;

        String filter = 'CardCode eq \'' + event.CardCode__c + '\' and NumAtCard eq \'' + event.NumAtCard__c + '\'+and+Cancelled+eq+\'tNO\'';
        String selectProperties = 'DocEntry,DocNum,TransNum,DocDate,DocDueDate,DocumentLines,Cancelled';
        
        Boolean verificarIdAuxiliar = (event.ItemDeManutencaoId__c != null);
        Item_de_manutencao__c itemManutencaoReferencia;
        if (verificarIdAuxiliar) itemManutencaoReferencia = new ItemDeManutencaoRepository().obterPorId(event.ItemDeManutencaoId__c);

        try {
            List<ParcelaSAPCallout.Parcela> parcelas = parcelaSAPCallout.recuperarParcelas(filter, selectProperties);

            ParcelaSAPCallout.Parcela parcelaEncontrada = null;
            
            for (ParcelaSAPCallout.Parcela invoice : parcelas) {
                for (ParcelaSAPCallout.ItemParcela documentLine : invoice.DocumentLines) {
                    if(documentLine.CostingCode2 == event.UCategory__c && documentLine.UnitPrice == event.UnitPrice__c && 
                      (!verificarIdAuxiliar || (verificarIdAuxiliar && documentLine.U_IdAux == itemManutencaoReferencia.Name))){
                        parcelaEncontrada = invoice;
                        break;
                    }
                }
            }

            if(parcelaEncontrada != null) {

                if(event.QuoteLineId__c != null){

                    SBQQ__QuoteLine__c linha = new SBQQ__QuoteLine__c();
                    linha.Id                 = event.QuoteLineId__c;
                    linha.TransNum__c        = parcelaEncontrada.TransNum;
                    linha.DocEntry__c        = parcelaEncontrada.DocEntry;
                    linha.DocNum__c          = parcelaEncontrada.DocNum;

                    quoteLineRepo.atualizar(linha);
                }else {

                    if(event.ItemDeManutencaoId__c != null){

                        Item_de_manutencao__c item = new Item_de_manutencao__c();
                        item.Id                    = event.ItemDeManutencaoId__c;
                        item.TransNum__c           = parcelaEncontrada.TransNum;
                        item.DocEntry__c           = parcelaEncontrada.DocEntry;
                        item.DocNum__c             = parcelaEncontrada.DocNum;

                        itemRepo.atualizar(item);
                    }
                }
                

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