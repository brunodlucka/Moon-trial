/**
 * @Author: John Lima
 * @Descrição: Repositorio do objeto QuoteLine CPQ
 * @Data: 14/09/2021
 */
public class QuoteLineRepository extends AbstractRepository {

    public List<SBQQ__QuoteLine__c> obterPorCotacao(List<String> quoteIds) {
        return [SELECT  Id,
                        SBQQ__Quote__c,
                        SBQQ__Quote__r.Cliente_deseja_ser_fidelizado__c,
                        SBQQ__Quote__r.SBQQ__Account__r.Id_Assinatura_Vindi__c,
                        SBQQ__Quote__r.SBQQ__Account__r.Id_SAP__c,
                        SBQQ__Quote__r.SBQQ__Account__r.Id_SAP_txt__c,
                        SBQQ__Quote__r.SBQQ__Account__c,
                        SBQQ__Product__r.ProductCode,
                        SBQQ__ListTotal__c,
                        SBQQ__ProductSubscriptionType__c,
                        SBQQ__SubscriptionType__c,
                        SBQQ__TotalDiscountAmount__c,
                        SBQQ__TotalDiscountRate__c,
                        SBQQ__ProductName__c,
                        SBQQ__ListPrice__c, //preco sem desconto unitario
                        SBQQ__ProductCode__c,
                        SBQQ__Quantity__c,
                        SBQQ__NetTotal__c,
                        SBQQ__NetPrice__c, //preco com desconto
                        SBQQ__AdditionalDiscountAmount__c,
                        Valor_Mensal__c,
                        DocEntry__c,
                        DocEntry_Parcela_Unica_Diaria_Utilizada__c,
                    	TransNum_Parcela_Unica_Diaria_Utilizada__c,
                        DocNum__c,
                        TransNum__c,
                        SBQQ__Discount__c,
                        SBQQ__AdditionalDiscount__c,
                        SBQQ__Product__r.IdVindi__c,
                		SBQQ__Product__r.SBQQ__SubscriptionType__c,
                		SBQQ__Product__r.Control_Account__c,
                		SBQQ__Product__r.Categoria_SAP__c,
                        IdVindiItemAssinaturaDesconto__c,
                        SBQQ__Product__r.IdSAP__c,
                        SBQQ__DefaultSubscriptionTerm__c,
                        SBQQ__EffectiveQuantity__c,
                        IdVindiItemAssinatura__c,
                        SBQQ__Quote__r.SBQQ__Opportunity2__r.Tipo_da_Oportunidade__c,
                        SBQQ__Quote__r.Recorrencia__c,
                        SBQQ__Quote__r.Parcelamento__c,
                        SBQQ__Quote__r.SBQQ__Type__c,
                        SBQQ__Quote__r.CotacaoFutura__c,
                        CiclosDePagamento__c,
                        SBQQ__Number__c,
                        SBQQ__Product__r.Name,
                        SBQQ__Quote__r.SBQQ__TotalCustomerDiscountAmount__c
        FROM SBQQ__QuoteLine__c
        WHERE SBQQ__Quote__c IN: quoteIds];
    }
    
