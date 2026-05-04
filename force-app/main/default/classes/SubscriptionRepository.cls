/**
 * @Author: Gabriel Oliveira
 * @Descrição: Repositorio do objeto SBQQ__Subscription__c
 * @Data: 06/12/2021
 */

public class SubscriptionRepository extends AbstractRepository {
  public List<SBQQ__Subscription__c> obterPorId(Set<Id> subscriptionIds) {
    return [
      SELECT
        Id,
        Id_Multa_Vindi__c,
        AssinaturaFutura__c,
        AssinaturaFutura__r.SBQQ__Contract__c,
        AssinaturaFutura__r.SBQQ__Contract__r.StartDate,
        AssinaturaFutura__r.SBQQ__SubscriptionStartDate__c,
        AssinaturaFutura__r.SBQQ__SubscriptionEndDate__c,
        DiariasNaoUtilizadas__c,
        Name,
        QuoteId__c,
        UnitPrice_SAP__c,
        SBQQ__ProductName__c,
        SBQQ__QuoteLine__r.SBQQ__Quantity__c,
        SBQQ__QuoteLine__r.SBQQ__Quote__r.SBQQ__Type__c,
        SBQQ__QuoteLine__r.SBQQ__Product__r.Control_Account__c,
        SBQQ__QuoteLine__r.SBQQ__Product__r.Categoria_SAP__c,
        SBQQ__QuoteLine__r.SBQQ__Product__r.IdSAP__c,
        SBQQ__QuoteLine__r.SBQQ__ListTotal__c,
        DiariasUtilizadas__c,
        Quant_total_de_prorrogacoes__c,
        Quant_total_de_meses_prorrogados__c,
        Valor_liquido_contabil__c,
        SBQQ__StartDate__c,
        SBQQ__EndDate__c,
        SBQQ__Contract__c,
        SBQQ__QuoteLine__c,
        SBQQ__OriginalQuoteLine__c,
        SBQQ__OriginalQuoteLine__r.SBQQ__RenewedSubscription__r.AssinaturaFutura__c,
        Valor_do_desconto_por_diaria__c,
        SBQQ__QuoteLine__r.SBQQ__ListPrice__c,
        SBQQ__QuoteLine__r.SBQQ__NetPrice__c,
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
        SBQQ__Account__r.Id_SAP_txt__c,
        SBQQ__Account__r.Type,
        SBQQ__ProductSubscriptionType__c,
        SBQQ__Contract__r.Id,
        SBQQ__Contract__r.ContractNumber,
        SBQQ__Contract__r.ID_Assinatura_SAP__c,
        SBQQ__Contract__r.StartDate,
        SBQQ__Contract__r.EndDate,
        SBQQ__Contract__r.Meses_de_congelamento__c,
        SBQQ__Contract__r.Data_inicio_congelamento__c,
        SBQQ__Contract__r.Data_do_ultimo_vencimento__c,
        SBQQ__Contract__r.Status,
        SBQQ__SubscriptionType__c,
        SBQQ__RenewalQuantity__c,
        SBQQ__RenewedDate__c,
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
        SBQQ__QuoteLine__r.CiclosDePagamento__c,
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
        SBQQ__QuoteLine__r.SBQQ__NetTotal__c,
        SBQQ__QuoteLine__r.DocEntry__c,
        SBQQ__QuoteLine__r.DocNum__c,
        SBQQ__QuoteLine__r.TransNum__c,
        SBQQ__QuoteLine__r.Valor_Mensal__c,
        SBQQ__QuoteLine__r.SBQQ__Quote__r.SBQQ__Account__r.Id_Assinatura_Vindi__c,
        SBQQ__QuoteLine__r.SBQQ__Product__r.IdVindi__c,
        SBQQ__QuoteLine__r.SBQQ__Quote__r.SBQQ__Opportunity2__r.Assinatura_para_Antecipacao_de_Renovacao__c,
        SBQQ__OriginalQuoteLine__r.DocEntry__c,
        SBQQ__OriginalQuoteLine__r.TransNum__c,
        SBQQ__OriginalQuoteLine__r.SBQQ__RenewedSubscription__c,
        CreatedDate,
        SBQQ__OriginalQuoteLine__r.Ciclos_criados_Vindi__c,
        SBQQ__OriginalQuoteLine__r.Ciclos_passado_Legado__c,
        SBQQ__OriginalQuoteLine__r.Ciclos_totais_Legado__c,
        SBQQ__OriginalQuoteLine__r.SBQQ__Quantity__c,
        SBQQ__OriginalQuoteLine__r.CiclosDePagamento__c,
        AssinaturaBonificada__c,
        QuoteLineAnterior__r.SBQQ__Quantity__c,
        QuoteLineAnterior__r.Valor_Mensal__c,
        QuoteLineAnterior__r.DocEntry__c,
        QuoteLineAnterior__r.DocNum__c,
        QuoteLineAnterior__r.TransNum__c
      FROM SBQQ__Subscription__c
      WHERE Id IN :subscriptionIds
      ORDER BY SBQQ__Product__r.Valor_Maximo__c
    ];
  }

