public class EfetuarCongelamentoAssinaturaController {
    @InvocableMethod
    public static void efetuar(List<FlowInput> flowInputs) {
        FlowInput flowInput = flowInputs.get(0);
        System.debug('EfetuarCongelamentoAssinaturaController');
        EfetuarCongelamentoAssinaturaUseCase.ParametrosProcesso parametro = flowInput.converterPara();
        System.debug('EfetuarCongelamentoAssinaturaController parametro: ' + parametro);
        new EfetuarCongelamentoAssinaturaUseCase().executar(parametro); 
    }

    public class FlowInput {
        @InvocableVariable
        public List<Id> IdsAssinatura;
        @InvocableVariable
        public Integer quantidadeDeMesesParaCongelamento;
        @InvocableVariable
        public String idCaso;

        public EfetuarCongelamentoAssinaturaUseCase.ParametrosProcesso converterPara(){
            EfetuarCongelamentoAssinaturaUseCase.ParametrosProcesso parametro = new EfetuarCongelamentoAssinaturaUseCase.ParametrosProcesso();
            parametro.IdsAssinatura = this.IdsAssinatura;
            parametro.quantidadeDeMesesParaCongelamento = this.quantidadeDeMesesParaCongelamento;
            parametro.idCaso = this.idCaso;

            return parametro;
        }
    }
}