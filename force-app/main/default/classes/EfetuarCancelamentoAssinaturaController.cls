/**
 * @Author: Bruno Pereira
 * @Descrição: inicio doprocesso de 
 *             cancelamento de Assinaturas.
 * @Data: 10/03/2022
 */
global class EfetuarCancelamentoAssinaturaController {
	public static final String SUCESSO = 'Sucesso';
	public static final String FALHA = 'Falha';
    public static List<String> resultado = new List<String>();
    
    @InvocableMethod
    public static List<String> iniciar(List<FlowInputs> inputs) {
        try{
            List<EfetuarCancelamentoAssinaturaUseCase.ParametrosProcesso> parametros = new List<EfetuarCancelamentoAssinaturaUseCase.ParametrosProcesso>();
        	for(EstruturaCancelamento estrutura : inputs[0].estruturaCancelamentoList){
            	EfetuarCancelamentoAssinaturaUseCase.ParametrosProcesso parametro =  estrutura.converterPara();
            	parametros.add(parametro);
        	}	
        	new EfetuarCancelamentoAssinaturaUseCase(parametros).iniciar();
            resultado.add(SUCESSO);
            return resultado;
        }catch(Exception ex) {
            new Log().excecao(ex);
            resultado.add(FALHA);
			return resultado;
        }

    }

    global class FlowInputs {
        @InvocableVariable
        public List<EstruturaCancelamento> estruturaCancelamentoList;
        }
}