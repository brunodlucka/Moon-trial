global class UpgradeAssinaturaModel {
    @AuraEnabled
    global Integer diariasDisponiveis { get; set; }
    
    @AuraEnabled
    global Integer cicloAtual { get; set; }

    @AuraEnabled
    global Integer totalCiclos { get; set; }

    @AuraEnabled
    global Integer diariasRestantesContratadasDoPlanoAtual { get; set; }

    @AuraEnabled
    global Decimal novaMensalidadePlanoAtual { get; set; }

    @AuraEnabled
    global String novoPlano { get; set; }

    @AuraEnabled
    global Integer diariasQueSofreraoUpgrade { get; set; }

    @AuraEnabled
    global Decimal mensalidadePlanoUpgrade { get; set; }

    @AuraEnabled
    global Integer totalCiclosNovoPlano { get; set; }

    @AuraEnabled
    global Decimal credito { get; set; }

    @AuraEnabled
    global Decimal novaMensalidadeTotal { get; set; }
    
    @AuraEnabled
    global Decimal novoValorTotal { get; set; }    

    @AuraEnabled
    global Decimal valorPago { get; set; }   

    @AuraEnabled
    global Integer ciclosPagos { get; set; }   

    @AuraEnabled
    global String assinaturaEscolhida { get; set; }   
}