public with sharing class CalculadoraCancelamentoModel {
    @AuraEnabled
    public SBQQ__Subscription__c assinatura { get; set; }

    @AuraEnabled
    public Decimal debitosPendentes { get; set; } 

    @AuraEnabled
    public Decimal valorDiariasUtilizadas { get; set; } 

    @AuraEnabled
    public List<String> idsMultasEmAberto { get; set; } 

    @AuraEnabled
    public Decimal multaNaoCompensatoria { get; set; } 

    @AuraEnabled
    public Integer ciclosPagos { get; set; } 

    @AuraEnabled
    public Integer cicloAtual { get; set; }

    @AuraEnabled
    public Integer totalCiclos { get; set; } 

    @AuraEnabled
    public Decimal valorPago { get; set; } 

    @AuraEnabled
    public Decimal saldoFinal { get; set; } 
}