  public SBQQ__Subscription__c obterPorId(String subscriptionId) {
    List<SBQQ__Subscription__c> subs = obterPorId(
      new Set<Id>{ subscriptionId }
    );
    return subs == null ? null : subs.get(0);
  }

  public List<SBQQ__Subscription__c> obterPorId(List<Id> subscriptionIds) {
    return obterPorId(new Set<Id>(subscriptionIds));
  }

  public List<SBQQ__Subscription__c> obterPor(List<Id> accountIds) {
    return [
      SELECT
        Id,
        Id_Multa_Vindi__c,
        DiariasNaoUtilizadas__c,
        Name,
        DiariasUtilizadas__c,
        Quant_total_de_prorrogacoes__c,
        Quant_total_de_meses_prorrogados__c,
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
        SBQQ__Account__r.Id_SAP_txt__c,
        SBQQ__ProductSubscriptionType__c,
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
        SBQQ__OriginalQuoteLine__r.CiclosDePagamento__c,
        SBQQ__OriginalQuoteLine__r.Ciclos_totais_Legado__c,
        CreatedDate
      FROM SBQQ__Subscription__c
      WHERE
        SBQQ__Account__c IN :accountIds
        AND Status__c = :SubscriptionPickListsValues.ATIVO
    ];
  }

<<<<<<< HEAD
  public List<SBQQ__Subscription__c> obterAssinaturasRenovadasPor(String accountId) {
    return [
      SELECT
        Id,
        Id_Multa_Vindi__c,
        DiariasNaoUtilizadas__c,
        Name,
        DiariasUtilizadas__c,
        Quant_total_de_prorrogacoes__c,
        Quant_total_de_meses_prorrogados__c,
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
        SBQQ__Account__r.Id_SAP_txt__c,
        SBQQ__ProductSubscriptionType__c,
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
        SBQQ__OriginalQuoteLine__r.CiclosDePagamento__c,
        SBQQ__OriginalQuoteLine__r.Ciclos_totais_Legado__c,
        CreatedDate
      FROM SBQQ__Subscription__c
      WHERE
        SBQQ__Account__c = :accountId
        AND Status__c = :SubscriptionPickListsValues.ATIVO
        AND SBQQ__RenewedDate__c <> null
        AND AssinaturaUtilizadaParaAbatimento__c = false
    ];
  }

=======
>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65
  public List<SBQQ__Subscription__c> obterAssinaturasParaCancelamentoPor(
    List<Id> accountIds
  ) {
    return [
      SELECT
        Id,
        Id_Multa_Vindi__c,
        DiariasNaoUtilizadas__c,
        Name,
        DiariasUtilizadas__c,
        Quant_total_de_prorrogacoes__c,
        Quant_total_de_meses_prorrogados__c,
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
        AssinaturaBonificada__c,
        SBQQ__Account__r.Id_SAP_txt__c,
        SBQQ__ProductSubscriptionType__c,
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
      FROM SBQQ__Subscription__c
      WHERE
        SBQQ__Account__c IN :accountIds
        AND Status__c = :SubscriptionPickListsValues.ATIVO
        AND SBQQ__EndDate__c >= TODAY
    ];
  }

