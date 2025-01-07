trigger ReducaoAssinaturaAsyncEventHandler on ReducaoAsync__e (after insert) {
    for (ReducaoAsync__e event : Trigger.New) {
        Id assinaturaId = event.Assinatura__c;
        Id casoId = event.Caso__c;
        Id itemDeManutencaoMultaId = event.ItemDeManutencaoMulta__c;
        Id itemDeManutencaoValoresPagosId = event.ItemDeManutencaoValoresPagos__c;
        Id itemDeManutencaoAbatimentoMensalidadeId = event.ItemDeManutencaoAbatimentoMensalidade__c;
        Id itemDeManutencaoAbatimentoMultaId = event.ItemDeManutencaoAbatimentoMulta__c;
        Id quoteLineAtualId = event.QuoteLine__c;
        Integer ciclosRestantes = event.CiclosRestantes__c.intValue();

        if (assinaturaId != null && casoId != null && quoteLineAtualId != null)
            if (!Test.isRunningTest()) ReducaoAssinaturaAsyncUseCase.executarAsync(assinaturaId, itemDeManutencaoMultaId, itemDeManutencaoValoresPagosId, itemDeManutencaoAbatimentoMensalidadeId, itemDeManutencaoAbatimentoMultaId, quoteLineAtualId, ciclosRestantes);
    }  
}