public class ConfiguracaoEmpresaUtils {
    public static final String DIAS_PARA_CONSULTA_BOLETO = 'DiasParaConsultaBoleto';
    public static final String PRODUTO_TAXA_ADESAO = 'TAXADEADESAO';
    public static final String PRODUTO_TAXA_CONVERSAO = 'TAXACONVERSAO';
    public static final String PRODUTO_TAXA_ADMINITRATIVO = 'TAXASADMINISTRATIVO';
    public static final String PRODUTO_TAXA_PRORROGACAO = 'TAXAPRORROGACAO';
    public static final String PRODUTO_MULTA = 'MULTA';
    private static final String CHAVE_PUBLICA_VINDI = 'ChavePublicaVindi';
    private static final String ENDPOINT_TOKENIZACAO = 'EnpointTokenizacaoVindi';
    private static final String DIAS_ARMAZENAMENTO_LOG = 'DiasArmazenamentoLog';
    private static final String DIAS_INATIVIDADE_FINALIZACAO_AUTOMATICA_CASO = 'DiasInatividadeParaFinalizacaoAutCaso';
    private static final String DIFERENCA_CONVERSAO = 'DiferencaValorConversaoDiarias';
    private static final String MINUTOS_VALIDADE_TOKEN = 'MinutosValidadeToken';
    private static final String LIMITE_CASOS_DE_COBRANCA_ABERTO = 'LimiteDeCasosDeCobrancaAberto';
    private static final String LIMITE_VENCIMENTO_DA_FATURA_MAIS_ANTIGA = 'LimiteDeVencimentoDaFaturaMaisAntiga';
    private static final String LIMITE_MAXIMO_DE_CHECK_IN = 'LimiteMáximoDeCheckIn';
    private static final String LIMITE_MAXIMO_DE_CHECK_OUT = 'LimiteMáximoDeCheckOut';
    private static final String DIAS_BUSCAR_CASOS_FINALIZADOS = 'QtdDiasParaBuscarCasosFinalizados';
    private static final String DIAS_BUSCAR_OPORTUNIDADES_FECHADAS = 'QtdDiasParaBuscarOportunidadesFechadas';
    private static final String PLAN_ID_VINDI = 'PlanId';
    private static final String CONSULTA_ADIMPLENCIA_DIAS = 'ConsultaAdimplenciaDias';
    private static final String CONSULTA_HORAS_COMPENSACAO_BANCARIA = 'ConsultaHorasCompensacaoBancaria';
    private static final String DIAS_PARA_COMPENSACAO_BOLETO = 'DiasParaCompensacaoBoleto';
    private static final String TENTATIVA_CONSULTA_CREDITO_WEBHOOK = 'TentativaConsultaCartaoCredito';
    private static final String TENTATIVA_CONSULTA_DEBITO_WEBHOOK = 'TentativaConsultaCartaoDebito';
    private static final String ID_METODO_PAGAMENTO = 'IdMetodoPagamento';
    private static final Integer UM_ANO = 360;
    private static final String CRIAR_OPP_RENOVACAO_SCHEDULER_BATCH_SIZE = 'CriarOppRenovacaoSchedulerBatchSize';
    private static final String CRIAR_COTACAO_RENOVACAO_SCHEDULER_BATCH_SIZE = 'CriarQuoteRenovacaoSchedulerBatchSize';
    private static final String GANHAR_OPP_RENOVACAO_SCHEDULER_BATCH_SIZE = 'GanharOppRenovacaoSchedulerBatchSize';
    private static final String CODIGO_PARCEIRO = 'CodigoParceiroPedidoCompra';
    private static final String CODIGO_HOTEL_NAO_CONVENIADO = 'CodigoHotelNaoConveniado';
    private static final String REMETENTE = 'Remetente';
    private static final String ASSUNTO_DO_EMAIL_DE_BOLETOS = 'AssuntoDoEmailDeBoletos';
    private static final String ASSUNTO_DO_EMAIL_EXTRATO_FINANCEIRO = 'AssuntoEmailExtratoFinanceiro';
    private static final String ASSUNTO_DO_EMAIL_DE_PROTOCOLO = 'AssuntoDoEmailDeProtocolo';
    private static final String TARGET_OMNIBEES = 'TargetOmnibees';
    private static final String FATOR_PONTUACAO_MONTREAL = 'FatorDePontuacao';
    private static final String ISO_COUNTRY = 'ISOCountry';
    private static final String DIAS_PARA_CONSULTA_DE_RESERVAS = 'DiasParaConsultarCheckOutReserva';
    private static final String BATCH_INTERNATIONAL_STATES_BATCH_SIZE = 'BatchInternationalStates';
    private static final String BATCH_INTERNATIONAL_HOTELS_BATCH_SIZE = 'BatchInternationalHotels';
    private static final String QTD_MAXIMA_DE_HOTEIS_POR_PAGINA = 'QtdMaximaDeHoteisPorPagina';
    private static final String PERCENTUAL_MULTA_NAO_COMPENSATORIA = 'PercentualMultaNaoCompensatoria';
    private static final String CODIGO_OPTANTE_BRADESCO = 'CodigoOptanteBradesco';
    private static final String DIAS_OPORTUNIDADE_PENDENTE = 'DiasOportunidadePendente';
    private static final String PRODUTO_MULTA_CANCELAMENTO = 'ProdutoMultaCancelamentoIdVindi';
    private static final String PRODUTO_DIARIAS_UTILIZADAS = 'ProdutoDiariasUtilizadasIdVindi';
    private static final String PRODUTO_CREDITO_VALORPAGO = 'ProdutoCreditoValorPagoIdVindi';
    private static final String LIMITE_CHECKIN_ALTERNATIVO = 'LimiteCheckInAlternativo';
    private static final String LIMITE_CHECKOUT_ALTERNATIVO = 'LimiteCheckOutAlternativo';