  public List<SBQQ__Subscription__c> obterPorAccountId(String accountId) {
    return [
      SELECT
        Name,
        Status__c,
        SBQQ__ProductName__c,
        SBQQ__Product__r.Name,
        SBQQ__Product__r.ProductCode,
        // US 2392210 - Benedito Reis Junior - 10/08/2022
        SBQQ__StartDate__c,
        SBQQ__EndDate__c,
        SBQQ__Product__r.Valor_Maximo__c,
        Vigencia__c,
        (
          SELECT Id, Data_Validade_Inicio__c, Data_Validade_Fim__c
          FROM SBQQ__CoveredAssets__r
          WHERE Status = :AssetPickListsValues.DISPONIVEL
        )
      // Fim - US 2392210 - Benedito Reis Junior - 10/08/2022
      FROM SBQQ__Subscription__c
      WHERE
        SBQQ__Account__c = :accountId
        AND Status__c = :SubscriptionPickListsValues.ATIVO
        AND SBQQ__EndDate__c >= TODAY
    ];
  }

  public List<SBQQ__Subscription__c> obterAssinaturasValidasParaCancelamento(Id accountId) {
    return [
        SELECT
            Id,
            Name,
            SBQQ__Account__c,
            SBQQ__ProductName__c,
            SBQQ__Quantity__c,
            DiariasNaoUtilizadas__c,
            DiariasUtilizadas__c,
            SBQQ__NetPrice__c,
            SBQQ__QuoteLine__r.IdVindiItemAssinatura__c,
            AssinaturaFutura__c,
            Valor_Total_Liquido_da_Assinatura__c,
<<<<<<< HEAD
=======
            AssinaturaBonificada__c,
>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65
            (
                SELECT Id, Data_Validade_Inicio__c, Data_Validade_Fim__c
                FROM SBQQ__CoveredAssets__r
                WHERE Status = :AssetPickListsValues.RESERVADO
            )
        FROM SBQQ__Subscription__c
        WHERE SBQQ__Account__c =: accountId
        AND SBQQ__Quantity__c <> 0
        AND Status__c =: SubscriptionPickListsValues.ATIVO
        AND SBQQ__EndDate__c >= TODAY
        AND SBQQ__RenewedDate__c = null
        ORDER BY Name];
  }

  public List<SBQQ__Subscription__c> obterPorAccountIdCheckinEAtivosReservadosDoResgate(
    String accountId,
    Date checkin,
    String resgateId
  ) {
    return [
      SELECT
        Name,
        Status__c,
        SBQQ__ProductName__c,
        SBQQ__Product__r.Name,
        SBQQ__Product__r.ProductCode,
        SBQQ__StartDate__c,
        SBQQ__EndDate__c,
        SBQQ__Product__r.Valor_Maximo__c,
        Vigencia__c,
        (
          SELECT
            Id,
            Data_Validade_Inicio__c,
            Data_Validade_Fim__c,
            Data_de_validade_projetada__c,
            Status,
            Data_de_Utilizacao__c,
            Resgate__c
          FROM SBQQ__CoveredAssets__r
          WHERE
            (
                Status = :AssetPickListsValues.DISPONIVEL OR 
                Status = :AssetPickListsValues.INDISPONIVEL OR 
                (Status =: AssetPickListsValues.RESERVADO AND Resgate__c =: resgateId)
            )
            AND Data_de_validade_projetada__c >= :checkin
            AND Data_Validade_Inicio__c <= :checkin
          ORDER BY Data_de_validade_projetada__c DESC
        )
      FROM SBQQ__Subscription__c
      WHERE
        SBQQ__Account__c = :accountId
        AND Status__c IN (:SubscriptionPickListsValues.ATIVO, :SubscriptionPickListsValues.FUTURA)
    ];
  }  

  public List<SBQQ__Subscription__c> obterPor(String accountId) {
    return obterPor(new List<Id>{ accountId });
  }

