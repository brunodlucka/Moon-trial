/**
 * @Author: Gabriel Oliveira
 * @Descrição: Repositorio do objeto SBQQ__Subscription__c
 * @Data: 06/12/2021
 */

public class SubscriptionRepository extends AbstractRepository {

    public List<SBQQ__Subscription__c> obterPorId(Set<Id> subscriptionIds) {
        return [SELECT
                    Id,
                    Id_Multa_Vindi__c,
                    DiariasNaoUtilizadas__c,
                    Name,
                    UnitPrice_SAP__c,
                    SBQQ__ProductName__c,
                    SBQQ__QuoteLine__r.SBQQ__Quantity__c,
                    DiariasUtilizadas__c,
                    Dias_Prorrogados__c,
                    SBQQ__StartDate__c,
                    SBQQ__EndDate__c,
                    SBQQ__Contract__c,
                    SBQQ__QuoteLine__c,
                    SBQQ__OriginalQuoteLine__c,
                    Valor_do_desconto_por_diaria__c,
                    SBQQ__QuoteLine__r.SBQQ__ListPrice__c,
                    Status__c,
                    SBQQ__Product__r.IdVindi__c,
                    SBQQ__Product__r.Name,
                    SBQQ__Product__r.Control_Account__c,
                    SBQQ__Product__r.IdSAP__c,
                    SBQQ__Product__r.Valor_Maximo__c,
                    SBQQ__Account__c,
                    SBQQ__Account__r.Name,
                    SBQQ__Account__r.Email__c,
                    SBQQ__Account__r.Id_Assinatura_Vindi__c,
                    SBQQ__Account__r.Id_Vindi__c,
                    SBQQ__Account__r.Id_SAP__c,
                    SBQQ__ProductSubscriptionType__c ,
                    SBQQ__Contract__r.Id,
                    SBQQ__Contract__r.ContractNumber,
                    SBQQ__Contract__r.ID_Assinatura_SAP__c,
                    // SBQQ__Contract__r.Congelamento_realizado__c,
                    SBQQ__Contract__r.EndDate,
                    SBQQ__Contract__r.Meses_de_congelamento__c,
                    SBQQ__Contract__r.Data_inicio_congelamento__c,
                    SBQQ__SubscriptionType__c,
                    SBQQ__RenewalQuantity__c,
                    SBQQ__SubscriptionEndDate__c,
                    SBQQ__SubscriptionStartDate__c,
                    SBQQ__Quantity__c,
                    SBQQ__ListPrice__c,
                    SBQQ__NetPrice__c,
                    SBQQ__Discount__c,
                    Valor_Total_Liquido_da_Assinatura__c,
                    Valor_Total_Bruto_da_Assinatura__c,
                    Valor_Mensal_da_Assinatura__c,
                    Multa__c,
                    SBQQ__QuoteLine__r.IdVindiItemAssinatura__c,
                    SBQQ__OriginalQuoteLine__r.IdVindiItemAssinatura__c,
                    SBQQ__QuoteLine__r.SBQQ__DefaultSubscriptionTerm__c,
                    SBQQ__QuoteLine__r.SBQQ__PricebookEntryId__c,
                    SBQQ__QuoteLine__r.Id,
                    SBQQ__ProductId__c,
                    SBQQ__Product__r.Categoria_SAP__c,
                    SBQQ__Product__c,
                    SBQQ__QuoteLine__r.SBQQ__TotalDiscountAmount__c,
                    SBQQ__QuoteLine__r.SBQQ__Quote__c,
                    SBQQ__QuoteLine__r.IdVindiItemAssinaturaDesconto__c,
                	SBQQ__OriginalQuoteLine__r.DocEntry__c,
                	SBQQ__OriginalQuoteLine__r.TransNum__c,
                    CreatedDate,
                    SBQQ__OriginalQuoteLine__r.Ciclos_criados_Vindi__c,
                    SBQQ__OriginalQuoteLine__r.Ciclos_passado_Legado__c,
                    SBQQ__OriginalQuoteLine__r.Ciclos_totais_Legado__c
                FROM SBQQ__Subscription__c WHERE Id IN: subscriptionIds
                ORDER BY SBQQ__Product__r.Valor_Maximo__c];
    }