    public static Integer obterLimiteAlternativoCheckIn(){

        String limiteCheckIn = Empresa__c.getInstance(LIMITE_CHECKIN_ALTERNATIVO)?.Valor__c;

        if(limiteCheckIn != null) return Integer.valueOf(limiteCheckIn);
        return null;
    }

    public static Integer obterLimiteAlternativoCheckOut(){

        String limiteCheckOut = Empresa__c.getInstance(LIMITE_CHECKOUT_ALTERNATIVO)?.Valor__c;

        if(limiteCheckOut != null) return Integer.valueOf(limiteCheckOut);
        return null;
    }

    public static Integer obterDiasArmazenamentoLog(){
        String diasArmazenamento = Empresa__c.getInstance(DIAS_ARMAZENAMENTO_LOG)?.Valor__c;
        if(diasArmazenamento != null) {
            return Integer.valueOf(diasArmazenamento);
        }
        return UM_ANO;
    }

    public static Integer obterDiasInatividadeFinalizacaoAutomaticaCaso(){
        String dias = Empresa__c.getInstance(DIAS_INATIVIDADE_FINALIZACAO_AUTOMATICA_CASO)?.Valor__c;
        if(dias != null) {
            return Integer.valueOf(dias);
        }
        return 5;
    }

    public static Integer obterDiasParaVerificarAsReservas(){
        String diasArmazenamento = Empresa__c.getInstance(DIAS_PARA_CONSULTA_DE_RESERVAS)?.Valor__c;
        if(diasArmazenamento != null) {
            return Integer.valueOf(diasArmazenamento);
        }
        return UM_ANO;
    }

    public static String obterIsoCountry() {
        String ISO_COUNTRY_DEFAULT = 'BRA';
        String isoCountry = Empresa__c.getInstance(ISO_COUNTRY)?.Valor__c;
        return String.isNotBlank(isoCountry) ? isoCountry : ISO_COUNTRY_DEFAULT;
    }

    public static Integer fatorPontuacaoMontreal() {
        return Integer.valueOf(FatorDePontuacao__mdt.getInstance(FATOR_PONTUACAO_MONTREAL).Pontuacao__c);
    }

