global class ConsultaCasosBotController {
    
    @InvocableMethod
    public static List<BotOutputs> iniciar(List<Account> conta) {
        List<BotOutputs> outputs = new List<BotOutputs>();
        BotOutputs output = new BotOutputs();

        try {
            ConsultaCasosBotUseCase.DetalhesCasosDTO detalhesCasos = new ConsultaCasosBotUseCase().consultarDa(conta[0]);
            output.converterDa(detalhesCasos);
            outputs.add(output);
            
        } catch (Exception ex) {
            new Log().excecao(ex);
        }

        return outputs;
    }

    global class BotOutputs {
        @InvocableVariable (label = 'Casos')
        global List<ConsultaCasosBotUseCase.CasoDTO> casosDTO;

        public void converterDa(ConsultaCasosBotUseCase.DetalhesCasosDTO detalhesCasos) {
            this.casosDTO = detalhesCasos.casosDTO; 
        }
    }
}