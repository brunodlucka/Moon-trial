global class ConsultaAssinaturasBotController {

    @InvocableMethod
    public static List<BotOutputs> iniciar(List<BotInputs> inputs) {
        List<BotOutputs> botOutputs = new List<BotOutputs>();
        BotOutputs botOutput = new BotOutputs();
        Log log = new Log();

        try {
            ConsultaAssinaturasBotUseCase.DetalhesAssinatura detalhesAssinatura = new ConsultaAssinaturasBotUseCase(inputs[0].contaId).consultar();
            botOutput.converterDa(detalhesAssinatura);
            botOutputs.add(botOutput);
        } catch (Exception e) {
            log.excecaoSemSalvar(e);
            log.setContaId(inputs.size() > 0 ? inputs[0].contaId : null);
            log.salvar();
        }

        return botOutputs;
    }

    global class BotInputs {
        @InvocableVariable (label = 'Id Conta')
        global Id contaId;
    }

    global class BotOutputs {
        @InvocableVariable (label = 'Assinaturas Ativas')
        global List<ConsultaAssinaturasBotUseCase.Assinatura> assinaturas;

        public void converterDa(ConsultaAssinaturasBotUseCase.DetalhesAssinatura detalhesAssinatura) {
            this.assinaturas = detalhesAssinatura.assinaturas;
        }
    }
}