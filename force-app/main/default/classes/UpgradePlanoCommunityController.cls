@RestResource(urlMapping='/v1/upgrade-plano-community')
global without sharing class UpgradePlanoCommunityController {

    @HttpPost
    global static void upgrade(UpgradePlanoCommunityParametros parametros) {
        Log log = new Log();
        Log__c registroLog = new Log__c();
        
        try {
            registroLog.Dados_Requisicao__c = JSON.serialize(parametros);
            registroLog.Tipo__c = LogTipo.UPGRADE_PLANO_COMUNIDADE;
            registroLog.Conta__c = parametros.contaId;
            new UpgradePlanoCommunityUseCase(parametros).executar();
            RestUtil.definirCodigoDeStatusDaRespostaAtual(StatusCode.OK);
        } catch (Exception ex) {
            registroLog.Dados_Resposta__c = 'Message:' + ex.getMessage() + ' -> Stack:' + ex.getStackTraceString();
            RestUtil.definirCodigoDeStatusDaRespostaAtual(StatusCode.INTERNAL_SERVER_ERROR);
        }

        registroLog.Codigo_Resposta__c = String.valueOf(RestUtil.obterCodigoDeStatusDaRespostaAtual());
        log.add(registroLog);
        log.salvar();
    }

    @InvocableMethod
    public static List<FlowOutput> upgradeFlow(List<FlowInput> inputs) {
        List<FlowOutput> flowOutputs = new List<FlowOutput>();
        FlowOutput flowOutput = new FlowOutput();
        try {
            FlowInput input = inputs.get(0);
            new UpgradePlanoCommunityUseCase(input.converter()).iniciarProcessosPorIntegracao();
            flowOutputs.add(new FlowOutput().sucesso());
        } catch (Exception e) {
            new Log().excecao(e);
            flowOutputs.add(new FlowOutput().falha());
        }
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
        @InvocableVariable (label = 'Falhou o processo?' required = true)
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