    public SBQQ__QuoteLine__c obterPorId(Id quoteLineId) {
        List<SBQQ__QuoteLine__c> linhasCotacao = [SELECT Id,
                                                Name,
                                                SBQQ__Quote__c,
                                                SBQQ__Quote__r.Cliente_deseja_ser_fidelizado__c,
                                                SBQQ__TotalDiscountAmount__c,
                                                SBQQ__ProductName__c,
                                                SBQQ__Product__c,
                                                SBQQ__ListPrice__c,
                                                SBQQ__ProductCode__c,
                                                SBQQ__Quantity__c,
                                                SBQQ__ListTotal__c,
                                                SBQQ__NetTotal__c,
                                                SBQQ__NetPrice__c,
                                                SBQQ__AdditionalDiscountAmount__c,
                                                Valor_Mensal__c,
                                                SBQQ__Quote__r.SBQQ__Account__c,
                                                SBQQ__Discount__c,
                                                SBQQ__AdditionalDiscount__c,
                                                SBQQ__Product__r.IdVindi__c,
                                                SBQQ__Product__r.Categoria_SAP__c,
                                                SBQQ__Product__r.Control_Account__c,
                                                IdVindiItemAssinaturaDesconto__c,
                                                SBQQ__DefaultSubscriptionTerm__c,
                                                SBQQ__EffectiveQuantity__c,
                                                IdVindiItemAssinatura__c,
                                                DocEntry__c,
                                                DocEntry_Parcela_Unica_Diaria_Utilizada__c,
                                                TransNum_Parcela_Unica_Diaria_Utilizada__c,
                                                DocNum__c,
                                                TransNum__c,
                                                SBQQ__PricebookEntryId__c,
                                                SBQQ__Quote__r.SBQQ__Opportunity2__r.Tipo_da_Oportunidade__c,
                                                SBQQ__Quote__r.SBQQ__Type__c,
                                                CiclosDePagamento__c,
                                                SBQQ__Quote__r.Recorrencia__c
        FROM SBQQ__QuoteLine__c
        WHERE Id =: quoteLineId];

        if (linhasCotacao.size() > 0) {
            return linhasCotacao[0];
        }
        return null;
    }

    public SBQQ__QuoteLine__c obterPor(Id quoteId, String productCode) {
        List<SBQQ__QuoteLine__c> linhasCotacao = [SELECT Id,
                                                        SBQQ__Quote__c,
                                                        SBQQ__Quote__r.Cliente_deseja_ser_fidelizado__c,
                                                        SBQQ__TotalDiscountAmount__c,
                                                        SBQQ__ProductName__c,
                                                        SBQQ__ListPrice__c,
                                                        SBQQ__ProductCode__c,
                                                        SBQQ__Quantity__c,
                                                        SBQQ__NetTotal__c,
                                                        SBQQ__NetPrice__c,
                                                        SBQQ__AdditionalDiscountAmount__c,
                                                        Valor_Mensal__c,
                                                        SBQQ__Discount__c,
                                                        SBQQ__AdditionalDiscount__c,
                                                        SBQQ__Product__r.IdVindi__c,
                                                        IdVindiItemAssinaturaDesconto__c,
                                                        SBQQ__DefaultSubscriptionTerm__c,
                                                        SBQQ__EffectiveQuantity__c,
                                                        IdVindiItemAssinatura__c,
                                                        SBQQ__PricebookEntryId__c,
                                                        DocEntry_Parcela_Unica_Diaria_Utilizada__c,
                                                        TransNum_Parcela_Unica_Diaria_Utilizada__c
                                                    FROM SBQQ__QuoteLine__c
                                                    WHERE SBQQ__Quote__c =: quoteId 
                                                    AND SBQQ__ProductCode__c =: productCode];

        if (linhasCotacao.size() > 0) {
            return linhasCotacao[0];
        }
        return null;
    }

