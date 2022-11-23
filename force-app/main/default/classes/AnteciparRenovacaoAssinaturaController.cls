public class AnteciparRenovacaoAssinaturaController {

    @InvocableMethod
    public List<Boolean> executar(List<FlowInput> entradas) {
        try {
            FlowInput entrada = entradas.get(0);
            new AnteciparRenovacaoAssinaturaUseCase(entrada.assinatura, entrada.caso).executar();
            return new List<Boolean>{true};
        } catch (Exception ex) {
            new Log().excecao(ex);
            return new List<Boolean>{false};
        }
    }

    public class FlowInput {

        @InvocableVariable
        public SBQQ__Subscription__c assinatura;

        @InvocableVariable
        public Case caso;
    }
}
