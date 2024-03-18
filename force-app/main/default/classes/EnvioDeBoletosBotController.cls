public class EnvioDeBoletosBotController {

    @InvocableMethod
    public static List<BotOutputs> iniciar(List<BotInputs> inputs) {
        BotOutputs botOutput = new BotOutputs();

        try {
            BotInputs input = inputs.get(0);
            new EnvioDeBoletosUseCase().executar(input.contaId, input.protocoloId);
            botOutput.enviadoComSucesso = true;
        }
        catch(Exception ex) {
            new Log().excecao(ex);
            botOutput.enviadoComSucesso = false;
        }

        return new List<BotOutputs>{botOutput};
    }

    public class BotOutputs {
        @InvocableVariable (label = 'E-mail enviado com sucesso?')
        public Boolean enviadoComSucesso;
    }

    public class BotInputs {
        @InvocableVariable (label = 'Id Conta' required = true)
        public Id contaId;

        @InvocableVariable (label = 'Id Protocolo' required = true)
        public Id protocoloId;
    }
}