    public SBQQ__Subscription__c obterPorId(String subscriptionId) {
       List<SBQQ__Subscription__c> subs = obterPorId(new Set<Id>{subscriptionId});
       return subs == null ? null : subs.get(0);
    }

    public List<SBQQ__Subscription__c> obterPorId(List<Id> subscriptionIds) {
        return obterPorId(new Set<Id>(subscriptionIds));
    }

    public List<SBQQ__Subscription__c> obterPor(List<Id> accountIds) {
        return [SELECT
                    Id,
                    Id_Multa_Vindi__c,
                    DiariasNaoUtilizadas__c,
                    Name,
                    DiariasUtilizadas__c,
                    Dias_Prorrogados__c,
                    SBQQ__StartDate__c,
                    SBQQ__EndDate__c,
                    SBQQ__Contract__c,
                    SBQQ__QuoteLine__c,
                    Valor_do_desconto_por_diaria__c,
                    Status__c,
                    SBQQ__Product__c,
                    SBQQ__ProductId__c,
                	SBQQ__ProductName__c,
                    SBQQ__Product__r.IdVindi__c,
                    SBQQ__Product__r.Name,
                    SBQQ__Product__r.Control_Account__c,
                    SBQQ__Product__r.IdSAP__c,
                    SBQQ__Product__r.Valor_Maximo__c,
                    SBQQ__Account__c,
                    SBQQ__Account__r.Name,
                    SBQQ__Account__r.Email__c,
                    SBQQ__Account__r.Id_Assinatura_Vindi__c,
                    SBQQ__Account__r.Id_Vindi__c,
                    SBQQ__Account__r.Id_SAP__c,
                    SBQQ__ProductSubscriptionType__c ,
                    SBQQ__Contract__r.Id,
                    SBQQ__Contract__r.ContractNumber,
                    SBQQ__Contract__r.ID_Assinatura_SAP__c,
                    SBQQ__SubscriptionType__c,
                    SBQQ__RenewalQuantity__c,
                    SBQQ__SubscriptionEndDate__c,
                    SBQQ__SubscriptionStartDate__c,
                    SBQQ__Quantity__c,
                    SBQQ__ListPrice__c,
                    SBQQ__NetPrice__c,
                    Valor_Total_Liquido_da_Assinatura__c,
                    Valor_Total_Bruto_da_Assinatura__c,
                    Valor_Mensal_da_Assinatura__c,
                    Multa__c,
                    SBQQ__QuoteLine__r.IdVindiItemAssinatura__c,
                    SBQQ__QuoteLine__r.SBQQ__DefaultSubscriptionTerm__c,
                    SBQQ__QuoteLine__r.SBQQ__PricebookEntryId__c,
                    SBQQ__QuoteLine__r.Id,
                    SBQQ__QuoteLine__r.SBQQ__TotalDiscountAmount__c,
                    SBQQ__QuoteLine__r.SBQQ__Quote__c,
                    SBQQ__QuoteLine__r.SBQQ__Quote__r.SBQQ__Type__c,
                    SBQQ__QuoteLine__r.IdVindiItemAssinaturaDesconto__c,
                    SBQQ__OriginalQuoteLine__r.Ciclos_totais_Legado__c,
                    CreatedDate
                FROM SBQQ__Subscription__c WHERE SBQQ__Account__c IN: accountIds
                AND Status__c =: SubscriptionPickListsValues.ATIVO];
    }

