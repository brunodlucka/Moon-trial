trigger ReRunWebHookVindiEventHandler on ReRun_WebHook_Vindi__e (after insert) {
    for (ReRun_WebHook_Vindi__e event : Trigger.new) {
        switch on event.TipoWebHook__c {
            when 'charge_rejected' {		
                new PendenciarOportunidadeUseCase(event.CustomerId__c, event.JSONWebHook__c, Integer.valueOf(event.Tentativa__c)).executar();
            }
            when else {		  
                continue;
            }
        }
    }
}