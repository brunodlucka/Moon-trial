trigger ProcessoRetryParcelaSAPHandler on ProcessoRetryParcelaSAP__e (after insert) {
    for (ProcessoRetryParcelaSAP__e event : Trigger.new) {
        new ProcessoRetryObterParcelaSAPUseCase(event).executar();
    }
}