global class ConsultaDiariasBotController {

    private static final String CONSULTAR_DA_CONTA = 'CONTA';
    private static final String CONSULTAR_DA_ASSINATURA = 'ASSINATURA';

    @InvocableMethod
    public static List<BotOutputs> iniciar(List<BotInputs> inputs) {
        List<BotOutputs> botOutputs = new List<BotOutputs>();
        BotOutputs botOutput = new BotOutputs();

        try {
            BotInputs input = inputs.get(0);
            ConsultaDiariasBotUseCase.Resultado resultado;

            if(CONSULTAR_DA_CONTA.equalsIgnoreCase(input.tipoOperacao)) {
                resultado = new ConsultaDiariasBotUseCase().consultarDa(input.conta);
            }
            else if(CONSULTAR_DA_ASSINATURA.equalsIgnoreCase(input.tipoOperacao)) {
                resultado = new ConsultaDiariasBotUseCase().consultarDa(input.assinatura);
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
        public Account conta;

        @InvocableVariable
        public ConsultaAssinaturasBotUseCase.Assinatura assinatura;

        @InvocableVariable (label = 'De onde deseja consultar as diárias? Digite CONTA ou ASSINATURA')
        public String tipoOperacao;
    }

    global class BotOutputs {
        @InvocableVariable (label = 'Ativos')
        global List<Asset> ativos;

        @InvocableVariable (label = 'Número de diárias disponíveis')
        global Integer numAtivosDisponiveis;

        @InvocableVariable (label = 'Número de diárias utilizadas')
        global Integer numAtivosUtilizados;

        public void converterDo(ConsultaDiariasBotUseCase.Resultado resultado) {
            this.ativos = resultado.ativos;
            this.numAtivosDisponiveis = resultado.numAtivosDisponiveis;
            this.numAtivosUtilizados = resultado.numAtivosUtilizados;
        }
    }
}