    public static Integer tentativaDeConsultaWebHookCartaoCredito() {
        return Integer.valueOf(Empresa__c.getInstance(TENTATIVA_CONSULTA_CREDITO_WEBHOOK)?.Valor__c);
    }

    public static Integer tentativaDeConsultaWebHookDebitoConta() {
        return Integer.valueOf(Empresa__c.getInstance(TENTATIVA_CONSULTA_DEBITO_WEBHOOK)?.Valor__c);
    }

    public static Integer obterLimiteNumeroDeCasosCobrancaEmAberto() {
        return Integer.valueOf(Empresa__c.getInstance(LIMITE_CASOS_DE_COBRANCA_ABERTO)?.Valor__c);
    }

    public static Integer obterTempoDoLimiteVencimentoDaFaturaMaisAntiga() {
        return Integer.valueOf(Empresa__c.getInstance(LIMITE_VENCIMENTO_DA_FATURA_MAIS_ANTIGA)?.Valor__c);
    }

    public static Integer obterDiaParaConsultarAdimplencia() {
        return Integer.valueOf(Empresa__c.getInstance(CONSULTA_ADIMPLENCIA_DIAS)?.Valor__c);
    }
    
    public static Integer obterHorasParaCompensacaoBancaria() {
        return Integer.valueOf(Empresa__c.getInstance(CONSULTA_HORAS_COMPENSACAO_BANCARIA)?.Valor__c);
    }

    public static Integer obterDiasParaCompensacaoBoleto() {
        return Integer.valueOf(Empresa__c.getInstance(DIAS_PARA_COMPENSACAO_BOLETO)?.Valor__c);
    }

    public static Integer obterDiasParaConsultaBoleto() {
        return Integer.valueOf(Empresa__c.getInstance(DIAS_PARA_CONSULTA_BOLETO)?.Valor__c);
    }

    public static Integer obterIdMetodoPagamento() {
        return Integer.valueOf(Empresa__c.getInstance(ID_METODO_PAGAMENTO)?.Valor__c);
    }

    public static Integer obterPlanIdVindi() {
        return Integer.valueOf(Empresa__c.getInstance(PLAN_ID_VINDI)?.Valor__c);
    }

    public static String obterChavePublicaVindi() {
        return Empresa__c.getInstance(CHAVE_PUBLICA_VINDI)?.Valor__c;
    }

    public static String obterEndpointTokenizacaoVindi() {
        return Empresa__c.getInstance(ENDPOINT_TOKENIZACAO)?.Valor__c;
    }

    public static String obterDiferencaValorConversao() {
        return Empresa__c.getInstance(DIFERENCA_CONVERSAO)?.Valor__c;
    }

    public static Integer obterMinutosValidadeToken() {
        return Integer.valueOf(Empresa__c.getInstance(MINUTOS_VALIDADE_TOKEN)?.Valor__c);
    }

    public static Integer obterDiasParaBuscarCasosFinalizados() {
        return Integer.valueOf(Empresa__c.getInstance(DIAS_BUSCAR_CASOS_FINALIZADOS)?.Valor__c);
    }

    public static Integer obterDiasParaBuscarOportunidadesFechadas() {
        return Integer.valueOf(Empresa__c.getInstance(DIAS_BUSCAR_OPORTUNIDADES_FECHADAS)?.Valor__c);
    }

    public static String obterStandardPricebookId() {
        if(Test.isRunningTest()){
            return Test.getStandardPricebookId();
        }

        return [select Id from Pricebook2 where isStandard = true limit 1].Id;
    }

    public static Integer obterBatchSizeInternationalStates() {
        return Integer.valueOf(Empresa__c.getInstance(BATCH_INTERNATIONAL_STATES_BATCH_SIZE)?.Valor__c);
    }

    public static Integer obterBatchSizeInternationalHotels() {
        return Integer.valueOf(Empresa__c.getInstance(BATCH_INTERNATIONAL_HOTELS_BATCH_SIZE)?.Valor__c);
    }