    public List<SBQQ__Subscription__c> obterAssinaturasParaCancelamentoPor(List<Id> accountIds) {
        return [SELECT
                    Id,
                    Id_Multa_Vindi__c,
                    DiariasNaoUtilizadas__c,
                    Name,
                    DiariasUtilizadas__c,
                    Dias_Prorrogados__c,
                    SBQQ__StartDate__c,
                    SBQQ__EndDate__c,
                    SBQQ__Contract__c,
                    SBQQ__QuoteLine__c,
                    Valor_do_desconto_por_diaria__c,
                    Status__c,
                    SBQQ__Product__c,
                    SBQQ__ProductId__c,
                	SBQQ__ProductName__c,
                    SBQQ__Product__r.IdVindi__c,
                    SBQQ__Product__r.Name,
                    SBQQ__Product__r.Control_Account__c,
                    SBQQ__Product__r.IdSAP__c,
                    SBQQ__Product__r.Valor_Maximo__c,
                    SBQQ__Account__c,
                    SBQQ__Account__r.Name,
                    SBQQ__Account__r.Email__c,
                    SBQQ__Account__r.Id_Assinatura_Vindi__c,
                    SBQQ__Account__r.Id_Vindi__c,
                    SBQQ__Account__r.Id_SAP__c,
                    SBQQ__ProductSubscriptionType__c ,
                    SBQQ__Contract__r.Id,
                    SBQQ__Contract__r.ContractNumber,
                    SBQQ__Contract__r.ID_Assinatura_SAP__c,
                    SBQQ__SubscriptionType__c,
                    SBQQ__RenewalQuantity__c,
                    SBQQ__SubscriptionEndDate__c,
                    SBQQ__SubscriptionStartDate__c,
                    SBQQ__Quantity__c,
                    SBQQ__ListPrice__c,
                    SBQQ__NetPrice__c,
                    Valor_Total_Liquido_da_Assinatura__c,
                    Valor_Total_Bruto_da_Assinatura__c,
                    Valor_Mensal_da_Assinatura__c,
                    Multa__c,
                    SBQQ__QuoteLine__r.IdVindiItemAssinatura__c,
                    SBQQ__QuoteLine__r.SBQQ__DefaultSubscriptionTerm__c,
                    SBQQ__QuoteLine__r.SBQQ__PricebookEntryId__c,
                    SBQQ__QuoteLine__r.Id,
                    SBQQ__QuoteLine__r.SBQQ__TotalDiscountAmount__c,
                    SBQQ__QuoteLine__r.SBQQ__Quote__c,
                    SBQQ__QuoteLine__r.SBQQ__Quote__r.SBQQ__Type__c,
                    SBQQ__QuoteLine__r.IdVindiItemAssinaturaDesconto__c,
                    SBQQ__OriginalQuoteLine__r.Ciclos_totais_Legado__c,
                    SBQQ__OriginalQuoteLine__r.IdVindiItemAssinatura__c,
                    CreatedDate
                FROM SBQQ__Subscription__c WHERE SBQQ__Account__c IN: accountIds
                AND Status__c =: SubscriptionPickListsValues.ATIVO
                AND SBQQ__EndDate__c >= TODAY];
    }

    public List<SBQQ__Subscription__c> obterPorAccountId(String accountId) {
        return [SELECT
                    Name,
                    Status__c,
                    SBQQ__ProductName__c,
                    SBQQ__Product__r.Name,
                    SBQQ__Product__r.ProductCode,
                    // US 2392210 - Benedito Reis Junior - 10/08/2022 
                    SBQQ__StartDate__c,
                    SBQQ__EndDate__c,
                    SBQQ__Product__r.Pontos_Omnibees__c,
                    (
                        SELECT Id,
                        Data_Validade_Inicio__c,
                        Data_Validade_Fim__c
                        FROM SBQQ__CoveredAssets__r
                        WHERE Status =: AssetPickListsValues.DISPONIVEL
                    )
                    // Fim - US 2392210 - Benedito Reis Junior - 10/08/2022 
                FROM SBQQ__Subscription__c WHERE SBQQ__Account__c =: accountId
                AND Status__c =: SubscriptionPickListsValues.ATIVO];
    }

    public List<SBQQ__Subscription__c> obterPorAccountIdECheckin(String accountId, Date checkin) {
        return [SELECT
                    Name,
                    Status__c,
                    SBQQ__ProductName__c,
                    SBQQ__Product__r.Name,
                    SBQQ__Product__r.ProductCode,
                    SBQQ__StartDate__c,
                    SBQQ__EndDate__c,
                    SBQQ__Product__r.Pontos_Omnibees__c,
                    (
                        SELECT Id,
                        Data_Validade_Inicio__c,
                        Data_Validade_Fim__c,
                        Data_de_validade_projetada__c
                        FROM SBQQ__CoveredAssets__r
                        WHERE Status =: AssetPickListsValues.DISPONIVEL
                        AND Data_de_validade_projetada__c >= :checkin
                        ORDER BY Data_de_validade_projetada__c DESC

                    ) 
                FROM SBQQ__Subscription__c WHERE SBQQ__Account__c =: accountId
                AND Status__c =: SubscriptionPickListsValues.ATIVO];
    }

