Log log = new Log();
TokenSAP token = new TokenSAP(log);
SBQQ__QuoteLine__c linhaCotacao = obterPorQuoteLineId('a0v88000002CICvAAO');

try {
    Id contratoFilhoId = new SubscriptionRepository().obterPorCotacao(linhaCotacao.SBQQ__Quote__c).SBQQ__Contract__r.Id;
    Contract contratoFilho = new ContractRepository().obterPor(contratoFilhoId);
    Account conta = linhaCotacao.SBQQ__Quote__r.SBQQ__Account__r;
    List<SBQQ__QuoteLine__c> linhas = new List<SBQQ__QuoteLine__c> { linhaCotacao };

    GerarParcelaSAPUseCase useCase = new GerarParcelaSAPUseCase(conta, linhas, contratoFilho, log, token);
    useCase.evitarSaveDoLog();
    useCase.iniciar();

    System.debug('DocEntry gerado --> ' + linhaCotacao.DocEntry__c);
    System.debug('DocNum gerado --> ' + linhaCotacao.DocNum__c);
    System.debug('TransNum gerado --> ' + linhaCotacao.TransNum__c);

    if (String.isNotEmpty(linhaCotacao.DocEntry__c)) {
        System.debug('Entrou no update...');
        
        SBQQ__QuoteLine__c linhaUpdate = new SBQQ__QuoteLine__c(
            Id = linhaCotacao.Id,
            DocEntry__c = linhaCotacao.DocEntry__c,
            DocNum__c = linhaCotacao.DocNum__c,
            TransNum__c = linhaCotacao.TransNum__c
        );
        update linhaUpdate;
    }
} catch (Exception ex) {
    log.excecaoSemSalvar(ex);
} finally {
    log.setContaId(linhaCotacao.SBQQ__Quote__r.SBQQ__Account__c);
    log.salvar();
}

public static SBQQ__QuoteLine__c obterPorQuoteLineId(Id quoteLineId) {
    return [SELECT  Id,
                    SBQQ__Quote__c,
                    SBQQ__Quote__r.Cliente_deseja_ser_fidelizado__c,
                    SBQQ__Quote__r.SBQQ__Account__r.Id_Assinatura_Vindi__c,
                    SBQQ__Quote__r.SBQQ__Account__r.Id_SAP__c,
                    SBQQ__Quote__r.SBQQ__Account__r.Id_SAP_txt__c,
                    SBQQ__Quote__r.SBQQ__Account__c,
                    SBQQ__Quote__r.SBQQ__Opportunity2__r.Tipo_da_Oportunidade__c,
                    SBQQ__Quote__r.Recorrencia__c,
                    SBQQ__Quote__r.Parcelamento__c,
                    SBQQ__Quote__r.SBQQ__Type__c,                    
                    SBQQ__Product__r.ProductCode,
                    SBQQ__Product__r.IdVindi__c,
                    SBQQ__Product__r.SBQQ__SubscriptionType__c,
                    SBQQ__Product__r.Control_Account__c,
                    SBQQ__Product__r.Categoria_SAP__c,  
                    SBQQ__Product__r.IdSAP__c,                  
                    SBQQ__ListTotal__c,
                    SBQQ__ListPrice__c,
                    SBQQ__Quantity__c,
                    SBQQ__NetTotal__c,
                    SBQQ__NetPrice__c,
                    Valor_Mensal__c,
                    DocEntry__c,
                    DocNum__c,
                    TransNum__c,
                    SBQQ__DefaultSubscriptionTerm__c,
                    IdVindiItemAssinatura__c,
                    CiclosDePagamento__c,
                    SBQQ__Number__c
    FROM SBQQ__QuoteLine__c
    WHERE Id =: quoteLineId];
}