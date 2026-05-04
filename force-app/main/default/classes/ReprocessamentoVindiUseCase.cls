/**
 * @description       : Use case responsável pelo reprocessamento de descontos de itens de assinatura na Vindi
 * @author            : rewell.sousa@viagensmontreal.com
 * @group             : 
 * @last modified on  : 04-02-2026
 * @last modified by  : ChangeMeIn@UserSettingsUnder.SFDoc
**/
public virtual class ReprocessamentoVindiUseCase {

    protected FaturaVindiCallout faturaVindiCallout;
    protected QuoteLineRepository quoteLineRepository;
    protected List<SBQQ__QuoteLine__c> quoteLines;
    Log log;

    /*
        key = id da assinatura no salesforce
        value = Id da QuoteLine no Salesforce
    */
    protected Map<String, String> mapDadosParaVerificar;

    /*
        key = Id da QuoteLine no Salesforce
        value = Id do desconto na Vindi
    */
    protected Map<String, String> mapDadosParaAtualizar;

    /*
        key = id da Quote line no salesforce
        value = id da assinatura da quote line 
    */
    protected map<String, String> mapQuotelineDesconto;

    public ReprocessamentoVindiUseCase(List<SBQQ__QuoteLine__c> quoteLines){
        this.quoteLines = quoteLines;
        this.mapDadosParaVerificar = new Map<String, String>();
        this.mapQuotelineDesconto = new Map<String, String>();        
        this.mapDadosParaAtualizar = new Map<String, String>();
        this.faturaVindiCallout = new FaturaVindiCallout();
        this.quoteLineRepository = new QuoteLineRepository();
        this.log = new Log();
    }

    public virtual void iniciar(){
        try {
            if (this.quoteLines == null || this.quoteLines.isEmpty()) {
                return;
            }

            obterAssinaturasEPrepararMapa();
            processarAssinaturas();
            atualizarQuoteLines(this.mapDadosParaAtualizar);

        } catch (Exception ex) {
            this.log.excecaoSemSalvar(ex);
        } 
    }

    protected virtual void obterAssinaturasEPrepararMapa(){
        for (SBQQ__QuoteLine__c ql : this.quoteLines) {
            if (ql.SBQQ__Quote__r == null ||
                ql.SBQQ__Quote__r.SBQQ__Account__r == null ||
                String.isBlank(ql.SBQQ__Quote__r.SBQQ__Account__r.Id_Assinatura_Vindi__c)) {
                continue;
            }

            this.mapDadosParaVerificar.put(
                ql.SBQQ__Quote__r.SBQQ__Account__r.Id_Assinatura_Vindi__c,
                ql.Id
            );
            this.mapQuotelineDesconto.put(ql.SBQQ__Quote__r.SBQQ__Account__r.Id_Assinatura_Vindi__c,ql.IdVindiItemAssinatura__c);
        }
    }

    virtual void processarAssinaturas(){
        for (String assinaturaId : this.mapDadosParaVerificar.keySet()) {
            try{
                integrarVindi(assinaturaId);
            }catch(Exception ex){
                this.log.excecaoSemSalvar(ex);
            }
        }
    }

    protected virtual void integrarVindi(String assinaturaId){
        try {
            FaturaVindiCallout.BillResponse response = this.faturaVindiCallout.consultarPor(assinaturaId);

            this.log.add(
                LogTipo.INTEGRACAO_VINDI,
                'Consulta de faturas da assinatura: ' + assinaturaId,
                String.valueOf(response)
            );

            if (!responsevalida(response)) {
                return;
            }

            final String quoteLineId = this.mapDadosParaVerificar.get(assinaturaId);
            final String vindiItemId = this.mapQuotelineDesconto.get(assinaturaId);
            if (String.isBlank(quoteLineId) || String.isBlank(vindiItemId)) {
                return;
            }

            for (FaturaVindiCallout.Bill bill : response.bills) {
                if (!possuiBillItens(bill)) {
                    continue;
                }
                processarBillItens(vindiItemId, quoteLineId, bill.bill_items);
            }

        } catch (Exception ex) {
            this.log.excecaoSemSalvar(ex);
        } 
    }

    protected Boolean responsevalida(FaturaVindiCallout.BillResponse response) {
        return response != null && response.bills != null && !response.bills.isEmpty();
    }

    protected Boolean possuiBillItens(FaturaVindiCallout.Bill bill) {
        return bill != null && bill.bill_items != null && !bill.bill_items.isEmpty();
    }

    protected void processarBillItens(String vindiItemId, String quoteLineId, List<FaturaVindiCallout.BillItem> items) {
        for (FaturaVindiCallout.BillItem billItem : items) {
            if (!billItemValido(billItem, vindiItemId)) {
                continue;
            }
            this.mapDadosParaAtualizar.put(quoteLineId, billItem.discount.id);
        }
    }

    protected Boolean billItemValido(FaturaVindiCallout.BillItem billItem, String vindiItemId) {
        return billItem != null
            && billItem.discount != null
            && billItem.product_item != null
            && billItem.product_item.id == vindiItemId;
    }

    public virtual void atualizarQuoteLines(Map<String, String> mapDadosParaAtualizar){
        try {
            if (mapDadosParaAtualizar == null || mapDadosParaAtualizar.isEmpty()) {
                System.debug('Nenhuma QuoteLine precisa ser atualizada.');
                return;
            }

            List<SBQQ__QuoteLine__c> quoteLinesParaAtualizar = new List<SBQQ__QuoteLine__c>();

            for (String quoteLineId : mapDadosParaAtualizar.keySet()) {
                quoteLinesParaAtualizar.add(new SBQQ__QuoteLine__c(
                    Id = quoteLineId,
                    IdVindiItemAssinaturaDesconto__c = mapDadosParaAtualizar.get(quoteLineId)
                ));
            }

            if (!quoteLinesParaAtualizar.isEmpty()) {
                this.quoteLineRepository.atualizar(quoteLinesParaAtualizar);
                System.debug('QuoteLines atualizadas com sucesso: ' + quoteLinesParaAtualizar.size());

            }

        } catch (Exception ex) {
            this.log.excecaoSemSalvar(ex);
            System.debug('Erro ao atualizar QuoteLines: ' + ex.getMessage());
        } finally {
            this.log.salvar();
        }
    }

}