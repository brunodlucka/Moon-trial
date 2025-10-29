global without sharing class ConsultarBiometriaFacialController {
    @InvocableMethod
    public static List<FlowOutput> executar(List<FlowInput> inputs) {
        List<FlowOutput> outputs = new List<FlowOutput>();
        FlowOutput output = new FlowOutput();
        ConsultaBiometriaFacialUseCase consultaBiometria = new ConsultaBiometriaFacialUseCase();

        try {
            FlowInput input = inputs.get(0);

            String token = ClearSaleBiometriaCacheTokenManager.getValidToken(null);
            Opportunity oportunidade = input.oportunidade;

            ConsultaBiometriaFacialUseCase.ResultadoBiometria resultado = consultaBiometria.consultar(oportunidade.ClearSaleTransactionId__c, token);
            Opportunity oportunidadeParaAtualizar = consultaBiometria.atualizaOportunidadeComResultadoBiometria(resultado, oportunidade);

            update oportunidadeParaAtualizar;

            output.scoreBiometrico = oportunidadeParaAtualizar.ScoreBiometrico__c;
            output.status = resultado.status;
            output.mensagem = resultado.message;

            outputs.add(output);
    
        } catch (Exception ex) {
            new Log().excecao(ex);
            output.ocorreuExcecao(ex.getMessage());
            outputs.add(output);
        }

        return outputs;
    }

    global class FlowInput {
        @InvocableVariable (label = 'Oportunidade' required = true)
        public Opportunity oportunidade;
    }

    public class FlowOutput {
        @InvocableVariable (label='Score Biometrico' required=true)
        public String scoreBiometrico;

        @InvocableVariable (label='Status' required=true)
        public String status;

        @InvocableVariable (label='Mensagem' required=true)
        public String mensagem;

        @InvocableVariable (label='Ocorreu exceção?' required=true)
        public Boolean ocorreuExcecao;

        @InvocableVariable (label='Mensagem Exceção')
        public String mensagemExcecao;

        public void ocorreuExcecao(String mensagem) {
            this.ocorreuExcecao = true;
            this.mensagemExcecao = mensagem;
        }
    }
}