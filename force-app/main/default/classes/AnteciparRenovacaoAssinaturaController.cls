public without sharing class AnteciparRenovacaoAssinaturaController {

    @InvocableMethod
    public static List<Boolean> executar(List<FlowInput> entradas) {
        try {
            FlowInput entrada = entradas.get(0);
            new AnteciparRenovacaoAssinaturaUseCase(entrada.assinatura, entrada.caso, entrada.pricebookEntryId).executar();
            return new List<Boolean>{true};
        }
        catch (Exception ex) {
            new Log().excecao(ex);
            return new List<Boolean>{false};
        }
    }

    public class FlowInput {

        @InvocableVariable (label='Assinatura' required=true)
        public SBQQ__Subscription__c assinatura;

        @InvocableVariable (label='Caso' required=true)
        public Case caso;

        @InvocableVariable (label='Id do Pricebook Entry' required=true)
        public String pricebookEntryId;
    }
}
