global class ControleAdimplenciaVindiBotController {

    @InvocableMethod
    public static List<BotOutputs> iniciar(List<Account> conta) {
        BotOutputs botOutput = new BotOutputs();
        try {
            Boolean resposta = new ControleAdimplenciaVindiUseCase().consultar(conta[0].Id_Vindi__c);
            botOutput.converterDa(resposta);

        } catch (Exception ex) {
            new Log().excecao(ex);
        }

        return new List<BotOutputs>{botOutput};
    }

    global class BotOutputs {
        @InvocableVariable (label = 'Cliente Adimplente?' required = true)
        global Boolean isAdimplente;

        public void converterDa(Boolean resposta){
            this.isAdimplente = resposta;
        }
    }
}