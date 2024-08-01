Log log = new Log();
List<Log__c> logsGerados = new List<Log__c>();

ProdutoAssinaturaVindiCallout produtoAssinaturaVindiCallOut = new ProdutoAssinaturaVindiCallout(log);
List<SBQQ__QuoteLine__c> quoteLines = obterQuoteLines();

for (SBQQ__QuoteLine__c quoteLine : quoteLines) {
    System.debug('Rodando integração de quoteline -> ');
    System.debug('Id da quoteline: ' + quoteLine.Id);
    System.debug('Conta: ' + quoteLine.SBQQ__Quote__r.SBQQ__Account__r.Name);
    
    log.logs = new List<Log__c>();

    try {
        ProdutoAssinaturaVindiCallout.PricingSchema pricingSchema = new ProdutoAssinaturaVindiCallout.PricingSchema();
        pricingSchema.price = quoteLine.SBQQ__NetPrice__c / quoteLine.SBQQ__DefaultSubscriptionTerm__c;
        pricingSchema.schema_type = 'per_unit';

        ProdutoAssinaturaVindiCallout.ProductItem productItem = new ProdutoAssinaturaVindiCallout.ProductItem();
        productItem.product_id = Integer.valueOf(quoteLine.SBQQ__Product__r.IdVindi__c);
        productItem.subscription_id = Integer.valueOf(quoteLine.SBQQ__Quote__r.SBQQ__Account__r.Id_Assinatura_Vindi__c);
        productItem.cycles = Integer.valueOf(quoteLine.SBQQ__DefaultSubscriptionTerm__c);
        productItem.quantity = Integer.valueOf(quoteLine.SBQQ__Quantity__c);
        productItem.status = 'active';
        productItem.pricing_schema = pricingSchema;

        quoteLine.IdVindiItemAssinatura__c = produtoAssinaturaVindiCallOut.adicionarProdutoNaAssinatura(productItem)?.product_item?.id;
        System.debug('IdVindiItemAssinatura gerado: ' + quoteLine.IdVindiItemAssinatura__c);
    } catch (Exception ex) {
        System.debug('Ocorreu exception loop');
        System.debug('Message:' + ex.getMessage() + ' -> Stack:' + ex.getStackTraceString());
        log.excecaoSemSalvar(ex);
    } finally {
        log.setContaId(quoteLine.SBQQ__Quote__r.SBQQ__Account__c);
        log.setCotacao(quoteLine.SBQQ__Quote__c);
        logsGerados.addAll(log.logs);
    }
}

log.logs = logsGerados;

try {
    update quoteLines;
    log.salvar();
} catch (Exception ex) {
    System.debug('Ocorreu exception save');
    System.debug('Message:' + ex.getMessage() + ' -> Stack:' + ex.getStackTraceString());
    new Log().excecao(ex);
}

// método que seleciona os quotelines sem IdVindiItemAssinatura
public static List<SBQQ__QuoteLine__c> obterQuoteLines() {
    return [SELECT Id, 
                IdVindiItemAssinatura__c, 
                SBQQ__Product__r.IdVindi__c, 
                SBQQ__Quote__r.SBQQ__Account__r.Id_Assinatura_Vindi__c, 
                SBQQ__DefaultSubscriptionTerm__c, 
                SBQQ__Quantity__c, 
                SBQQ__NetPrice__c,
                SBQQ__Quote__c,
                SBQQ__Quote__r.SBQQ__Account__c,
                SBQQ__Quote__r.SBQQ__Account__r.Name
            FROM SBQQ__QuoteLine__c
            WHERE IdVindiItemAssinatura__c = null 
            AND SBQQ__EffectiveStartDate__c >= 2024-07-31
            AND SBQQ__Quote__r.SBQQ__Opportunity2__r.StageName = 'Fechado Ganho'
            AND SBQQ__Quote__r.SBQQ__Opportunity2__r.Tipo_da_Oportunidade__c = 'Renovação' LIMIT 20];
}