global class EfetuarReducaoAssinaturaController {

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
        @InvocableVariable (label = 'Id da assinatura' required = true)
        public String assinaturaId;

        @InvocableVariable (label = 'Quantidade de dias alterados' required = true)
        public Integer diasAlterados;

        @InvocableVariable (label = 'Quantidade de dias contratados' required = true)
        public Integer diasContratados;

        @InvocableVariable (label = 'ciclo atual' required = true)
        public Integer cicloAtual;
        
        @InvocableVariable (label = 'Total ciclos' required = true)
        public Integer totalCiclos;

        @InvocableVariable (label = 'Multa não compensatória' required = true)
        public Decimal multaNaoCompensatoria;

        @InvocableVariable (label = 'Multa permanência mínima' required = true)
        public Decimal multaPermanenciaMinima;

        @InvocableVariable (label = 'Crédito' required = true)
        public Decimal credito;

        @InvocableVariable (label = 'Nova mensalidade' required = true)
        public Decimal novaMensalidade;

        @InvocableVariable (label = 'Novo valor total' required = true)
        public Decimal novoValorTotal;

        @InvocableVariable (label = 'ID do caso' required = true)
        public String casoId;

        @InvocableVariable (label = 'Tipo de Redução' required = true)
        public String tipoReducao;

        @InvocableVariable (label = 'Valor pago' required = true)
        public Decimal valorPago;

        @InvocableVariable (label = 'Ciclos pagos' required = true)
        public Integer ciclosPagos;

        public EfetuarReducaoAssinaturaUseCase.ParametroProcesso converterPara(){
            EfetuarReducaoAssinaturaUseCase.ParametroProcesso parametros = new EfetuarReducaoAssinaturaUseCase.ParametroProcesso();
            parametros.assinaturaId = assinaturaId;
            parametros.diariasAlteradas = diasAlterados;
            parametros.diariasContratadas = diasContratados;
            parametros.cicloAtual = cicloAtual;
            parametros.totalCiclos = totalCiclos;
            parametros.multaNaoCompensatoria = multaNaoCompensatoria;
            parametros.multaPermanenciaMinima = multaPermanenciaMinima;
            parametros.credito = credito;
            parametros.novaMensalidade = novaMensalidade;
            parametros.novoValorTotal = novoValorTotal;
            parametros.casoId = casoId;
            parametros.tipoReducao = tipoReducao;
            parametros.processoAprovacao = false;
            parametros.valorPago = valorPago;
            parametros.ciclosPagos = ciclosPagos;

            return parametros;
        }
    }
}