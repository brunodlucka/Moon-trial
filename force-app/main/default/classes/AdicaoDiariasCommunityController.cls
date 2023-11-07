@RestResource(urlMapping='/v1/adicao-diarias-community')
global without sharing class AdicaoDiariasCommunityController {
    public static IAdicaoDiariasCommunityUseCase useCase;

    @HttpPost
    global static void adicionar(AdicaoDiariasCommunityParametros parametros) {
        try{
            obterUseCase(parametros).continuarProcessosSalesforce();
            RestUtil.definirCodigoDeStatusDaRespostaAtual(StatusCode.OK);
        }catch(Exception ex){
            new Log().excecao(ex);
            RestUtil.definirCodigoDeStatusDaRespostaAtual(StatusCode.INTERNAL_SERVER_ERROR);
        }
    }

    private static IAdicaoDiariasCommunityUseCase obterUseCase(AdicaoDiariasCommunityParametros parametros) {
        if(useCase != null) {
            return useCase;
        } else {
           return new AdicaoDiariasCommunityUseCase(parametros);
        }
    }

    @invocableMethod
    public static List<FlowOutput> adicionar(List<FlowInput> inputs){
        List<FlowOutput> flowOutputs = new List<FlowOutput>();
        FlowOutput flowOutput = new FlowOutput();
        try{
            FlowInput input = inputs.get(0);
            obterUseCase(input.converter()).iniciarProcessosPorIntegracao();
            flowOutputs.add(new FlowOutput().sucesso());
        } catch (Exception e) {
            new Log().excecao(e);
            flowOutputs.add(new FlowOutput().falha());
        }
        return flowOutputs;
    }

    global class FlowInput {
        @InvocableVariable (label = 'Id do produto/plano' required = true)
        public String produtoId;

        @InvocableVariable (label = 'Id do conta' required = true)
        public String contaId;

        @InvocableVariable (label = 'Quantidade de diárias contratadas' required = true)
        public String quantidadeDiariasContratadas;

        @InvocableVariable (label = 'Id da assinatura' required = false)
        public String assinaturaId;

        @InvocableVariable (label = 'Id do pricebook padrão' required = true)
        public String pricebookId;
        
        @InvocableVariable (label = 'Ciclos de pagamento' required = true)
        public decimal ciclosPagamento;
        
        @InvocableVariable (label = 'Id do cupom' required = false)
        public String cupomId;
        
        public AdicaoDiariasCommunityParametros converter() {
            AdicaoDiariasCommunityParametros input = new AdicaoDiariasCommunityParametros();
            input.assinaturaId = assinaturaId;
            input.contaId = contaId;
            input.pricebookId = pricebookId;
            input.produtoId = produtoId;
            input.quantidadeDiariasContratadas = quantidadeDiariasContratadas;
            input.ciclosPagamento = ciclosPagamento;
            input.cupomId = cupomId;
            return input;
        }
    }

    global class FlowOutput {
        @InvocableVariable (label = 'Houve falha no processo?' required = true)
        public Boolean falhou;

        public FlowOutput sucesso() {
            this.falhou = false;
            return this;
        }

        public FlowOutput falha() {
            this.falhou = true;
            return this;
        }
    }
}