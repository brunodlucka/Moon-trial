global class ConsultaCasosBotController {
    
    @InvocableMethod
    public static List<BotOutputs> iniciar(List<BotInputs> inputs) {
        List<BotOutputs> outputs = new List<BotOutputs>();

        try {
            BotOutputs output = new BotOutputs();
            BotInputs botInput = inputs.get(0);
            Account conta = new Account(Id = botInput.idConta);

            ConsultaCasosBotUseCase.DetalhesCasosDTO detalhesCasos = new ConsultaCasosBotUseCase().consultarDa(conta);
            output.converterDa(detalhesCasos);
            outputs.add(output);
        } catch (Exception ex) {
            new Log().excecao(ex);
        }

        return outputs;
    }

    global class BotInputs {
        @InvocableVariable
        global Id idConta;
    }

    global class BotOutputs {
        @InvocableVariable (label = 'Casos')
        global List<ConsultaCasosBotUseCase.CasoDTO> casosDTO;

        public void converterDa(ConsultaCasosBotUseCase.DetalhesCasosDTO detalhesCasos) {
            this.casosDTO = detalhesCasos.casosDTO; 
        }
    }
}