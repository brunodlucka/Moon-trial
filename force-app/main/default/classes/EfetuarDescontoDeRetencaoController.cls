public class EfetuarDescontoDeRetencaoController {
    @InvocableMethod
    public static void efetuar(List<FlowInput> flowInputs) {
        FlowInput flowInput = flowInputs.get(0);
        System.debug('EfetuarDescontoRetencaoCOntroller' + flowInput);
        EfetuarProcessoDescontoRetencaoUseCase.ParametrosProcesso parametro = flowInput.converterPara();
        // System.debug('EfetuarDescontoRetencaoCOntroller parametro: ' + parametro);
        new EfetuarProcessoDescontoRetencaoUseCase().executar(parametro);
        //new EfetuarCongelamentoAssinaturaUseCase().executar(parametro); 
    }

    public class FlowInput {
        @InvocableVariable
        public String IdAssinatura;
        @InvocableVariable
        public Decimal descontoAplicado;
        @InvocableVariable
        public Decimal ciclosdDescontados;
        @InvocableVariable
        public Integer cycles;
        @InvocableVariable
        public String idCaso;

        public EfetuarProcessoDescontoRetencaoUseCase.ParametrosProcesso converterPara(){
            EfetuarProcessoDescontoRetencaoUseCase.ParametrosProcesso parametro = new EfetuarProcessoDescontoRetencaoUseCase.ParametrosProcesso();
            parametro.idAssinatura = this.IdAssinatura;
            parametro.idCaso = this.idCaso;
            parametro.ciclosdDescontados = this.ciclosdDescontados;
            parametro.descontoAplicado = this.descontoAplicado;
            parametro.cycles = this.cycles;

            return parametro;
        }
    }
}
