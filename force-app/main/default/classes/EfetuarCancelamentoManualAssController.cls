global class EfetuarCancelamentoManualAssController {

    @invocableMethod
    public static List<FlowOutputs> consultaAdimplencia(List<FlowInputs> inputs){
        List<FlowOutputs> flowOutputs = new List<FlowOutputs>();
        FlowOutputs flowOutput = new FlowOutputs();
        try{
            List<EfetuarCancelamentoAssinaturaUseCase.ParametrosProcesso>listaParametros = new List<EfetuarCancelamentoAssinaturaUseCase.ParametrosProcesso>();
            FlowInputs input = inputs.get(0);

            EfetuarCancelamentoAssinaturaUseCase.ParametrosProcesso parametros = input.converterPara();
            listaParametros.add(parametros);
            Boolean resposta = new EfetuarCancelamentoAssinaturaUseCase(listaParametros).realizarOperacoesSAPviaAcaoManual(parametros);

            flowOutput.converterDa(resposta);
            flowOutputs.add(flowOutput);
        } catch (Exception e) {
            new Log().excecao(e);
        }
        return flowOutputs;
    }

    global class FlowOutputs {
        @InvocableVariable (label = 'Pedido Pendente' required = true)
        global Boolean isPedidoPendente;

        public void converterDa(Boolean resposta){
            this.isPedidoPendente = resposta;
        }
    }

    global class FlowInputs {
        @InvocableVariable (label = 'Id do caso' required = true)
        public String casoId;

        public EfetuarCancelamentoAssinaturaUseCase.ParametrosProcesso converterPara() {
            EfetuarCancelamentoAssinaturaUseCase.ParametrosProcesso parametros = new EfetuarCancelamentoAssinaturaUseCase.ParametrosProcesso();
            parametros.casoId = this.casoId;

            return parametros;
        }
    }
}