  public List<SBQQ__Subscription__c> obterDoContratoFilho(String contractId) {
    List<SBQQ__Subscription__c> assinaturas = [
      SELECT
        Id,
        Name,
        DiariasNaoUtilizadas__c,
        DiariasUtilizadas__c,
        Quant_total_de_prorrogacoes__c,
        Quant_total_de_meses_prorrogados__c,
        SBQQ__StartDate__c,
        SBQQ__EndDate__c,
        SBQQ__Contract__c,
        SBQQ__QuoteLine__c,
        Valor_do_desconto_por_diaria__c,
        Status__c,
        SBQQ__Product__r.IdVindi__c,
        SBQQ__Product__r.IdSAP__c,
        SBQQ__Account__r.Id_Assinatura_Vindi__c,
        SBQQ__ProductSubscriptionType__c,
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
      WHERE
        SBQQ__Contract__c = :contractId
        AND Status__c = :SubscriptionPickListsValues.ATIVO
    ];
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
      WHERE
        SBQQ__Account__c = :accountId
        AND Status__c = :SubscriptionPickListsValues.ATIVO
      ORDER BY SBQQ__EndDate__c DESC
    ];
    return assinaturas.size() > 0 ? assinaturas.get(0) : null;
  }

  public List<SBQQ__Subscription__History> obterHistoricoDa(
    String assinaturaId
  ) {
    return [
      SELECT Id, ParentId, NewValue, Field
      FROM SBQQ__Subscription__History
      WHERE Field = :'Identificador_Multa__c' AND ParentId = :assinaturaId
    ];
  }

  public SBQQ__Subscription__c obterPorCotacao(Id quoteId) {
    return [
      SELECT
        Id,
        Id_Multa_Vindi__c,
        DiariasNaoUtilizadas__c,
        Name,
        DiariasUtilizadas__c,
        Quant_total_de_prorrogacoes__c,
        Quant_total_de_meses_prorrogados__c,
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
        SBQQ__Account__r.Id_SAP_txt__c,
        SBQQ__Account__r.IDSAPFornecedor__c,
        SBQQ__Account__r.IDSAPFornecedorTxt__c,
        SBQQ__Account__r.Numero_do_Documento_2__c,
        SBQQ__ProductSubscriptionType__c,
        SBQQ__Contract__r.Id,
        SBQQ__Contract__r.ContractNumber,
        SBQQ__Contract__r.ID_Assinatura_SAP__c,
        SBQQ__Contract__r.Data_do_ultimo_vencimento__c,
        SBQQ__Contract__r.StartDate,
        SBQQ__Contract__r.EndDate,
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
        SBQQ__QuoteLine__r.SBQQ__Quote__r.CasoManutencao__c,
        SBQQ__QuoteLine__r.IdVindiItemAssinaturaDesconto__c,
        SBQQ__QuoteLine__r.Valor_Mensal__c,
        SBQQ__QuoteLine__r.DocEntry__c,
        SBQQ__QuoteLine__r.TransNum__c,
        QuoteLineAnterior__r.Id,
        QuoteLineAnterior__r.DocEntry__c,
        QuoteLineAnterior__r.TransNum__c,
        QuoteLineAnterior__r.SBQQ__Quantity__c,
        QuoteLineAnterior__r.Valor_Mensal__c,
        CreatedDate
      FROM SBQQ__Subscription__c
      WHERE
        SBQQ__QuoteLine__r.SBQQ__Quote__c = :quoteId
        AND SBQQ__QuoteLine__r.SBQQ__Number__c = 1
        AND Status__c = :SubscriptionPickListsValues.ATIVO
    ];
  }

  public List<SBQQ__Subscription__c> obterAssinaturasParaProcessoDeRetencao(
    Id contaId
  ) {
    return [
      SELECT
        Id,
        SBQQ__Contract__c,
        SBQQ__Contract__r.EndDate,
        Quant_total_de_prorrogacoes__c,
        Quant_total_de_meses_prorrogados__c,
        SBQQ__Contract__r.Status
      FROM SBQQ__Subscription__c
      WHERE
        SBQQ__Account__c = :contaId
        AND SBQQ__Contract__r.Status = :ContratoFilhoPickListsValues.ATIVO
        AND SBQQ__Contract__r.EndDate >= :Date.Today()
    ];
  }

  public List<SBQQ__Subscription__c> obterPorProductItem(
    List<String> productItemIds
  ) {
    return [
      SELECT
        id,
        Name,
        SBQQ__ProductName__c,
        SBQQ__Quantity__c,
        SBQQ__QuoteLine__r.IdVindiItemAssinatura__c,
        Valor_Mensal_da_Assinatura__c,
        SBQQ__EndDate__c,
        SBQQ__StartDate__c
      FROM SBQQ__Subscription__c
      WHERE
        SBQQ__QuoteLine__r.IdVindiItemAssinatura__c IN :productItemIds
        AND Status__c = :SubscriptionPickListsValues.ATIVO
    ];
  }

  public List<SBQQ__Subscription__c> obterPorLinhasDeCotacao(
    Set<Id> linhasDeCotacaoIds
  ) {
    return [
      SELECT
        Id,
        Name,
        SBQQ__Account__c,
        SBQQ__Quantity__c,
        SBQQ__QuoteLine__r.DocEntry__c,
        SBQQ__QuoteLine__r.SBQQ__Quote__c,
        SBQQ__QuoteLine__r.SBQQ__Quote__r.SBQQ__Account__c,
        SBQQ__Product__r.Name,
        SBQQ__Contract__r.ID_Assinatura_SAP__c,
        CreatedDate,
        SBQQ__StartDate__c
      FROM SBQQ__Subscription__c
      WHERE
        SBQQ__QuoteLine__c IN :linhasDeCotacaoIds
        AND Status__c = :SubscriptionPickListsValues.ATIVO
    ];
  }

  public List<SBQQ__Subscription__c> obterPorLinhasDeCotacaoMigracaoReSAP(
    Set<Id> linhasDeCotacaoIds
  ) {
    return [
      SELECT
        Id,
        Name,
        SBQQ__QuoteLine__c,
        SBQQ__OriginalQuoteLine__c,
        SBQQ__Account__c,
        SBQQ__QuoteLine__r.SBQQ__Quote__c,
        SBQQ__QuoteLine__r.SBQQ__Quote__r.SBQQ__Account__c,
        SBQQ__Product__r.Name,
        CreatedDate,
        SBQQ__StartDate__c
      FROM SBQQ__Subscription__c
      WHERE
        (SBQQ__QuoteLine__c IN: linhasDeCotacaoIds
        OR SBQQ__OriginalQuoteLine__c IN: linhasDeCotacaoIds) 
        AND Status__c = :SubscriptionPickListsValues.ATIVO
    ];
  }

  public List<SBQQ__Subscription__c> obterPorLinhasDeCotacaoTodosStatus(
    Set<Id> linhasDeCotacaoIds
  ) {
    return [
      SELECT
        Id,
        Name,
        SBQQ__Account__c,
        SBQQ__QuoteLine__r.SBQQ__Quote__c,
        SBQQ__QuoteLine__r.SBQQ__Quote__r.SBQQ__Account__c,
        CreatedDate,
        SBQQ__StartDate__c,
        SBQQ__OriginalQuoteLine__r.CiclosDePagamento__c
      FROM SBQQ__Subscription__c
      WHERE
        SBQQ__QuoteLine__c IN :linhasDeCotacaoIds
    ];
  }

  public List<SBQQ__Subscription__c> obterPorIdClienteVindi(String idClienteVindi) {
    return [
      SELECT Name, 
      SBQQ__OriginalQuoteLine__r.IdVindiItemAssinatura__c  
      FROM SBQQ__Subscription__c  
      WHERE SBQQ__Contract__r.Account.Id_Vindi__c =: idClienteVindi
    ];
  }

  public List<SBQQ__Subscription__c> obterAssinaturasSemParcelasSap() {
    return [
      SELECT
        Id,
        Name,
        SBQQ__Account__c,
        SBQQ__OriginalQuoteLine__r.SBQQ__Quote__c,
        SBQQ__OriginalQuoteLine__c,
        SBQQ__QuoteLine__c,
        SBQQ__StartDate__c,
        SBQQ__EndDate__c,
        SBQQ__Contract__c
      FROM SBQQ__Subscription__c
      WHERE
        SBQQ__QuoteLine__c != NULL
        AND SBQQ__QuoteLine__r.DocEntry__c = NULL
        AND SBQQ__NetPrice__c != NULL
        AND SBQQ__NetPrice__c > 0
        AND SBQQ__StartDate__c > 2024-01-01
        AND SBQQ__Contract__r.ID_Assinatura_SAP__c != NULL
        AND SBQQ__Product__r.SBQQ__SortOrder__c != null
        AND Status__c = :SubscriptionPickListsValues.ATIVO
      ORDER BY SBQQ__StartDate__c
    ];
  }

    public List<SBQQ__Subscription__c> obterAssinaturasVigentesPorConta(String idConta) {
        return [SELECT 
                    Id,
                    Name,
                    Status__c,
                    SBQQ__ProductName__c,
                    SBQQ__Quantity__c,
                    DiariasNaoUtilizadas__c,
                    SBQQ__ProductSubscriptionType__c,
                    SBQQ__SubscriptionType__c,
                    SBQQ__RenewalQuantity__c,
                    SBQQ__OriginalQuoteLine__r.SBQQ__RenewedSubscription__c,
                    SBQQ__RenewedDate__c,
                    Vigencia__c,
                    (
                        SELECT Id, Name, Status, Data_Validade_Inicio__c, Data_Validade_Fim__c
                        FROM SBQQ__CoveredAssets__r
                    )
                FROM SBQQ__Subscription__c
                WHERE Status__c IN (:SubscriptionPickListsValues.ATIVO, :SubscriptionPickListsValues.FUTURA)
                AND SBQQ__RenewedDate__c = null
                AND SBQQ__Account__c =: idConta];
    }

    public List<SBQQ__Subscription__c> obterIdsAssinaturasProrrogadasPorConta(String idConta) {
        return [SELECT 
                    SBQQ__OriginalQuoteLine__r.SBQQ__RenewedSubscription__c
                FROM SBQQ__Subscription__c
                WHERE Status__c =: SubscriptionPickListsValues.ATIVO
                AND SBQQ__RenewedDate__c = null
                AND SBQQ__Account__c =: idConta
                AND SBQQ__OriginalQuoteLine__r.SBQQ__RenewedSubscription__c != null
                AND SBQQ__OriginalQuoteLine__r.SBQQ__RenewedSubscription__r.Status__c =: SubscriptionPickListsValues.ATIVO];
    }

    public List<SBQQ__Subscription__c> obterAssinaturasComDiariasVigentes(Set<Id> assinaturaIds) {
        return [SELECT 
                    Id,
                    Name,
                    SBQQ__Account__c,
                    SBQQ__ProductName__c,
                    SBQQ__Quantity__c,
                    DiariasNaoUtilizadas__c,
                    SBQQ__ProductSubscriptionType__c,
                    SBQQ__SubscriptionType__c,
                    SBQQ__RenewalQuantity__c,
                    SBQQ__OriginalQuoteLine__r.SBQQ__RenewedSubscription__c,
                    SBQQ__RenewedDate__c,
                    Valor_Total_Liquido_da_Assinatura__c,
                    DescontoAdicionalProvisao__c,
                    ValorDeAbatimentoTotal__c,
                    Vigencia__c,
                    (
                        SELECT Id, 
                                Name, 
                                Status, 
                                Data_Validade_Inicio__c, 
                                Data_Validade_Fim__c, 
                                ValorBrutoDiaria__c,
                                ValorLiquidoDiaria__c
                        FROM SBQQ__CoveredAssets__r
                        WHERE Data_Validade_Fim__c >= TODAY
                    )
                FROM SBQQ__Subscription__c
                WHERE Id IN : assinaturaIds];
    }

    public List<SBQQ__Subscription__c> obterAssinaturaComAtivosExpirados(Id assinaturaId) {
        return [SELECT 
                    Id,
                    Name,
                    SBQQ__Account__c,
                    SBQQ__ProductName__c,
                    SBQQ__Quantity__c,
                    DiariasNaoUtilizadas__c,
                    SBQQ__ProductSubscriptionType__c,
                    SBQQ__SubscriptionType__c,
                    SBQQ__RenewalQuantity__c,
                    SBQQ__OriginalQuoteLine__r.SBQQ__RenewedSubscription__c,
                    SBQQ__RenewedDate__c,
                    SBQQ__Account__r.Id_SAP__c,
                    SBQQ__Account__r.Id_SAP_txt__c,
                    SBQQ__Product__r.IdSAP__c,
                    SBQQ__Product__r.Categoria_SAP__c,
                    SBQQ__Contract__r.ID_Assinatura_SAP__c,
                    SBQQ__Contract__r.ContractNumber,
                    (
                        SELECT Id, Name, Status, Data_Validade_Inicio__c, Data_Validade_Fim__c, Valor_liquido_contabil__c
                        FROM SBQQ__CoveredAssets__r
                        WHERE Status =: AssetPickListsValues.EXPIRADO
                        AND Data_Validade_Fim__c < LAST_N_DAYS:5
                    )
                FROM SBQQ__Subscription__c
                WHERE Id =: assinaturaId];
    }

    public SBQQ__Subscription__c obterPorIdComAtivosNaoUtilizados(Id subscriptionId) {
        List<SBQQ__Subscription__c> subs = [
                SELECT
                    Id,
                    Name,
                    SBQQ__Account__c,
                    SBQQ__Contract__c,
                    SBQQ__Contract__r.StartDate,
                    SBQQ__Contract__r.EndDate,
                    SBQQ__Product__c,
                    SBQQ__QuoteLine__c,
                    SBQQ__QuoteLine__r.Name,
                    SBQQ__OriginalQuoteLine__c,
                    SBQQ__ProductSubscriptionType__c,
                    SBQQ__SubscriptionType__c,
                    SBQQ__RenewedDate__c,
                    SBQQ__Quantity__c,
                    (
                        SELECT Id, Status, Resgate__c, Valor_de_resgate__c
                        FROM SBQQ__CoveredAssets__r
                        WHERE Status IN ('Disponível', 'Indisponível', 'Reservado', 'Em conversão')
                    )
                FROM SBQQ__Subscription__c
                WHERE Id =: subscriptionId
        ];

        if (!subs.isEmpty()) return subs[0];

        return null;
    }    

    public SBQQ__Subscription__c obterPorIdComAtivosLiberados(Id subscriptionId) {
        List<SBQQ__Subscription__c> subs = [
                SELECT
                    Id,
                    Name,
                    SBQQ__Account__c,
                    SBQQ__Contract__c,
                    SBQQ__Product__c,
                    SBQQ__QuoteLine__c,
                    SBQQ__OriginalQuoteLine__c,
                    SBQQ__ProductSubscriptionType__c,
                    SBQQ__SubscriptionType__c,
                    SBQQ__RenewedDate__c,
                    SBQQ__Quantity__c,
                    (
                        SELECT Id, Status, Resgate__c, Valor_de_resgate__c
                        FROM SBQQ__CoveredAssets__r
                        WHERE Status IN ('Disponível', 'Indisponível')
                    )
                FROM SBQQ__Subscription__c
                WHERE Id =: subscriptionId
        ];

        if (!subs.isEmpty()) return subs[0];

        return null;
    }

    public List<SBQQ__Subscription__c> obterAssinaturasParaCancelamentoSAP(Set<Id> contratosIds) {
      return [SELECT Id, SBQQ__Product__r.IdSAP__c, SBQQ__Contract__c
              FROM SBQQ__Subscription__c
              WHERE Status__c NOT IN (:SubscriptionPickListsValues.CANCELADO_POR_DOWNGRADE, :SubscriptionPickListsValues.CANCELADO_POR_UPGRADE, 
                                      :SubscriptionPickListsValues.ATIVO, :SubscriptionPickListsValues.EXPIRADO) AND 
              SBQQ__Contract__c IN :contratosIds AND
              Caso_de_cancelamento__r.Status = :CasePickListsValues.FINALIZADO AND
              Caso_de_cancelamento__r.Assunto__r.Id_externo__c IN (:IdExternoDeAdministracaodeAssuntos.CANCELAMENTO_PLANO, :IdExternoDeAdministracaodeAssuntos.CANCELAMENTO_INVOLUNTARIO_PLANO) AND
              Caso_de_cancelamento__r.CreatedDate >= THIS_YEAR
              ORDER BY SBQQ__Contract__c, Data_de_cancelamento__c];
  }

  public List<SBQQ__Subscription__c> obterAssinaturasFuturasPor(Set<Id> subsIds){
    if(subsIds != null){
      return [SELECT Id, SBQQ__Product__c, SBQQ__Product__r.Name, SBQQ__Account__c, AssinaturaVigente__c, SBQQ__Contract__c FROM SBQQ__Subscription__c WHERE Id IN :subsIds AND Status__c = :SubscriptionPickListsValues.FUTURA AND AssinaturaVigente__c != null];
    }
    return null;
  }

  public SBQQ__Subscription__c obterAssinaturaFuturaComAtivos(Id subId){
    if(subId != null){
      List<SBQQ__Subscription__c> assinaturas = [SELECT Id, SBQQ__QuoteLine__c, SBQQ__QuoteLine__r.SBQQ__Quote__c, SBQQ__Quantity__c,
                (
                SELECT Id, Product2Id, Name
                FROM SBQQ__CoveredAssets__r
                )
              FROM SBQQ__Subscription__c WHERE Id =: subId];

      if(assinaturas.size() > 0) return assinaturas[0];
      return null;
    }
    return null;
  }
}