global class ConsultaOportunidadesBotController {

    @InvocableMethod
    public static List<BotOutputs> iniciar(List<Account> conta) {
        List<BotOutputs> outputs = new List<BotOutputs>();
        BotOutputs output = new BotOutputs();

        try {
            ConsultaOportunidadesBotUseCase.DetalhesOportunidades detalhesOportunidades = new ConsultaOportunidadesBotUseCase().consultarDa(conta[0]);
            output.converterDa(detalhesOportunidades);
            outputs.add(output);

        } catch (Exception ex) {
            new Log().excecao(ex);
        }

        return outputs;
    }

    global class BotOutputs {
        @InvocableVariable (label = 'Oportunidades')
        global List<ConsultaOportunidadesBotUseCase.Oportunidade> oportunidades;

        public void converterDa(ConsultaOportunidadesBotUseCase.DetalhesOportunidades detalhesOportunidades) {
            this.oportunidades = detalhesOportunidades.oportunidades;
        }
    }
}