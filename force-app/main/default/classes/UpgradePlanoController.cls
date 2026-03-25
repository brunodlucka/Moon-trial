/**
 * Controller para ser invocada via API (Comunidade) e flow (Console) para realizar execução da classe UpgradePlanoComunidade ou UpgradePlanoConsole 
 * * Utilizada para criação dos objetos no SF necessários para o processo de Upgrade de plano.
 * Autor: Leonardo Barão
 * Data: 30/01/2025
 */
@RestResource(urlMapping='/v1/upgrade-plano-comunidade')
global without sharing class UpgradePlanoController {

    @HttpPost
    global static void upgrade() {

        RestRequest req = RestContext.request;
        String body = req.requestBody.toString();
        
        UpgradePlanoAbstract.UpgradePlanoParametros parametros = (UpgradePlanoAbstract.UpgradePlanoParametros) JSON.deserialize(body, UpgradePlanoAbstract.UpgradePlanoParametros.class);
        UpgradePlanoComunidadeUseCase useCase = new UpgradePlanoComunidadeUseCase(parametros);

        try {
            useCase.executar();
            RestUtil.definirCodigoDeStatusDaRespostaAtual(StatusCode.OK);
        } catch (Exception ex) {
            RestUtil.definirCodigoDeStatusDaRespostaAtual(StatusCode.INTERNAL_SERVER_ERROR);
            new Log().excecao(ex);
        }

        RestContext.response.responseBody = Blob.valueOf(useCase.obterRetornoStatusOportunidadeUpgrade());
    }

    @InvocableMethod
    global static List<FlowOutput> upgradeFlow(List<FlowInput> inputs) {
        List<FlowOutput> flowOutputs = new List<FlowOutput>();
        FlowOutput flowOutput = new FlowOutput();

        FlowInput input = inputs.get(0);
        if (input.casoId == null) {
            flowOutput.retorno = new UpgradePlanoComunidadeUseCase(input.converter()).iniciarProcessosPorIntegracao();
        } else {
            new UpgradePlanoConsoleUseCase(input.converter()).executar();
            flowOutput.retorno = 'OK';
        }
        
        flowOutputs.add(flowOutput);
        
        return flowOutputs;
    } 

    global class FlowInput {
        @InvocableVariable (label = 'Conta Id' required = true)
        public String contaId;

        @InvocableVariable (label = 'Assinatura Id' required = true)
        public String assinaturaId;

        @InvocableVariable (label = 'Caso Id')
        public String casoId;

        @InvocableVariable (label = 'Entrada do catálogo de preços Id' required = true)
        public String novoPlanoId;

        @InvocableVariable (label = 'Valores do upgrade' required = true)
        public UpgradeAssinaturaModel upgradeValores;
        
        public UpgradePlanoAbstract.UpgradePlanoParametros converter() {
            UpgradePlanoAbstract.UpgradePlanoParametros params = new UpgradePlanoAbstract.UpgradePlanoParametros();
            params.contaId = this.contaId;
            params.assinaturaId = this.assinaturaId;
            params.casoId = this.casoId;
            params.novoPlanoId = this.novoPlanoId;
            params.credito = this.upgradeValores.credito;
            params.totalCiclos = this.upgradeValores.totalCiclos;
            params.cicloAtual = this.upgradeValores.cicloAtual;
            params.mensalidadePlanoUpgrade = this.upgradeValores.mensalidadePlanoUpgrade;
            params.quantidadeDiariasUpgrade = this.upgradeValores.diariasQueSofreraoUpgrade;
            params.diariasRestantesContratadasDoPlanoAtual = this.upgradeValores.diariasRestantesContratadasDoPlanoAtual;
            params.assinaturaEscolhida = this.upgradeValores.assinaturaEscolhida;
            return params;
        }
    }

    global class FlowOutput {
        @InvocableVariable (label = 'Retorno da API' required = true)
        global String retorno;
    }
}