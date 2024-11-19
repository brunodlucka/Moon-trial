global without sharing class CalculadoraLimiteDeCreditoController {


    // Método utilizado pelo Flow Oportunidade - Screen Flow - Calcular Limite de Crédito
    @InvocableMethod
    public static List<FlowOutput> executar(List<FlowInput> inputs) {
        List<FlowOutput> outputs = new List<FlowOutput>();
        FlowOutput output = new FlowOutput();

        try {
            FlowInput input = inputs.get(0);

            output.pontuacaoAgregada = calcularPontuacaoAgregada(input);
            output.limiteDeCredito   = obterLimiteDeCredito(output.pontuacaoAgregada, input.limitesDeCredito);
            String carenciaEDetalhes = obterCarenciaEDetalhes(input.scoreGeral, output.limiteDeCredito);
            output.carencia          = carenciaEDetalhes.substringBefore('|');
            output.detalhes          = carenciaEDetalhes.substringAfter('|');

            outputs.add(output);            

        } catch (Exception ex) {
            new Log().excecao(ex);
            output.ocorreuExcecao(ex.getMessage());
            outputs.add(output);
        }

        return outputs;
    }

    private static Decimal calcularPontuacaoAgregada(FlowInput input){

        Integer potencialConsumo = obterPotencialConsumo(input.potencialDeConsumo,input.potencialDeConsumoDePara);

        return ((input.scoreGeral * input.pesoScoreGeral) + (potencialConsumo * input.pesoPotencialDeConsumo) + (input.compra * input.pesoCompra) + (input.pagamento * input.pesoPagamento) +
        (input.relacionados * input.pesoRelacionados) + (input.dispositivo * input.pesoDispositivo)).setScale(2);

    }

    private static Integer obterPotencialConsumo(String potencialDeConsumo,String pontencialDePara){

        Map<String, Integer> dePara = (Map<String, Integer>) JSON.deserialize(pontencialDePara, Map<String, Integer>.class);
        return dePara.get(potencialDeConsumo.toUpperCase());

    }

    private static Integer obterLimiteDeCredito(Decimal pontuacaoAgregada, String limitesDeCredito){

        Map<String, Integer> dePara = (Map<String, Integer>) JSON.deserialize(limitesDeCredito, Map<String, Integer>.class);

        List<String> chaves = new List<String>(dePara.keySet());
        Integer limiteDeCredito = dePara.get('maiorQue900');
 
        for (String chave : chaves) {
            if(chave == 'maiorQue900') continue;
            String[] partes = chave.replace('entre', '').split('e');
            Integer limiteInferior = Integer.valueOf(partes[0]);
            Integer limiteSuperior = Integer.valueOf(partes[1]);

            if (pontuacaoAgregada >= limiteInferior && pontuacaoAgregada <= limiteSuperior) {
                limiteDeCredito = dePara.get(chave);
                break;
            }
        }

        return limiteDeCredito;
    }

    private static String obterCarenciaEDetalhes(Decimal score, Decimal limiteDeCredito){

        if(limiteDeCredito == 0){
            return '6 parcelas|' + Label.txtDetalhesPreAnalise6Parcelas;
        }

        if(score >= 600){
            return '1 parcela|' + Label.txtDetalhesPreAnalise1Parcela;
        }

        if(score >= 400){
            return '3 parcelas|' + Label.txtDetalhesPreAnalise3Parcelas;
        }

        return '6 parcelas|' + Label.txtDetalhesPreAnalise6ParcelasComLimite;
        
    }

    // Método utilizado pela automação ClearSale (AnaliseCreditoClearSaleUseCase)
    public static void calcularLimiteDeCredito(Opportunity oportunidade){
        if(!deveCalcularLimite(oportunidade)) return;
        List<CalculadoraLimiteDeCreditoController.FlowOutput> resultado = new List<CalculadoraLimiteDeCreditoController.FlowOutput>();
        List<CalculadoraLimiteDeCreditoController.FlowInput> inputs = new List<CalculadoraLimiteDeCreditoController.FlowInput>();

        ParametrosLimiteDeCredito__mdt parametros = obterParametros();

        CalculadoraLimiteDeCreditoController.FlowInput input = new CalculadoraLimiteDeCreditoController.FlowInput();
        input.potencialDeConsumo       = oportunidade.ClearSale_Potencial_de_Consumo__c;
        input.pesoPotencialDeConsumo   = parametros.PesoPotencialDeConsumo__c;
        input.potencialDeConsumoDePara = parametros.PotencialDeConsumo__c;
        input.relacionados             = oportunidade.ClearSale_Relacionados__c;
        input.dispositivo              = oportunidade.ClearSale_Dispositivo__c;
        input.scoreGeral               = oportunidade.ClearSale_Score_Geral__c;
        input.pesoRelacionados         = parametros.PesoRelacionados__c;                
        input.limitesDeCredito         = parametros.LimiteDeCredito__c;
        input.pesoDispositivo          = parametros.PesoDispositivo__c;
        input.pagamento                = oportunidade.ClearSale_Pagamento__c;
        input.pesoScoreGeral           = parametros.PesoScoreGeral__c;
        input.pesoPagamento            = parametros.PesoPagamento__c;
        input.compra                   = oportunidade.ClearSale_Compra__c;
        input.pesoCompra               = parametros.PesoCompra__c;
        inputs.add(input);

        resultado = executar(inputs);

        if(resultado[0].mensagemExcecao == null){

            oportunidade.Bypass_Validacao__c = true;
            oportunidade.Carencia__c = resultado[0].carencia;
            oportunidade.Limite_de_Credito__c = resultado[0].limiteDeCredito;
            oportunidade.Parecer_do_Analista__c = 'Com Pendências';
            oportunidade.Descricao_de_Pendencia__c = resultado[0].detalhes;
            oportunidade.Data_da_Analise__c = System.today();

            if(oportunidade.StageName != OpportunityPickListsValues.ANALISE_CREDITO){
                oportunidade.StageName = OpportunityPickListsValues.NEGOCIACAO;
            }
        }
        
    }

    private static Boolean deveCalcularLimite(Opportunity oportunidade){
        return oportunidade.Tipo_da_Oportunidade__c == OpportunityPickListsValues.ADESAO ||
               oportunidade.Tipo_da_Oportunidade__c == OpportunityPickListsValues.REATIVACAO;
    }

    private static ParametrosLimiteDeCredito__mdt obterParametros(){
        return [SELECT LimiteDeCredito__c, PesoCompra__c, PesoDispositivo__c, PesoPagamento__c, PesoPotencialDeConsumo__c, PesoRelacionados__c, PesoScoreGeral__c, PotencialDeConsumo__c FROM ParametrosLimiteDeCredito__mdt WHERE DeveloperName = 'LimiteDeCreditoPadrao' LIMIT 1];
    }

    global class FlowInput {
        @InvocableVariable (label = 'Score Geral' required = true)
        public Decimal scoreGeral;

        @InvocableVariable (label = 'Peso Score Geral' required = true)
        public Decimal pesoScoreGeral;

        @InvocableVariable (label = 'Potencial de Consumo' required = true)
        public String potencialDeConsumo;

        @InvocableVariable (label = 'Potencial de Consumo De Para' required = true)
        public String potencialDeConsumoDePara;

        @InvocableVariable (label = 'Peso Potencial de Consumo' required = true)
        public Decimal pesoPotencialDeConsumo;

        @InvocableVariable (label = 'Compra' required = true)
        public Decimal compra;
        
        @InvocableVariable (label = 'Peso Compra' required = true)
        public Decimal pesoCompra;
        
        @InvocableVariable (label = 'Pagamento' required = true)
        public Decimal pagamento;

        @InvocableVariable (label = 'Peso Pagamento' required = true)
        public Decimal pesoPagamento;

        @InvocableVariable (label = 'Relacionados' required = true)
        public Decimal relacionados;

        @InvocableVariable (label = 'Peso Relacionados' required = true)
        public Decimal pesoRelacionados;

        @InvocableVariable (label = 'Dispositivo' required = true)
        public Decimal dispositivo;

        @InvocableVariable (label = 'Peso Dispositivo' required = true)
        public Decimal pesoDispositivo;

        @InvocableVariable (label = 'Limites de Crédito' required = true)
        public String limitesDeCredito;
    }

    public class FlowOutput {
        @InvocableVariable (label='Pontuação Agregada' required=true)
        public Decimal pontuacaoAgregada;

        @InvocableVariable (label='Limite de Crédito' required=true)
        public Decimal limiteDeCredito;

        @InvocableVariable (label='Ocorreu exceção?' required=true)
        public Boolean ocorreuExcecao;

        @InvocableVariable (label='Carência' required=true)
        public String carencia;

        @InvocableVariable (label='Detalhes da Pré-análise' required=true)
        public String detalhes;

        @InvocableVariable (label='Mensagem Exceção')
        public String mensagemExcecao;

        public void ocorreuExcecao(String mensagem) {
            this.ocorreuExcecao = true;
            this.mensagemExcecao = mensagem;
        }
    }
}