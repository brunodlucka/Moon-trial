global class EnviarContratoBotController {

    @InvocableMethod
    public static List<BotOutputs> iniciar(List<BotInputs> inputs) {
        BotOutputs output = new BotOutputs();
        Log log = new Log();

        try {
            Account conta = new AccountRepository().obterPorId(inputs[0].contaId);
            Boolean enviadoComSucesso = new EnviarContratoBotUseCase(conta).executar();
            output.enviadoComSucesso = enviadoComSucesso;
        } catch (Exception ex) {
            log.excecaoSemSalvar(ex);
            log.setContaId(inputs.size() > 0 ? inputs[0].contaId : null);
            log.salvar();
        }

        return new List<BotOutputs> { output };
    }

    global class BotInputs {
        @InvocableVariable (label = 'Id Conta')
        global Id contaId;
    }

    global class BotOutputs {
        @InvocableVariable (label = 'Email enviado com sucesso?')
        global Boolean enviadoComSucesso;
    }
}