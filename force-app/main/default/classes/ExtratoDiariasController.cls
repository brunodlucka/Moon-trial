global class ExtratoDiariasController {

    public static final String EXCECAO = 'excecao';

    @AuraEnabled
    public static String gerarExtrato(String recordId, Date dataInicio, Date dataFim) {
        try {
            return new ExtratoDiariasUseCase(recordId, dataInicio, dataFim).gerarExtrato();

        } catch (Exception ex) {
            new Log().excecao(ex);
            return EXCECAO;
        }
    }

    @AuraEnabled
    public static Boolean enviarEmail(String recordId, Date dataInicio, Date dataFim){
        try {
            return new ExtratoDiariasUseCase(recordId, dataInicio, dataFim).enviarEmail();

        } catch (Exception ex) {
            new Log().excecao(ex);
            return false;
        }
    }


    // Método específico para o Chatbot da Montreal

    private static final String CONSULTAR_TODAS_ASSINATURAS_ATIVAS = 'TODAS';
    private static final String CONSULTAR_DE_UMA_UNICA_ASSINATURA = 'UNICA';

    @InvocableMethod
    public static List<BotOutputs> iniciar(List<BotInputs> inputs) {
        BotOutputs output = new BotOutputs();
        List<BotOutputs> outputs = new List<BotOutputs>(); 

        try {
            BotInputs input = inputs.get(0);
            Boolean enviadoComSucesso; 
            if (CONSULTAR_TODAS_ASSINATURAS_ATIVAS.equalsIgnoreCase(input.tipoOperacao)) {
                Account conta = new AccountRepository().obterPorId(input.contaId);

                enviadoComSucesso = new ExtratoDiariasUseCase().enviarDiariasDeTodasAsAssinaturasAtivasDa(conta);
                output.enviadoComSucesso = enviadoComSucesso;
            }
            else if (CONSULTAR_DE_UMA_UNICA_ASSINATURA.equalsIgnoreCase(input.tipoOperacao)) {
                ConsultaAssinaturasBotUseCase.Assinatura assinatura = input.assinatura;

                enviadoComSucesso = new ExtratoDiariasUseCase().enviarDiariasDeUmaAssinatura(assinatura.id);
                output.enviadoComSucesso = enviadoComSucesso;
            }

            outputs.add(output);

        } catch (Exception ex) {
            new Log().excecao(ex);
        }

        return outputs;
    }

    global class BotInputs {
        @InvocableVariable
        public Id contaId;

        @InvocableVariable
        public ConsultaAssinaturasBotUseCase.Assinatura assinatura;

        @InvocableVariable (label = 'De onde deseja gerar o extrato? Digite TODAS ou UNICA. Caso deseja consultar todas, forneça a Conta como entrada')
        public String tipoOperacao;
    }

    global class BotOutputs {
        @InvocableVariable (label = 'E-mail enviado com sucesso?')
        public Boolean enviadoComSucesso;
    }
}