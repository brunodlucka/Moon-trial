public class EfetuarDescontoManualAssController {
    public static final String SUCESSO = 'sucesso';
    public static final String FALHA = 'falha';
 	
    @InvocableMethod
    public static List<FlowOutput> iniciar(List<FlowInput> inputs) { 
        try{
            EfetuarDescontoManualAssUseCase.Parametros paramUseCase = inputs.get(0).montarParametros();
            new EfetuarDescontoManualAssUseCase(paramUseCase).iniciar();
        }catch(Exception ex) {
            new Log().excecao(ex);
            System.debug('excecão ex >>>'+ex.getMessage());
            return new List<FlowOutput>{new FlowOutput().falha()};
        }
        return new List<FlowOutput>{new FlowOutput().sucesso()};
    }
    
    public class FlowInput {
        @InvocableVariable
        public String idAssinatura;
        @InvocableVariable
        public String idCaso;
        @InvocableVariable
        public String idCartaDeCredito;
        @InvocableVariable
        public Decimal valorCartaCredito;
        @InvocableVariable
        public Decimal valorProximaMensalidade;
        @InvocableVariable
        public Integer ciclosDescontados;
        
        public EfetuarDescontoManualAssUseCase.Parametros montarParametros() {
            EfetuarDescontoManualAssUseCase.Parametros param = new EfetuarDescontoManualAssUseCase.Parametros();
            param.ciclosDescontados = ciclosDescontados;
            param.idAssinatura = IdAssinatura;
            param.idCaso = IdCaso;
            param.idCartaDeCredito = IdCartaDeCredito;
            param.valorCartaCredito = valorCartaCredito;
            param.valorProximaMensalidade = valorProximaMensalidade;
            return param;
        }
    }
    
    public class FlowOutput {
        @InvocableVariable
        public String status;
        
        public FlowOutput falha() {
            status = FALHA; 
            return this;
        }
        
        public FlowOutput sucesso() {
            status = SUCESSO; 
            return this;
        }
    }
}