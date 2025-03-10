/**
 * Controller utilizada pelo flow de Downgrade para disparar a criação dos objetos no SF.
 * Autor: Leonardo Barão
 * Data: 05/04/2024
 */
global without sharing class DowngradeAssinaturaController {

    @InvocableMethod
    public static List<FlowOutput> downgradeFlow(List<FlowInput> inputs) {
        List<FlowOutput> flowOutputs = new List<FlowOutput>();
        FlowOutput flowOutput = new FlowOutput();
        Log log = new Log();

        FlowInput input = inputs.get(0);

        try {
            new DowngradeAssinaturaUseCase(input.converter()).executar();
            flowOutput.retorno = true;
        } catch (Exception ex) {
            flowOutput.retorno = false;
            System.debug('Exception DowngradeAssinaturaController: ' + 'Message: ' + ex.getMessage() + ' -> Stack:' + ex.getStackTraceString());
            log.excecaoSemSalvar(ex);
            log.setContaId(input.assinaturaAtual.SBQQ__Account__c);
            log.salvar();
        } finally {
            flowOutputs.add(flowOutput);
        }
        
        return flowOutputs;
    }    

    global class FlowInput {
        @InvocableVariable (label = 'Assinatura atual')
        public SBQQ__Subscription__c assinaturaAtual;

        @InvocableVariable (label = 'PricebookEntry do novo plano')
        public PricebookEntry priceBookEntryNovoPlano;

        @InvocableVariable (label = 'Valor líquido unitário do plano de Downgrade')
        public Decimal valorLiquidoUnitarioPlanoDowngrade;

        @InvocableVariable (label = 'Valor líquido unitário do plano atual alterado')
        public Decimal valorLiquidoUnitarioPlanoAtualAlterado;

        @InvocableVariable (label = 'Diferença valor líquido')
        public Decimal diferencaValorLiquido;

        @InvocableVariable (label = 'Saldo devedor')
        public Decimal saldoDevedor;

        @InvocableVariable (label = 'Crédito')
        public Decimal credito;

        @InvocableVariable (label = 'Multa não compensatória')
        public Decimal multaNaoCompensatoria;

        @InvocableVariable (label = 'Multa de permanência mínima')
        public Decimal multaPermanenciaMinima;

        @InvocableVariable (label = 'Total ciclos novo plano')
        public Integer totalCiclosNovoPlano;

        @InvocableVariable (label = 'Quantidade de diárias que sofreram Downgrade')
        public Integer quantidadeDiariasDowngrade;

        @InvocableVariable (label = 'Diárias restantes não utilizadas do plano atual')
        public Integer diariasRestantesNaoUtilizadasDoPlanoAtual;

        @InvocableVariable (label = 'Diárias restantes contratadas do plano atual')
        public Integer diariasRestantesContratadasDoPlanoAtual;

        @InvocableVariable (label = 'Assinatura escolhida')
        public String assinaturaEscolhida;

        @InvocableVariable (label = 'Id do caso de Downgrade')
        public String idDoCaso;

        @InvocableVariable (label = 'Valor pago da assinatura')
        public Decimal valorPago;

        @InvocableVariable (label = 'Ciclos pagos da assinatura')
        public Integer ciclosPagos;

        @InvocableVariable (label = 'Ciclo atual')
        public Integer cicloAtual;

        @InvocableVariable (label = 'Total de ciclos')
        public Integer totalCiclos;
        
        public DowngradeAssinaturaUseCase.Parametros converter() {
            DowngradeAssinaturaUseCase.Parametros params = new DowngradeAssinaturaUseCase.Parametros();
            params.assinaturaAtual = this.assinaturaAtual;
            params.priceBookEntryNovoPlano = this.priceBookEntryNovoPlano;
            params.valorLiquidoUnitarioPlanoDowngrade = this.valorLiquidoUnitarioPlanoDowngrade;
            params.valorLiquidoUnitarioPlanoAtualAlterado = this.valorLiquidoUnitarioPlanoAtualAlterado;
            params.diferencaValorLiquido = this.diferencaValorLiquido;
            params.saldoDevedor = this.saldoDevedor;
            params.credito = this.credito;
            params.multaNaoCompensatoria = this.multaNaoCompensatoria;
            params.multaPermanenciaMinima = this.multaPermanenciaMinima;
            params.totalCiclosNovoPlano = this.totalCiclosNovoPlano;
            params.quantidadeDiariasDowngrade = this.quantidadeDiariasDowngrade;
            params.diariasRestantesNaoUtilizadasDoPlanoAtual = this.diariasRestantesNaoUtilizadasDoPlanoAtual;
            params.diariasRestantesContratadasDoPlanoAtual = this.diariasRestantesContratadasDoPlanoAtual;
            params.assinaturaEscolhida = this.assinaturaEscolhida;
            params.idDoCaso = this.idDoCaso;
            params.ciclosPagos = this.ciclosPagos;
            params.valorPago = this.valorPago;
            params.cicloAtual = this.cicloAtual;
            params.totalCiclos = this.totalCiclos;
            return params;
        }
    }

    global class FlowOutput {
        @InvocableVariable (label = 'Retorno do processo de Downgrade' required = true)
        public Boolean retorno;
    }
}