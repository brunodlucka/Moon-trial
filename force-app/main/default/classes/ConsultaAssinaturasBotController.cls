global class ConsultaAssinaturasBotController {

    @InvocableMethod
    public static List<BotOutputs> iniciar(List<Account> conta) {
        List<BotOutputs> botOutputs = new List<BotOutputs>();
        BotOutputs botOutput = new BotOutputs();

        try {
            ConsultaAssinaturasBotUseCase.DetalhesAssinatura detalhesAssinatura = new ConsultaAssinaturasBotUseCase(conta[0]).consultar();
            botOutput.converterDa(detalhesAssinatura);
            botOutputs.add(botOutput);

        } catch (Exception e) {
            new Log().excecao(e);
        }

        return botOutputs;
    }

    global class BotOutputs {
        @InvocableVariable (label = 'Assinaturas Ativas')
        global List<ConsultaAssinaturasBotUseCase.Assinatura> assinaturas;

        public void converterDa(ConsultaAssinaturasBotUseCase.DetalhesAssinatura detalhesAssinatura) {
            this.assinaturas = detalhesAssinatura.assinaturas;
        }
    }
}