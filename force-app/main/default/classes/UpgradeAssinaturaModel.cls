global class UpgradeAssinaturaModel {
    @AuraEnabled
    public Integer diariasDisponiveis { get; set; }
    
    @AuraEnabled
    public Integer cicloAtual { get; set; }

    @AuraEnabled
    public Integer totalCiclos { get; set; }

    @AuraEnabled
    public Integer diariasRestantesContratadasDoPlanoAtual { get; set; }

    @AuraEnabled
    public Decimal novaMensalidadePlanoAtual { get; set; }

    @AuraEnabled
    public String novoPlano { get; set; }

    @AuraEnabled
    public Integer diariasQueSofreraoUpgrade { get; set; }

    @AuraEnabled
    public Decimal mensalidadePlanoUpgrade { get; set; }

    @AuraEnabled
    public Integer totalCiclosNovoPlano { get; set; }

    @AuraEnabled
    public Decimal credito { get; set; }

    @AuraEnabled
    public Decimal novaMensalidadeTotal { get; set; }
    
    @AuraEnabled
    public Decimal novoValorTotal { get; set; }    
}