    public List<SBQQ__Subscription__c> obterPor(String accountId) {
       return obterPor(new List<Id>{accountId});
    }

    public List<SBQQ__Subscription__c> obterDoContratoFilho(String contractId) {
        List<SBQQ__Subscription__c> assinaturas = [SELECT
                                                        Id,
                                                        Name,
                                                        DiariasNaoUtilizadas__c,
                                                        DiariasUtilizadas__c,
                                                        Dias_Prorrogados__c,
                                                        SBQQ__StartDate__c,
                                                        SBQQ__EndDate__c,
                                                        SBQQ__Contract__c,
                                                        SBQQ__QuoteLine__c,
                                                        Valor_do_desconto_por_diaria__c,
                                                        Status__c,
                                                        SBQQ__Product__r.IdVindi__c,
                                                        SBQQ__Product__r.IdSAP__c,
                                                        SBQQ__Account__r.Id_Assinatura_Vindi__c,
                                                        SBQQ__ProductSubscriptionType__c ,
                                                        SBQQ__SubscriptionType__c,
                                                        SBQQ__RenewalQuantity__c,
                                                        SBQQ__SubscriptionEndDate__c,
                                                        SBQQ__SubscriptionStartDate__c,
                                                        SBQQ__Account__c,
                                                        SBQQ__Quantity__c,
                                                        SBQQ__ListPrice__c,
                                                        SBQQ__NetPrice__c,
                                                        Valor_Total_Liquido_da_Assinatura__c,
                                                        Valor_Total_Bruto_da_Assinatura__c,
                                                        Valor_Mensal_da_Assinatura__c,
                                                        Multa__c,
                                                        SBQQ__QuoteLine__r.IdVindiItemAssinatura__c,
                                                        SBQQ__QuoteLine__r.SBQQ__DefaultSubscriptionTerm__c,
                                                        SBQQ__QuoteLine__r.SBQQ__PricebookEntryId__c,
                                                        SBQQ__QuoteLine__r.Id,
                                                        SBQQ__ProductId__c,
                                                        SBQQ__Product__c,
                                                        SBQQ__QuoteLine__r.SBQQ__TotalDiscountAmount__c,
                                                        SBQQ__QuoteLine__r.SBQQ__Quote__c,
                                                        SBQQ__QuoteLine__r.IdVindiItemAssinaturaDesconto__c,
                                                        CreatedDate
                                                FROM SBQQ__Subscription__c 
                                                WHERE SBQQ__Contract__c =: contractId
                                                AND Status__c =: SubscriptionPickListsValues.ATIVO];
        return assinaturas;
    }

    public SBQQ__Subscription__c obterAssinaturaRecentePor(String accountId) {
        List<SBQQ__Subscription__c> assinaturas = [ 
            SELECT 
            Id, 
            Name, 
            SBQQ__EndDate__c,
            SBQQ__QuoteLine__c, 
            Status__c, 
            SBQQ__QuoteLine__r.IdVindiItemAssinatura__c 
            FROM SBQQ__Subscription__c
            WHERE SBQQ__Account__c =: accountId
            AND Status__c =: SubscriptionPickListsValues.ATIVO
            ORDER BY SBQQ__EndDate__c DESC];
        return assinaturas.size() > 0 ? assinaturas.get(0) : null;
    }

    public List<SBQQ__Subscription__History> obterHistoricoDa(String assinaturaId) {
        return [SELECT 
                    Id,
                    ParentId,
                    NewValue,
                    Field
                FROM SBQQ__Subscription__History 
                WHERE Field =: 'Identificador_Multa__c'
                AND ParentId =: assinaturaId];
    }

