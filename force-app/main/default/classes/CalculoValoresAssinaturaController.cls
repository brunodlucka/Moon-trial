/**
 * @Author: Gabriel Magelo
 * @Descrição: Calculo de Valores das Assinaturas Selecionadas
 *             CalculoValoresAssinaturaController
 * @Data: 10/03/2022
 */

global without sharing class CalculoValoresAssinaturaController {
    private static final String REDUCAO = 'REDUCAO';
    private static final String DOWNGRADE = 'DOWNGRADE';
    private static final String UPGRADE = 'UPGRADE';

    @InvocableMethod
    public static List<FlowOutputs> calcular(List<FlowInputs> inputs) {
        List<FlowOutputs> flowOutputs = new List<FlowOutputs>();
        FlowOutputs flowOutput = new FlowOutputs();
        FlowInputs input = inputs.get(0);
        SBQQ__Subscription__c assinatura = new SubscriptionRepository().obterPorId(input.assinaturaId);

        try {

            AssinaturaVindiCallout assinaturaCallout = new AssinaturaVindiCallout();
            
            String assinaturaVindiId = assinatura?.SBQQ__Account__r?.Id_Assinatura_Vindi__c;
            String productItemVindiId = assinatura?.SBQQ__OriginalQuoteLine__r?.IdVindiItemAssinatura__c;

            if (String.isEmpty(assinaturaVindiId)) { throw new GenericException('Não foi possível obter o Id Assinatura Vindi da conta.'); }

            if (String.isEmpty(productItemVindiId)) { throw new GenericException(String.format('Não foi possível obter o Id Vindi Item da assinatura [{0}].', 
                                                                                    new List<String> { assinatura.Name })); }

            AssinaturaVindiCallout.ProductItemResponse response = assinaturaCallout.obterProductItems(assinaturaVindiId);
            AssinaturaVindiCallout.ProductItem productItem = response.obterProductItem(productItemVindiId);

            if (productItem == null) { 
                throw new GenericException(String.format('O Id Vindi Item [{0}] da assinatura [{1}] não foi encontrado na Vindi.', 
                                            new List<String> { productItemVindiId, assinatura.Name }));
            }

            CalculadoraValoresAssinaturaUseCase calculadora;
           
            if(REDUCAO.equalsIgnoreCase(input.tipoOperacao)) {
                calculadora  = new CalculadoraReducaoAssinaturaUseCase(assinatura, input.diasAlterados, productItem.cycles, productItem.uses);
            }else if(DOWNGRADE.equalsIgnoreCase(input.tipoOperacao)) {
                calculadora = new CalculadoraDowngradeAssinaturaUseCase(assinatura, input.diasAlterados, productItem.cycles, productItem.uses, input.valorProdutoDowngrade);
            }else if(UPGRADE.equalsIgnoreCase(input.tipoOperacao)) {
                calculadora = new CalculadoraUpgradeAssinaturaUseCase(assinatura, input.diasAlterados, productItem.cycles, productItem.uses, input.valorProdutoUpgrade);
            }

            if (input.isentarMultaPermanenciaMinima) { calculadora.isentarMultaPermanenciaMinima(); }
            if (input.isentarMultaNaoCompensatoria) { calculadora.isentarMultaNaoCompensatoria(); }
            if (input.isentarMultaAdesao != null && input.isentarMultaAdesao) { calculadora.isentarMultaAdesao(); }

            CalculadoraValoresAssinaturaUseCase.Resultado resultado = calculadora.calcular();

            resultado.possuifaturasEmAberto = consultarFaturasEmAberto(assinatura?.SBQQ__Account__r?.Id_Vindi__c);

            flowOutput.converterDo(resultado);
            flowOutputs.add(flowOutput);

            assinaturaCallout.salvarLogs(null);
        } catch (Exception e) {
            Log log = new Log();
            log.excecaoSemSalvar(e);
            log.setContaId(assinatura?.SBQQ__Account__c);
            log.salvar();
        }
        return flowOutputs;
    }

    public static Boolean consultarFaturasEmAberto(String idClienteVindi){
        FaturaVindiCallout faturaVindiCallout = new FaturaVindiCallout();
        faturaVindiCallout.BillResponse billResponse = faturaVindiCallout.consultarFaturasEmAberto(idClienteVindi);

        return billResponse?.bills?.size() > 0;
    }

    global class FlowInputs {
        @InvocableVariable
        public String assinaturaId;//Id da Assinatura

        @InvocableVariable
        public Integer diasAlterados;//Diarias Nao Utilizadas

        @InvocableVariable
        public String tipoOperacao;//Cancelamento

        @InvocableVariable
        public Boolean isentarMultaNaoCompensatoria; //Caixa Tela

        @InvocableVariable
        public Boolean isentarMultaPermanenciaMinima;//Caixa Tela

        // específico cancelamento
        @InvocableVariable
        public Integer numAssinaturasAtivas;//ContadorAssAtivas

        @InvocableVariable
        public Boolean isentarMultaAdesao;//Caixa Tela

        @InvocableVariable
        public Date dataAtivacaoContratoPai;//Data Inicio
        // específico cancelamento

        // específico downgrade
        @InvocableVariable
        public Decimal valorProdutoDowngrade;
        // específico downgrade

        // específico upgrade
        @InvocableVariable
        public Decimal valorProdutoUpgrade;
        // específico upgrade

    }

    global class FlowOutputs {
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

        @InvocableVariable (label = 'Saldo devedor' required = false)
        public Decimal saldoDevedor;

        // específico downgrade e upgrade
        @InvocableVariable (label = 'Nova mensalidade plano atual')
        public Decimal novaMensalidadePlanoAtual;
        // específico downgrade e upgrade

        // específico downgrade
        @InvocableVariable (label = 'Mensalidade plano de downgrade')
        public Decimal mensalidadePlanoDowngrade;
        // específico downgrade

        // específico upgrade
        @InvocableVariable (label = 'Mensalidade plano de upgrade')
        public Decimal mensalidadePlanoUpgrade;
        // específico upgrade

        // específico cancelamento
        @InvocableVariable (label = 'Valor pago do plano a cancelar')
        public Decimal valorPago;

         @InvocableVariable (label = 'Quantidade de ciclos pagos do plano a cancelar')
         public Decimal ciclosPagos;

         @InvocableVariable (label = 'Saldo final')
         public Decimal saldoFinal;

         @InvocableVariable (label = 'Multa de Adesão')
         public Decimal multaAdesao;

         @InvocableVariable (label = 'Débitos pendentes')
         public Decimal debitosPendentes;

         @InvocableVariable (label = 'Ids das multas em aberto na Vindi')
         public List<String> idsMultasEmAberto;

         @InvocableVariable (label = 'Possui faturas em aberto na Vindi')
         public Boolean possuifaturasEmAberto;
         // específico cancelamento

        public void converterDo(CalculadoraValoresAssinaturaUseCase.Resultado resultado) {
            this.cicloAtual = resultado.cicloAtual;
            this.totalCiclos = resultado.totalCiclos;
            this.multaNaoCompensatoria = resultado.multaNaoCompensatoria;
            this.multaPermanenciaMinima = resultado.multaPermanenciaMinima;
            this.credito = resultado.credito;
            this.novaMensalidade = resultado.novaMensalidade;
            this.novoValorTotal = resultado.novoValorTotal;
            this.saldoDevedor = resultado.saldoDevedor;
            this.possuifaturasEmAberto = resultado.possuifaturasEmAberto;

            // específico downgrade e upgrade
            this.novaMensalidadePlanoAtual = resultado.novaMensalidadePlanoAtual;
            // específico downgrade e upgrade

            // específico downgrade
            this.mensalidadePlanoDowngrade = resultado.mensalidadePlanoDowngrade;
            // específico downgrade

            // específico upgrade
            this.mensalidadePlanoUpgrade = resultado.mensalidadePlanoUpgrade;
            // específico upgrade

            // específico cancelamento
            this.valorPago = resultado.valorPago;
            this.ciclosPagos = resultado.ciclosPagos;
            this.saldoFinal = resultado.saldoFinal;
            this.multaAdesao = resultado.multaAdesao;
            this.debitosPendentes = resultado.debitosPendentes;
            this.idsMultasEmAberto = resultado.idsMultasEmAberto;
            // específico cancelamento
        }
    }
}