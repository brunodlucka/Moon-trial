/**
 * @Author: Gabriel Magelo
 * @Descrição: Calculo de Valores das Assinaturas Selecionadas
 *             CalculoValoresAssinaturaController
 * @Data: 10/03/2022
 */

 global without sharing class CalculoValoresAssinaturaController {
    private static final String REDUCAO = 'REDUCAO';
    private static final String DOWNGRADE = 'DOWNGRADE';
<<<<<<< HEAD
    private static final String UPGRADE = 'UPGRADE';
=======
    private static final String UPGRADE = 'UPGRADE';    
>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65

    @InvocableMethod
    public static List<FlowOutputs> calcular(List<FlowInputs> inputs) {

        List<FlowOutputs> flowOutputsList = new List<FlowOutputs>();
        FlowOutputs flowOutputs = new FlowOutputs();
        FlowInputs flowInputs = inputs.get(0);
        SBQQ__Subscription__c assinatura = new SubscriptionRepository().obterPorId(flowInputs.assinaturaId);

<<<<<<< HEAD
=======
         Log log = new Log();

>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65
        try {
            String mensagemErro;
            
            String assinaturaVindiId = assinatura?.SBQQ__Account__r?.Id_Assinatura_Vindi__c;
            String productItemVindiId = assinatura?.SBQQ__OriginalQuoteLine__r?.IdVindiItemAssinatura__c;
<<<<<<< HEAD
            
=======

>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65
            if (String.isEmpty(assinaturaVindiId)) { 
                mensagemErro = 'Não foi possível obter o Id Assinatura Vindi da conta.';
                throw new GenericException(mensagemErro); 
            }
            
            if (String.isEmpty(productItemVindiId)) {
                mensagemErro =  'Não foi possível obter o Id Vindi Item da assinatura [{0}].';
                throw new GenericException(String.format(mensagemErro, new List<String> { assinatura.Name })); 
            }
            
            AssinaturaVindiCallout assinaturaCallout = new AssinaturaVindiCallout();
            AssinaturaVindiCallout.ProductItemResponse response = assinaturaCallout.obterProductItems(assinaturaVindiId);
            
            AssinaturaVindiCallout.ProductItem productItem = response.obterProductItem(productItemVindiId);

            if (productItem == null) { 
                mensagemErro = 'O Id Vindi Item [{0}] da assinatura [{1}] não foi encontrado na Vindi.';
                throw new GenericException(String.format(mensagemErro, new List<String> { productItemVindiId, assinatura.Name }));
            }
<<<<<<< HEAD
=======

            CalcularPeriodosConsumadosUseCase calcularPeriodosConsumadosUseCase = new CalcularPeriodosConsumadosUseCase(log, assinaturaVindiId, productItem);

            if (calcularPeriodosConsumadosUseCase.existePeriodoAbertoNaoFaturado()) {
                mensagemErro = 'A assinatura possui período aberto não faturado';
                throw new GenericException(String.format(mensagemErro, new List<String> { productItemVindiId, assinatura.Name }));               
            }

            productItem = calcularPeriodosConsumadosUseCase.calcular();
>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65

            CalculadoraValoresAssinaturaUseCase calculadora;
           
            if(flowInputs.tipoOperacao == REDUCAO) {
                calculadora  = new CalculadoraReducaoAssinaturaUseCase(assinatura, flowInputs.diasAlterados, productItem);
            }else if(flowInputs.tipoOperacao == DOWNGRADE) {
                calculadora = new CalculadoraDowngradeAssinaturaUseCase(assinatura, flowInputs.diasAlterados, productItem.cycles, productItem.uses, flowInputs.valorProdutoDowngrade);
            }else if(flowInputs.tipoOperacao == UPGRADE) {
                calculadora = new CalculadoraUpgradeAssinaturaUseCase(assinatura, flowInputs.diasAlterados, productItem.cycles, productItem.uses, flowInputs.valorProdutoUpgrade);
            }

            if (flowInputs.isentarMultaPermanenciaMinima) { 
                calculadora.isentarMultaPermanenciaMinima(); 
            }
            
            if (flowInputs.isentarMultaNaoCompensatoria) { 
                calculadora.isentarMultaNaoCompensatoria(); 
            }
            
            if (flowInputs.isentarMultaAdesao == true) { 
                calculadora.isentarMultaAdesao(); 
            }

            CalculadoraValoresAssinaturaUseCase.Resultado resultado = calculadora.calcular();

            flowOutputs.converterDo(resultado);
            flowOutputsList.add(flowOutputs);

            if (flowInputs.processoAprovacao == null || !flowInputs.processoAprovacao) { assinaturaCallout.salvarLogs(null); }
<<<<<<< HEAD
        } catch (Exception e) {
            Log log = new Log();
            log.excecaoSemSalvar(e);
            log.setContaId(assinatura?.SBQQ__Account__c);
            log.salvar();
        }
=======

        } catch (AuraHandledException e) {
            throw e;
        } catch (Exception e) {
            log.excecaoSemSalvar(e);
            log.setContaId(assinatura?.SBQQ__Account__c);
            log.salvar();

            if (!Test.isRunningTest()) {
                AuraHandledException ex = new AuraHandledException(e.getMessage());
                ex.setMessage(e.getMessage());
                throw ex;                
            }
        }

>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65
        return flowOutputsList;
    }

    global class FlowInputs {
        @InvocableVariable
        public String assinaturaId;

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

        @InvocableVariable
        public Boolean processoAprovacao;

    }

    global class FlowOutputs {
        @InvocableVariable (label = 'ciclo atual' required = true)
        public Integer cicloAtual;
        
        @InvocableVariable (label = 'Total ciclos' required = true)
        public Integer totalCiclos;

        @InvocableVariable (label = 'Multa não compensatória' required = true)
        public Decimal multaNaoCompensatoria;

        @InvocableVariable (label = 'Multa não compensatória isentada' required = true)
        public Decimal multaNaoCompensatoriaIsentada;

        @InvocableVariable (label = 'Multa permanência mínima' required = true)
        public Decimal multaPermanenciaMinima;

        @InvocableVariable (label = 'Crédito' required = true)
        public Decimal credito;

        @InvocableVariable (label = 'Nova mensalidade' required = true)
        public Decimal novaMensalidade;

        @InvocableVariable (label = 'Novo valor total' required = true)
        public Decimal novoValorTotal;
        
        @InvocableVariable (label = 'Valor mensal' required = true)
        public Decimal valorMensal;
        
        @InvocableVariable (label = 'Valor total' required = true)
        public Decimal valorTotal;
        
        @InvocableVariable (label = 'Saldo devedor' required = false)
        public Decimal saldoDevedor;
        
        @InvocableVariable (label = 'Valor total faturas em aberto')
        public Decimal valorTotalFaturasEmAberto;
        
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

        @InvocableVariable (label = 'Total de créditos restantes')
        public Decimal totalCreditoRestante;

        @InvocableVariable (label = 'Total de débitos restantes')
        public Decimal totalDebitoRestante;

        @InvocableVariable (label = 'Nova mensalidade bruto')
        public Decimal novaMensalidadeBruto;

        // específico cancelamento 

        public void converterDo(CalculadoraValoresAssinaturaUseCase.Resultado resultado) {
            this.cicloAtual = resultado.cicloAtual;
            this.totalCiclos = resultado.totalCiclos;
            this.multaNaoCompensatoria = resultado.multaNaoCompensatoria;
            this.multaNaoCompensatoriaIsentada = resultado.multaNaoCompensatoriaIsentada;
            this.multaPermanenciaMinima = resultado.multaPermanenciaMinima;
            this.credito = resultado.credito;
            this.novaMensalidade = resultado.novaMensalidade;
            this.novoValorTotal = resultado.novoValorTotal;
            this.saldoDevedor = resultado.saldoDevedor;
            this.valorTotalFaturasEmAberto = resultado.valorTotalFaturasEmAberto;
            this.valorTotal = resultado.valorTotal;
            this.valorMensal = resultado.valorMensal;

            this.totalCreditoRestante = resultado.totalCreditoRestante;
            this.totalDebitoRestante = resultado.totalDebitoRestante;
            this.novaMensalidadeBruto = resultado.novaMensalidadeBruto;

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