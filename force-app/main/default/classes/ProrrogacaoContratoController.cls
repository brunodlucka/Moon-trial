global class ProrrogacaoContratoController {
    @InvocableMethod
    public static void executar(List<FlowInputs> inputs) {
        FlowInputs input = inputs.get(0);

        ProrrogacaoContratoUseCase.ParametrosProcesso parametros = input.converterPara();
        new ProrrogacaoContratoUseCase(parametros).executar();
    }
    
    global class FlowInputs{
        @InvocableVariable
        public Integer assinaturaIdVindi;

        @InvocableVariable
        public Integer ciclos;

        @InvocableVariable
        public Decimal valorMensal;

        @InvocableVariable
        public Decimal valorTotal;

        @InvocableVariable
        public String idAssinatura;

        @InvocableVariable
        public Id casoId; 

        public ProrrogacaoContratoUseCase.ParametrosProcesso converterPara() {
            ProrrogacaoContratoUseCase.ParametrosProcesso parametros = new ProrrogacaoContratoUseCase.ParametrosProcesso();
            parametros.assinaturaIdVindi = this.assinaturaIdVindi;
            parametros.mesesProrrogados = this.ciclos;
            parametros.valorMensal = this.valorMensal;
            parametros.valorTotal = this.valorTotal;
            parametros.idAssinatura = this.idAssinatura;
            parametros.casoId = this.casoId; 

            return parametros;
        }
    }
}