global class ControleAdimplenciaVindiBotController {
    @InvocableMethod
    public static List<BotOutputs> iniciar(List<BotInputs> inputs) {
        BotOutputs botOutput = new BotOutputs();
        try {
            Boolean resposta = new ControleAdimplenciaVindiUseCase().consultarPeloIdDaConta(inputs.get(0).idConta);
            botOutput.converterDa(resposta);
        } catch (Exception ex) {
            Log log = new Log();
            log.excecaoSemSalvar(ex);
            log.setContaId(inputs.get(0).idConta);
            log.salvar();
        }

        return new List<BotOutputs> { botOutput };
    }

    global class BotInputs {
        @InvocableVariable
        global Id idConta;
    }

    global class BotOutputs {
        @InvocableVariable (label = 'Cliente Adimplente?' required = true)
        global Boolean isAdimplente;

        public void converterDa(Boolean resposta){
            this.isAdimplente = resposta;
        }
    }
}