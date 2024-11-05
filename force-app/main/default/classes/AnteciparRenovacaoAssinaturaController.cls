public without sharing class AnteciparRenovacaoAssinaturaController {

    @InvocableMethod
    public static List<FlowOutput> executar(List<FlowInput> inputs) {
        List<FlowOutput> outputs = new List<FlowOutput>();
        FlowOutput output = new FlowOutput();

        try {
            FlowInput input = inputs.get(0);
            AnteciparRenovacaoAssinaturaUseCase.Saida saida = new AnteciparRenovacaoAssinaturaUseCase (
                input.assinatura, 
                input.caso, 
                input.pricebookEntryId,
                input.adimplente).executar();

            output.converterDa(saida);
            outputs.add(output);

        } catch (Exception ex) {
            new Log().excecao(ex);
            output.ocorreuExcecao();
            outputs.add(output);
        }

        return outputs;
    }

    public class FlowInput {

        @InvocableVariable (label='Assinatura' required=true)
        public SBQQ__Subscription__c assinatura;

        @InvocableVariable (label='Caso' required=true)
        public Case caso;

        @InvocableVariable (label='Id do Pricebook Entry' required=true)
        public String pricebookEntryId;

        @InvocableVariable (label='Adimplente' required=true)
        public Boolean adimplente;
    }

    public class FlowOutput {

        @InvocableVariable (label='Limite de crédito suficiente?' required=true)
        public Boolean limiteCreditoSuficiente;

        @InvocableVariable (label='Id da Oportunidade criada' required=true)
        public Id oportunidadeId;

        @InvocableVariable (label='Ocorreu exceção?' required=true)
        public Boolean ocorreuExcecao;

        public void converterDa(AnteciparRenovacaoAssinaturaUseCase.Saida saida) {
            this.limiteCreditoSuficiente = saida.limiteCreditoSuficiente;
            this.oportunidadeId = saida.oportunidadeId;
        }

        public void ocorreuExcecao() {
            this.ocorreuExcecao = true;
        }
    }
}