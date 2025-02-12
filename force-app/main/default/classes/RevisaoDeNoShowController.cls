// Classe utilizada pelo 'flow Caso - Flow - Depois criar e atualizar' após aprovação da revisão de No-Show
global class RevisaoDeNoShowController {

    @InvocableMethod 
    public static void iniciar(List<FlowInputs> inputs) {
        try {
            FlowInputs input = inputs.get(0);
            EfetuarReducaoAssinaturaUseCase.ParametroProcesso parametros = input.converterPara();
            new EfetuarReducaoAssinaturaUseCase(parametros).iniciar();
        } 
        catch (Exception e) {
            new Log().excecao(e);
        }
    }

    global class FlowInputs{
        @InvocableVariable (label = 'JSON No-Show' required = true)
        public String jsonNoShow;
    }
}