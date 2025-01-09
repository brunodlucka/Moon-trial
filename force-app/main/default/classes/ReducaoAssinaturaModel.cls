global with sharing class ReducaoAssinaturaModel {

    @AuraEnabled
    public SBQQ__Subscription__c assinatura { get; set; }

    @AuraEnabled
    public Integer novaQuantidadeDeDiariasContratadas { get; set; } 

    @AuraEnabled
    public String cicloAtual { get; set; } 

    @AuraEnabled
    public Decimal novoValorTotal { get; set; } 

    @AuraEnabled
    public Decimal valorDoCredito { get; set; } 

    @AuraEnabled
    public Integer novaQuantidadeDiariaNaoUtilizadas { get; set; } 

    @AuraEnabled
    public Decimal valorDaMulta { get; set; } 

    @AuraEnabled
    public Decimal novoValorMensal { get; set; }
    
    @AuraEnabled
    public Decimal valorMensal { get; set; }
    
    @AuraEnabled
    public Decimal valorTotal { get; set; }

    @AuraEnabled
    public Decimal novaMensalidadeBruto { get; set; }

    @AuraEnabled
    public Decimal totalCreditoRestante { get; set; }

    @AuraEnabled
    public Decimal totalDebitoRestante { get; set; }

}