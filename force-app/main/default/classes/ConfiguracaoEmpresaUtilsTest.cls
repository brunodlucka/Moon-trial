@isTest
public class ConfiguracaoEmpresaUtilsTest {
    @TestSetup
    static void setup () {
        Map<String, String> mapaDeConfiguracoes = new Map<String, String>{
            'ChavePublicaVindi' => 'abcd',
            'EnpointTokenizacaoVindi' => 'www.tokenvindi.com.br',
            'DiasArmazenamentoLog' => '60',
            'PlanId' => '63984',
            'ConsultaAdimplenciaDias' => '4' ,
            'IdMetodoPagamento' => '6236' ,
            'MinutosValidadeToken' => '5' ,
            'DiferencaValorConversaoDiarias' => '5' ,
            'CodigoParceiroPedidoCompra' => 'C0001315',
            'CodigoHotelNaoConveniado' => 'H0000121',
            'CriarOppRenovacaoSchedulerBatchSize' => '40',
            'CriarQuoteRenovacaoSchedulerBatchSize' => '40',
            'GanharOppRenovacaoSchedulerBatchSize' => '10',
            'TentativaConsultaCartaoCredito' => '5',
            'TentativaConsultaCartaoDebito' => '1',
            'QtdDiasParaBuscarCasosFinalizados' => '15',
            'QtdDiasParaBuscarOportunidadesFechadas' => '5',
            'LimiteDeCasosDeCobrancaAberto' => '4',
            'LimiteDeVencimentoDaFaturaMaisAntiga' => '105',
            'DiasParaCompensacaoBoleto' => '4',
            'Remetente' => 'naoresponda@empresa.com.br',
            'AssuntoDoEmailDeBoletos' => '[Montreal Viagens] Segunda via de boleto',
            'AssuntoEmailExtratoFinanceiro' => '[Montreal Viagens] Extrato financeiro',
            'AssuntoDoEmailDeProtocolo' => '[Montreal Viagens] Protocolo',
            'TargetOmnibees' => 'Test',
            'BatchInternationalStates' => '4',
            'BatchInternationalHotels' => '2',
            'QtdMaximaDeHoteisPorPagina' => '50',
            'PercentualMultaNaoCompensatoria' => '0.3',
            'LimiteMáximoDeCheckIn' => '90',
            'LimiteMáximoDeCheckOut' => '30',
            'DiasParaConsultarCheckOutReserva' => '1',
            'ISOCountry' => 'BRA',
            'CodigoOptanteBradesco' => '271187',
            'DiasParaConsultaBoleto' => '30',
            'ConsultaHorasCompensacaoBancaria' => '48',
            'DiasOportunidadePendente' => '5'
        };

        List<Empresa__c> listaDeConfiguracoesDaEmpresa = new List<Empresa__c>();

        for (String nome : mapaDeConfiguracoes.keySet()) {
            String valor = mapaDeConfiguracoes.get(nome);

            Empresa__c configuracaoDaEmpresa = new Empresa__c();

            configuracaoDaEmpresa.Name = nome;
            configuracaoDaEmpresa.Valor__c = valor;

            listaDeConfiguracoesDaEmpresa.add(configuracaoDaEmpresa);
        }

        insert listaDeConfiguracoesDaEmpresa;
    }

