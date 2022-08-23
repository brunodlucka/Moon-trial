global class ConsultaClienteBotController {

    @InvocableMethod
    public static List<BotOutputs> iniciar(List<String> cpfRecebido) {
        List<BotOutputs> botOutputs = new List<BotOutputs>();
        BotOutputs botOutput = new BotOutputs();

        try {
            ConsultaClienteBotUseCase.Resultado resultado = new ConsultaClienteBotUseCase(cpfRecebido[0]).consultar();
            botOutput.converterDo(resultado);
            botOutputs.add(botOutput);

        } catch (Exception e) {
            new Log().excecao(e);
        }

        return botOutputs;
    }

    global class BotOutputs {
        @InvocableVariable (label = 'Contato')
        global Contact contato;

        @InvocableVariable (label = 'Conta')
        global Account conta;

        @InvocableVariable (label = 'É titular?')
        global Boolean isTitular;

        @InvocableVariable (label = 'Tipo da Conta')
        global String tipoDaConta;

        @InvocableVariable (label = 'Email do Contato com Máscara')
        global String emailMask;

        @InvocableVariable (label = 'Email da Conta com Máscara')
        global String emailContaMask;

        public void converterDo(ConsultaClienteBotUseCase.Resultado resultado) {
            this.contato = resultado.contato;
            this.conta = resultado.conta;
            this.isTitular = resultado.isTitular;
            this.tipoDaConta = resultado.tipoDaConta;
            this.emailMask = resultado.emailMask;
            this.emailContaMask = resultado.emailContaMask;
        }
    }
}