    public SBQQ__Subscription__c obterPorCotacao(Id quoteId) {
        return [SELECT
                    Id,
                    Id_Multa_Vindi__c,
                    DiariasNaoUtilizadas__c,
                    Name,
                    DiariasUtilizadas__c,
                    Dias_Prorrogados__c,
                    SBQQ__StartDate__c,
                    SBQQ__EndDate__c,
                    SBQQ__Contract__c,
                    SBQQ__QuoteLine__c,
                    Valor_do_desconto_por_diaria__c,
                    Status__c,
                    SBQQ__Product__r.IdVindi__c,
                    SBQQ__Product__r.Name,
                	SBQQ__ProductName__c,
                    SBQQ__Product__r.Control_Account__c,
                    SBQQ__Product__r.IdSAP__c,
                    SBQQ__Product__r.Valor_Maximo__c,
                    SBQQ__Account__r.Id_Assinatura_Vindi__c,
                    SBQQ__Account__r.Id_Vindi__c,
                    SBQQ__Account__r.Id_SAP__c,
                    SBQQ__ProductSubscriptionType__c ,
                    SBQQ__Contract__r.Id,
                    SBQQ__Contract__r.ContractNumber,
                    SBQQ__Contract__r.ID_Assinatura_SAP__c,
                    SBQQ__SubscriptionType__c,
                    SBQQ__RenewalQuantity__c,
                    SBQQ__SubscriptionEndDate__c,
                    SBQQ__SubscriptionStartDate__c,
                    SBQQ__Account__c,
                    SBQQ__Quantity__c,
                    SBQQ__ListPrice__c,
                    SBQQ__NetPrice__c,
                    Valor_Total_Liquido_da_Assinatura__c,
                    Valor_Total_Bruto_da_Assinatura__c,
                    Valor_Mensal_da_Assinatura__c,
                    Multa__c,
                    SBQQ__QuoteLine__r.IdVindiItemAssinatura__c,
                    SBQQ__QuoteLine__r.SBQQ__DefaultSubscriptionTerm__c,
                    SBQQ__QuoteLine__r.SBQQ__PricebookEntryId__c,
                    SBQQ__QuoteLine__r.Id,
                    SBQQ__ProductId__c,
                    SBQQ__Product__c,
                    SBQQ__Product__r.Categoria_SAP__c,
                    SBQQ__QuoteLine__r.SBQQ__TotalDiscountAmount__c,
                    SBQQ__QuoteLine__r.SBQQ__Quote__c,
                    SBQQ__QuoteLine__r.SBQQ__Quote__r.SBQQ__Type__c,
                    SBQQ__QuoteLine__r.IdVindiItemAssinaturaDesconto__c,
                    CreatedDate
                FROM SBQQ__Subscription__c WHERE SBQQ__QuoteLine__r.SBQQ__Quote__c  =: quoteId
                AND Status__c =: SubscriptionPickListsValues.ATIVO];
    }

    public List<SBQQ__Subscription__c> obterAssinaturasParaProcessoDeRetencao(Id contaId) {
        return [SELECT 
                    Id, 
                    SBQQ__Contract__c,
                    SBQQ__Contract__r.EndDate, 
                    Data_Inicio_Prorrogacao__c,
                    SBQQ__Contract__r.Status 
                FROM SBQQ__Subscription__c 
                WHERE Data_Inicio_Prorrogacao__c = null
                AND SBQQ__Account__c =: contaId 
                AND SBQQ__Contract__r.Status =: ContratoFilhoPickListsValues.ATIVO 
                AND SBQQ__Contract__r.EndDate >=: Date.Today()];
    }

    public List<SBQQ__Subscription__c> obterPorProductItem(List<String> productItemIds){
        return [SELECT 
                    id,
                	Name,
					SBQQ__ProductName__c,
                	SBQQ__Quantity__c,
                    SBQQ__QuoteLine__r.IdVindiItemAssinatura__c,
                    Valor_Mensal_da_Assinatura__c,
                    SBQQ__EndDate__c,
                    SBQQ__StartDate__c
                FROM SBQQ__Subscription__c 
                WHERE SBQQ__QuoteLine__r.IdVindiItemAssinatura__c IN: productItemIds
                AND Status__c =: SubscriptionPickListsValues.ATIVO];
    }

    public List<SBQQ__Subscription__c> obterPorLinhasDeCotacao(Set<Id> linhasDeCotacaoIds) {
        return [SELECT Id,
                        Name,
                        SBQQ__Account__c,
                        SBQQ__QuoteLine__r.SBQQ__Quote__c,
                        SBQQ__QuoteLine__r.SBQQ__Quote__r.SBQQ__Account__c
                FROM SBQQ__Subscription__c
                WHERE SBQQ__QuoteLine__c IN: linhasDeCotacaoIds
                AND Status__c =: SubscriptionPickListsValues.ATIVO];
    }

