/**
 * @Author: Gabriel Oliveira
 * @Descrição: Controller responsável pela comunicação com o Flow para downgrade de Assinatura na Vindi
 * @Data: 20/12/2021
 */

global class DowngradeAssinaturaVindiController {

    @InvocableMethod
    public static void iniciar (List<FlowInputs> inputs) {
        try {
            FlowInputs input = inputs.get(0);
            DowngradeAssinaturaVindiUseCase.ParametrosProcesso parametros = input.converterPara();

            new DowngradeAssinaturaVindiUseCase(parametros).iniciar();

        } catch (Exception e) {
            new Log().excecao(e);
        }
    }

    global class FlowInputs {
        @InvocableVariable (label = 'Id da assinatura' required = true)
        public String assinaturaId;

        @InvocableVariable (label = 'Id da nova assinatura downgrade' required = true)
        public String idNovaAssinaturaDowngrade;

        @InvocableVariable (label = 'Mensalidade da nova assinatura downgrade' required = true)
        public Decimal mensalidadePlanoDowngrade;

        @InvocableVariable (label = 'Id da linha de cotação da multa' required = true)
        public String idLinhaCotacaoProdutoMulta;

        @InvocableVariable (label = 'Multa não compensatória' required = true)
        public Decimal multaNaoCompensatoria;

        @InvocableVariable (label = 'Multa permanência mínima' required = true)
        public Decimal multaPermanenciaMinima;

        @InvocableVariable (label = 'ciclo atual' required = true)
        public Integer cicloAtual;

        @InvocableVariable (label = 'Total ciclos' required = true)
        public Integer totalCiclos;

        @InvocableVariable (label = 'Crédito' required = true)
        public Decimal credito;
        
        @InvocableVariable (label = 'Diarias Alteradas' required = true)
        public Integer diariasAlteradas;
        
        @InvocableVariable( label = 'Valor de Lista do Produto' )
        public Decimal valorListaProduto;

        public DowngradeAssinaturaVindiUseCase.ParametrosProcesso converterPara() {
            DowngradeAssinaturaVindiUseCase.ParametrosProcesso parametros = new DowngradeAssinaturaVindiUseCase.ParametrosProcesso();
            parametros.assinaturaId = assinaturaId;
            parametros.idNovaAssinaturaDowngrade = idNovaAssinaturaDowngrade;
            parametros.mensalidadePlanoDowngrade = mensalidadePlanoDowngrade;
            parametros.idLinhaCotacaoProdutoMulta = idLinhaCotacaoProdutoMulta;
            parametros.multaNaoCompensatoria = multaNaoCompensatoria;
            parametros.multaPermanenciaMinima = multaPermanenciaMinima;
            parametros.cicloAtual = cicloAtual;
            parametros.totalCiclos = totalCiclos;
            parametros.credito = credito;
            parametros.diariasAlteradas = diariasAlteradas;
			parametros.valorListaProduto = valorListaProduto;
            return parametros;
        }
    }
}