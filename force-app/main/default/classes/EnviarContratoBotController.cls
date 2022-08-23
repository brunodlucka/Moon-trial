global class EnviarContratoBotController {

    @InvocableMethod
    public static List<BotOutputs> iniciar(List<Account> conta) {
        BotOutputs output = new BotOutputs();

        try {
            Boolean enviadoComSucesso = new EnviarContratoBotUseCase(conta[0]).executar();
            output.enviadoComSucesso = enviadoComSucesso;

        } catch (Exception ex) {
            new Log().excecao(ex);
        }

        return new List<BotOutputs>{output};
    }

    global class BotOutputs {
        @InvocableVariable (label = 'Email enviado com sucesso?')
        global Boolean enviadoComSucesso;
    }
}