    public List<SBQQ__Subscription__c> obterPorIdEVindiItemNulo(Set<Id> subscriptionIds) {
        return [SELECT
                    Id,
                    Id_Multa_Vindi__c,
                    DiariasNaoUtilizadas__c,
                    Name,
                    UnitPrice_SAP__c,
                    SBQQ__ProductName__c,
                    SBQQ__QuoteLine__r.SBQQ__Quantity__c,
                    DiariasUtilizadas__c,
                    Dias_Prorrogados__c,
                    SBQQ__StartDate__c,
                    SBQQ__EndDate__c,
                    SBQQ__Contract__c,
                    SBQQ__QuoteLine__c,
                    SBQQ__OriginalQuoteLine__c,
                    Valor_do_desconto_por_diaria__c,
                    SBQQ__QuoteLine__r.SBQQ__ListPrice__c,
                    Status__c,
                    SBQQ__Product__r.IdVindi__c,
                    SBQQ__Product__r.Name,
                    SBQQ__Product__r.Control_Account__c,
                    SBQQ__Product__r.IdSAP__c,
                    SBQQ__Product__r.Valor_Maximo__c,
                    SBQQ__Account__c,
                    SBQQ__Account__r.Name,
                    SBQQ__Account__r.Email__c,
                    SBQQ__Account__r.Id_Assinatura_Vindi__c,
                    SBQQ__Account__r.Id_Vindi__c,
                    SBQQ__Account__r.Id_SAP__c,
                    SBQQ__ProductSubscriptionType__c ,
                    SBQQ__Contract__r.Id,
                    SBQQ__Contract__r.ContractNumber,
                    SBQQ__Contract__r.ID_Assinatura_SAP__c,
                    // SBQQ__Contract__r.Congelamento_realizado__c,
                    SBQQ__Contract__r.EndDate,
                    SBQQ__Contract__r.Meses_de_congelamento__c,
                    SBQQ__Contract__r.Data_inicio_congelamento__c,
                    SBQQ__SubscriptionType__c,
                    SBQQ__RenewalQuantity__c,
                    SBQQ__SubscriptionEndDate__c,
                    SBQQ__SubscriptionStartDate__c,
                    SBQQ__Quantity__c,
                    SBQQ__ListPrice__c,
                    SBQQ__NetPrice__c,
                    SBQQ__Discount__c,
                    Valor_Total_Liquido_da_Assinatura__c,
                    Valor_Total_Bruto_da_Assinatura__c,
                    Valor_Mensal_da_Assinatura__c,
                    Multa__c,
                    SBQQ__QuoteLine__r.IdVindiItemAssinatura__c,
                    SBQQ__OriginalQuoteLine__r.IdVindiItemAssinatura__c,
                    SBQQ__QuoteLine__r.SBQQ__DefaultSubscriptionTerm__c,
                    SBQQ__QuoteLine__r.SBQQ__PricebookEntryId__c,
                    SBQQ__QuoteLine__r.Id,
                    SBQQ__ProductId__c,
                    SBQQ__Product__r.Categoria_SAP__c,
                    SBQQ__Product__c,
                    SBQQ__QuoteLine__r.SBQQ__TotalDiscountAmount__c,
                    SBQQ__QuoteLine__r.SBQQ__Quote__c,
                    SBQQ__QuoteLine__r.IdVindiItemAssinaturaDesconto__c,
                	SBQQ__OriginalQuoteLine__r.DocEntry__c,
                	SBQQ__OriginalQuoteLine__r.TransNum__c,
                    CreatedDate,
                    SBQQ__OriginalQuoteLine__r.Ciclos_criados_Vindi__c,
                    SBQQ__OriginalQuoteLine__r.Ciclos_passado_Legado__c,
                    SBQQ__OriginalQuoteLine__r.Ciclos_totais_Legado__c
                FROM SBQQ__Subscription__c WHERE SBQQ__QuoteLine__r.IdVindiItemAssinatura__c = null 
                and Id IN: subscriptionIds
                ORDER BY SBQQ__Product__r.Valor_Maximo__c];
    }
}