    @isTest
    public static void validarConfigs() {
        System.assertEquals(30, ConfiguracaoEmpresaUtils.obterDiasParaConsultaBoleto());
        System.assertEquals('TAXADEADESAO', ConfiguracaoEmpresaUtils.PRODUTO_TAXA_ADESAO);
        System.assertEquals('TAXASADMINISTRATIVO', ConfiguracaoEmpresaUtils.PRODUTO_TAXA_ADMINITRATIVO);
        System.assertEquals('abcd', ConfiguracaoEmpresaUtils.obterChavePublicaVindi());
        System.assertEquals('www.tokenvindi.com.br', ConfiguracaoEmpresaUtils.obterEndpointTokenizacaoVindi());
        System.assertEquals(60 , ConfiguracaoEmpresaUtils.obterDiasArmazenamentoLog());
        System.assertEquals(Test.getStandardPricebookId(), ConfiguracaoEmpresaUtils.obterStandardPricebookId());
        System.assertEquals(63984, ConfiguracaoEmpresaUtils.obterPlanIdVindi());
        System.assertEquals(4, ConfiguracaoEmpresaUtils.obterDiaParaConsultarAdimplencia());
        System.assertEquals(6236, ConfiguracaoEmpresaUtils.obterIdMetodoPagamento());
        System.assertEquals(5, ConfiguracaoEmpresaUtils.obterMinutosValidadeToken());
        System.assertEquals('5', ConfiguracaoEmpresaUtils.obterDiferencaValorConversao());
        System.assertEquals('C0001315', ConfiguracaoEmpresaUtils.obterCodigoParceiroPedidoCompra());
        System.assertEquals('H0000121', ConfiguracaoEmpresaUtils.obterCodigoParaHotelNaoConveniado());
        System.assertEquals(40, ConfiguracaoEmpresaUtils.obterBatchSizeCriacaoDeOppRenovacaoScheduler());
        System.assertEquals(40, ConfiguracaoEmpresaUtils.obterBatchSizeCriacaoSBQQQuoteRenovacaoScheduler());
        System.assertEquals(10, ConfiguracaoEmpresaUtils.obterBatchSizeGanharOppRenovacaoScheduler());
        System.assertEquals(5, ConfiguracaoEmpresaUtils.tentativaDeConsultaWebHookCartaoCredito());
        System.assertEquals(1, ConfiguracaoEmpresaUtils.tentativaDeConsultaWebHookDebitoConta());
        System.assertEquals(15, ConfiguracaoEmpresaUtils.obterDiasParaBuscarCasosFinalizados());
        System.assertEquals(5, ConfiguracaoEmpresaUtils.obterDiasParaBuscarOportunidadesFechadas());
        System.assertEquals(4, ConfiguracaoEmpresaUtils.obterLimiteNumeroDeCasosCobrancaEmAberto());
        System.assertEquals(105, ConfiguracaoEmpresaUtils.obterTempoDoLimiteVencimentoDaFaturaMaisAntiga());
        System.assertEquals(4, ConfiguracaoEmpresaUtils.obterDiasParaCompensacaoBoleto());
        System.assertEquals(48, ConfiguracaoEmpresaUtils.obterHorasParaCompensacaoBancaria());
        System.assertEquals('naoresponda@empresa.com.br', ConfiguracaoEmpresaUtils.obterRemetente());
        System.assertEquals('[Montreal Viagens] Segunda via de boleto', ConfiguracaoEmpresaUtils.obterAssuntoDoEmailDeBoletos());
        System.assertEquals('[Montreal Viagens] Extrato financeiro', ConfiguracaoEmpresaUtils.obterAssuntoDoEmailDeExtratoFinanceiro());
        System.assertEquals('[Montreal Viagens] Protocolo', ConfiguracaoEmpresaUtils.obterAssuntoDoEmailDeProtocolo());
        System.assertEquals('Test', ConfiguracaoEmpresaUtils.obterTargetOmnibees());
        System.assertEquals(4, ConfiguracaoEmpresaUtils.obterBatchSizeInternationalStates());
        System.assertEquals(2, ConfiguracaoEmpresaUtils.obterBatchSizeInternationalHotels());
        System.assertEquals(50, ConfiguracaoEmpresaUtils.obterQuantidadeMaximaDeHoteisPorPagina());
        System.assertEquals(0.3, ConfiguracaoEmpresaUtils.obterPercentualMultaNaoCompensatoria());
        System.assertEquals(90, ConfiguracaoEmpresaUtils.obterLimiteMaximoCheckIn());
        System.assertEquals(30, ConfiguracaoEmpresaUtils.obterLimiteMaximoCheckOut());
        System.assertEquals(1, ConfiguracaoEmpresaUtils.obterDiasParaVerificarAsReservas());
        System.assertEquals('BRA', ConfiguracaoEmpresaUtils.obterIsoCountry());
        System.assertNotEquals(null, ConfiguracaoEmpresaUtils.obterConfigEmpresaCodigoOptanteBradesco());
        System.assertEquals('BRA', ConfiguracaoEmpresaUtils.obterIsoCountry());
        System.assertEquals(5, ConfiguracaoEmpresaUtils.obterDiasOportunidadePendente());
    }
}