    public List<SBQQ__QuoteLine__c> obterPorIds(Set<Id> quoteLineIds) {
        return [SELECT Id,
                    SBQQ__Quote__c,
                    SBQQ__Quote__r.AssinaturaDeOrigem__c,
                    SBQQ__Quote__r.AssinaturaDeOrigem__r.SBQQ__ListPrice__c,
                    SBQQ__Quote__r.AssinaturaDeOrigem__r.SBQQ__NetPrice__c,
                    SBQQ__Quote__r.AssinaturaDeOrigem__r.SBQQ__StartDate__c,
                    SBQQ__Quote__r.AssinaturaDeOrigem__r.SBQQ__EndDate__c,
                    SBQQ__Quote__r.CotacaoFutura__c,
                    SBQQ__Quote__r.Cliente_deseja_ser_fidelizado__c,
                    SBQQ__TotalDiscountAmount__c,
                    SBQQ__ProductName__c,
                    SBQQ__ListPrice__c,
                    SBQQ__ProductCode__c,
                    SBQQ__Quantity__c,
                    SBQQ__NetTotal__c,
                    SBQQ__NetPrice__c,
                    SBQQ__AdditionalDiscountAmount__c,
                    Valor_Mensal__c,
                    SBQQ__Quote__r.SBQQ__Account__c,
                    SBQQ__Discount__c,
                    SBQQ__AdditionalDiscount__c,
                    SBQQ__Product__r.IdVindi__c,
                    SBQQ__Product__r.Categoria_SAP__c,
                    SBQQ__Product__r.Control_Account__c,
                    IdVindiItemAssinaturaDesconto__c,
                    SBQQ__DefaultSubscriptionTerm__c,
                    SBQQ__EffectiveQuantity__c,
                    IdVindiItemAssinatura__c,
                    DocEntry__c,
                    DocEntry_Parcela_Unica_Diaria_Utilizada__c,
                    TransNum_Parcela_Unica_Diaria_Utilizada__c,
                    DocNum__c,
                    TransNum__c,
                    SBQQ__PricebookEntryId__c,
                    AssinaturaDeOrigem__c,
                    AssinaturaDeOrigem__r.SBQQ__ListPrice__c,
                    AssinaturaDeOrigem__r.SBQQ__NetPrice__c,
                    AssinaturaDeOrigem__r.SBQQ__StartDate__c,
                    AssinaturaDeOrigem__r.SBQQ__EndDate__c
            FROM SBQQ__QuoteLine__c
            WHERE Id IN: quoteLineIds];
    }

    public List<SBQQ__QuoteLine__c> obterPorIdVindiDaConta(String vindiId) {
        return [SELECT Id,
                       IdVindiItemAssinatura__c,
                       DocEntry__c,  
                       SBQQ__Quote__r.SBQQ__Account__r.Id_SAP_txt__c, 
                       SBQQ__Quote__r.SBQQ__Account__r.Id_SAP__c, 
                       SBQQ__Quote__r.SBQQ__Account__r.Id_Vindi__c, 
                       SBQQ__Quote__r.SBQQ__Account__r.Numero_do_Documento_1__c,
                       (SELECT ID, Name FROM SBQQ__Subscriptions__r)
            FROM SBQQ__QuoteLine__c
            WHERE IdVindiItemAssinatura__c != null AND DocEntry__c != null AND TransNum__c != null AND SBQQ__Quote__r.SBQQ__Account__r.Id_Vindi__c = :vindiId];
    }

    public List<SBQQ__QuoteLine__c> obterPorIdVindiItemAssinatura(Set<String> idVindiItemAssinatura) {

        return [SELECT Id,
                       IdVindiItemAssinatura__c,
                       DocEntry__c,  
                       SBQQ__Quote__r.SBQQ__Account__r.Id_SAP_txt__c, 
                       SBQQ__Quote__r.SBQQ__Account__r.Id_SAP__c
            FROM SBQQ__QuoteLine__c
            WHERE IdVindiItemAssinatura__c IN :idVindiItemAssinatura AND DocEntry__c != null];
<<<<<<< HEAD

=======
    }

    public List<SBQQ__QuoteLine__c> obterQuoteLinesParaPreencherIdDesconto(){
        return [
            SELECT Id,
                   IdVindiItemAssinatura__c,
                   IdVindiItemAssinaturaDesconto__c,
                   SBQQ__Discount__c,
                   CiclosDePagamento__c,
                   SBQQ__Quote__r.SBQQ__Account__r.Id_Assinatura_Vindi__c
            FROM SBQQ__QuoteLine__c
            WHERE IdVindiItemAssinaturaDesconto__c = null
              AND IdVindiItemAssinatura__c != null
              AND SBQQ__Discount__c > 0
              AND (CiclosDePagamento__c = 1 OR  SBQQ__Quote__r.SBQQ__Opportunity2__r.Recorrencia__c LIKE '%anual%')
              AND SBQQ__Quote__r.SBQQ__Account__r.Id_Assinatura_Vindi__c != null
              AND 
              CreatedDate = LAST_N_DAYS:30 
        ];
>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65
    }
}