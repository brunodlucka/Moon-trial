public class ConsultaOportunidadesBotController {

    private static final String DETALHES = 'CONSULTAR DETALHES';
    private static final String FASE = 'VERIFICAR FASE';

    @InvocableMethod
    public static List<BotOutput> iniciar(List<BotInput> inputs) {
        List<BotOutput> outputs = new List<BotOutput>();
        BotOutput output = new BotOutput();

        try {
            BotInput input = inputs.get(0);
            ConsultaOportunidadesBotUseCase useCase = new ConsultaOportunidadesBotUseCase();

            if(DETALHES.equalsIgnoreCase(input.tipoOperacao)) {
                ConsultaOportunidadesBotUseCase.Output useCaseOutput = useCase.consultarDa(input.conta);
                output.converterDa(useCaseOutput);
                outputs.add(output);
            }

            else if(FASE.equalsIgnoreCase(input.tipoOperacao)) {
                output.fase = useCase.verificarFase(input.oportunidadeEscolhida);
                outputs.add(output);
            }

        } catch (Exception ex) {
            new Log().excecao(ex);
        }

        return outputs;
    }

    public class BotInput {
        @InvocableVariable (label = 'Digite "CONSULTAR DETALHES" ou "VERIFICAR FASE"')
        public String tipoOperacao;

        @InvocableVariable (label = 'Conta')
        public Account conta;

        @InvocableVariable (label = 'Oportunidade escolhida; necessária para obter a fase da mesma')
        public ConsultaOportunidadesBotUseCase.Oportunidade oportunidadeEscolhida;
    }

    public class BotOutput {
        @InvocableVariable (label = 'Oportunidades')
        public List<ConsultaOportunidadesBotUseCase.Oportunidade> oportunidades;

        @InvocableVariable (label = 'Fase: Pode ser "Ganha", "Perdida" ou "Analise"')
        public String fase;

        public void converterDa(ConsultaOportunidadesBotUseCase.Output useCaseOutput) {
            this.oportunidades = useCaseOutput.oportunidades;
        }
    }
}