    public static Integer obterBatchSizeCriacaoDeOppRenovacaoScheduler() {
        return Integer.valueOf(Empresa__c.getInstance(CRIAR_OPP_RENOVACAO_SCHEDULER_BATCH_SIZE)?.Valor__c);
    }

    public static Integer obterBatchSizeCriacaoSBQQQuoteRenovacaoScheduler() {
        return Integer.valueOf(Empresa__c.getInstance(CRIAR_COTACAO_RENOVACAO_SCHEDULER_BATCH_SIZE)?.Valor__c);
    }

    public static Integer obterBatchSizeGanharOppRenovacaoScheduler() {
        return Integer.valueOf(Empresa__c.getInstance(GANHAR_OPP_RENOVACAO_SCHEDULER_BATCH_SIZE)?.Valor__c);
    }

    public static String obterCodigoParceiroPedidoCompra() {
        return Empresa__c.getInstance(CODIGO_PARCEIRO)?.Valor__c;
    }

    public static String obterCodigoParaHotelNaoConveniado() {
        return Empresa__c.getInstance(CODIGO_HOTEL_NAO_CONVENIADO)?.Valor__c;
    }

    public static String obterRemetente () {
        return Empresa__c.getInstance(REMETENTE)?.Valor__c;
    }

    public static String obterAssuntoDoEmailDeBoletos () {
        return Empresa__c.getInstance(ASSUNTO_DO_EMAIL_DE_BOLETOS)?.Valor__c;
    }

    public static String obterAssuntoDoEmailDeExtratoFinanceiro () {
        return Empresa__c.getInstance(ASSUNTO_DO_EMAIL_EXTRATO_FINANCEIRO)?.Valor__c;
    }

    public static String obterAssuntoDoEmailDeProtocolo () {
        return Empresa__c.getInstance(ASSUNTO_DO_EMAIL_DE_PROTOCOLO)?.Valor__c;
    }

    public static String obterTargetOmnibees () {
        return Empresa__c.getInstance(TARGET_OMNIBEES)?.Valor__c;
    }

    public static Integer obterQuantidadeMaximaDeHoteisPorPagina() {
        return Integer.valueOf(Empresa__c.getInstance(QTD_MAXIMA_DE_HOTEIS_POR_PAGINA)?.Valor__c);
    }

    public static Decimal obterPercentualMultaNaoCompensatoria(){
        return Decimal.valueOf(Empresa__c.getInstance(PERCENTUAL_MULTA_NAO_COMPENSATORIA)?.Valor__c);
    }

    @AuraEnabled(cacheable=true)
    public static Integer obterLimiteMaximoCheckIn(){
        return Integer.valueOf(Empresa__c.getInstance(LIMITE_MAXIMO_DE_CHECK_IN)?.Valor__c);
    }

    @AuraEnabled(cacheable=true)
    public static Integer obterLimiteMaximoCheckOut(){
        return Integer.valueOf(Empresa__c.getInstance(LIMITE_MAXIMO_DE_CHECK_OUT)?.Valor__c);
    }

    public static Empresa__c obterConfigEmpresaCodigoOptanteBradesco() {
        return Empresa__c.getInstance(CODIGO_OPTANTE_BRADESCO);
    }

    public static Integer obterDiasOportunidadePendente() {
        return Integer.valueOf(Empresa__c.getInstance(DIAS_OPORTUNIDADE_PENDENTE)?.Valor__c);
    }

    @AuraEnabled(cacheable=true)
    public static String obterProdutoMultaCancelamentoIdVindi(){
        return Empresa__c.getInstance(PRODUTO_MULTA_CANCELAMENTO)?.Valor__c;
    }

    @AuraEnabled(cacheable=true)
    public static String obterProdutoDiariasUtilizadasIdVindi(){
        return Empresa__c.getInstance(PRODUTO_DIARIAS_UTILIZADAS)?.Valor__c;
    }

    @AuraEnabled(cacheable=true)
    public static String obterProdutoCreditoValorPagoIdVindi(){
        return Empresa__c.getInstance(PRODUTO_CREDITO_VALORPAGO)?.Valor__c;
    }
}