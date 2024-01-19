@RestResource(urlMapping='/v1/upgrade-plano-community')
global without sharing class UpgradePlanoCommunityController {

    @HttpPost
    global static void upgrade(UpgradePlanoCommunityParametros parametros) {
        Log log = new Log();
        Log__c registroLog = new Log__c();
        UpgradePlanoCommunityUseCase useCase = new UpgradePlanoCommunityUseCase(parametros);
        
        try {
            registroLog.Dados_Requisicao__c = JSON.serialize(parametros);
            registroLog.Tipo__c = LogTipo.UPGRADE_PLANO_COMUNIDADE;
            registroLog.Conta__c = parametros.contaId;
            useCase.executar();

            registroLog.Dados_Resposta__c = useCase.obterRetornoStatusOportunidadeUpgrade();
            RestUtil.definirCodigoDeStatusDaRespostaAtual(StatusCode.OK);
        } catch (Exception ex) {
            registroLog.Dados_Resposta__c = 'Message:' + ex.getMessage() + ' -> Stack:' + ex.getStackTraceString();
            RestUtil.definirCodigoDeStatusDaRespostaAtual(StatusCode.INTERNAL_SERVER_ERROR);
        }

        registroLog.Codigo_Resposta__c = String.valueOf(RestUtil.obterCodigoDeStatusDaRespostaAtual());
        log.add(registroLog);
        log.salvar();

        RestContext.response.responseBody = Blob.valueOf(useCase.obterRetornoStatusOportunidadeUpgrade());
    }

    @InvocableMethod
    public static List<FlowOutput> upgradeFlow(List<FlowInput> inputs) {
        List<FlowOutput> flowOutputs = new List<FlowOutput>();
        FlowOutput flowOutput = new FlowOutput();

        FlowInput input = inputs.get(0);
        flowOutput.retorno = new UpgradePlanoCommunityUseCase(input.converter()).iniciarProcessosPorIntegracao();
        flowOutputs.add(flowOutput);
        
        return flowOutputs;
    }    

    global class FlowInput {
        @InvocableVariable (label = 'Conta Id' required = true)
        public String contaId;

        @InvocableVariable (label = 'Assinatura Id' required = true)
        public String assinaturaId;

        @InvocableVariable (label = 'Entrada do catálogo de preços Id' required = true)
        public String novoPlanoId;

        @InvocableVariable (label = 'Valores do upgrade' required = true)
        public UpgradeAssinaturaModel upgradeValores;
        
        public UpgradePlanoCommunityParametros converter() {
            UpgradePlanoCommunityParametros params = new UpgradePlanoCommunityParametros();
            params.contaId = this.contaId;
            params.assinaturaId = this.assinaturaId;
            params.novoPlanoId = this.novoPlanoId;
            params.credito = this.upgradeValores.credito;
            params.totalCiclos = this.upgradeValores.totalCiclos;
            params.cicloAtual = this.upgradeValores.cicloAtual;
            params.mensalidadePlanoUpgrade = this.upgradeValores.mensalidadePlanoUpgrade;
            return params;
        }
    }

    global class FlowOutput {
        @InvocableVariable (label = 'Retorno da API' required = true)
        public String retorno;
    }
}