global class GerenciaTokenBotController {

    private static final String GERAR = 'GERAR';
    private static final String VALIDAR = 'VALIDAR';

    @InvocableMethod
    public static List<BotOutputs> iniciar(List<BotInputs> inputs) {
        List<BotOutputs> botOutputs = new List<BotOutputs>();
        BotOutputs botOutput = new BotOutputs();
        try {
            BotInputs input = inputs.get(0);
            GerenciaTokenBotUseCase.Resultado resultado;

            if(GERAR.equalsIgnoreCase(input.tipoOperacao)) {
                resultado = new GerenciaTokenBotUseCase(input.contato).gerar();
            } else if(VALIDAR.equalsIgnoreCase(input.tipoOperacao)) {
                resultado = new GerenciaTokenBotUseCase(input.contato, input.tokenGerado, input.tokenDigitado, input.horaCriacaoToken).validar();
            }

            botOutput.converterDo(resultado);
            botOutputs.add(botOutput);

        } catch (Exception e) {
            new Log().excecao(e);
        }

        return botOutputs;
    }

    global class BotInputs {
        @InvocableVariable
        public Contact contato;

        @InvocableVariable
        public Datetime horaCriacaoToken;

        @InvocableVariable
        public String tipoOperacao;

        @InvocableVariable
        public Integer tokenGerado;

        @InvocableVariable
        public Integer tokenDigitado;
    }

    global class BotOutputs {
        @InvocableVariable (label = 'Token de autenticação')
        global Integer token;

        @InvocableVariable (label = 'Hora em que o token foi gerado')
        global Datetime horaCriacaoToken;

        @InvocableVariable (label = 'Token válido?')
        global Boolean isTokenValido;

        @InvocableVariable (label = 'Token está expirado?')
        global Boolean isTokenExpirado;

        public void converterDo(GerenciaTokenBotUseCase.Resultado resultado) {
            this.token = resultado.token;
            this.horaCriacaoToken = resultado.horaCriacaoToken;
            this.isTokenValido = resultado.isTokenValido;
            this.isTokenExpirado = resultado.isTokenExpirado;
        }
    }
}