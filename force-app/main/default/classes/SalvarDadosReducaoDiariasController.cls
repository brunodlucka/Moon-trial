global without sharing class SalvarDadosReducaoDiariasController {
    @InvocableMethod
    public static void salvar(List<FlowInputs> inputs) {
        FlowInputs input = inputs.get(0);
        atualizarCasoReducaoDiarias(input);
        atualizarStatusDosAtivosDaAssinatura(input);
    }

    private static void atualizarCasoReducaoDiarias(FlowInputs input) {
        Case casoReducaoDiarias = new Case();
        casoReducaoDiarias.Id = input.casoId;
        casoReducaoDiarias.Status = CasePickListsValues.AGUARDANDO_APROVACAO;
        casoReducaoDiarias.MotivoIsencaoMultaNaoCompensatoria__c = input.motivoIsencaoMultaNaoCompensatoria;
        casoReducaoDiarias.Multa_nao_compensatoria__c = input.multaNaoCompensatoria;
        casoReducaoDiarias.Assinatura__c = input.assinaturaId;
        casoReducaoDiarias.TipoDeManutencao__c = input.tipoReducao;
        casoReducaoDiarias.DiariasAlteradas__c = input.diariasAlteradas;
        update casoReducaoDiarias;
    }

    private static void atualizarStatusDosAtivosDaAssinatura(FlowInputs input) {
        AssetRepository assetRepository = new AssetRepository();

        List<Asset> ativosList = assetRepository.obterPorManutencaoTemporaria(input.assinaturaId, new List<String> { AssetPickListsValues.DISPONIVEL, AssetPickListsValues.INDISPONIVEL }, input.diariasAlteradas);
<<<<<<< HEAD
        if(input.assinaturaFuturaId != null){
            ativosList.addAll(assetRepository.obterPorManutencaoTemporaria(input.assinaturaFuturaId, new List<String> { AssetPickListsValues.DISPONIVEL, AssetPickListsValues.INDISPONIVEL }, input.diariasAlteradas));
        }
=======
>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65
        List<Asset> ativosParaAtualizar = new List<Asset>();

        for (Asset ativo : ativosList) {
            Asset asset = new Asset();
            asset.Id = ativo.Id;
            asset.Status = AssetPickListsValues.EM_PROCESSAMENTO;
            ativosParaAtualizar.add(asset);
        }

        assetRepository.atualizar(ativosParaAtualizar);
    }

    global class FlowInputs {
        
        @InvocableVariable
        public String motivoIsencaoMultaNaoCompensatoria;
        @InvocableVariable
        public String casoId;
        @InvocableVariable
        public String assinaturaId;
        @InvocableVariable
        public Decimal multaNaoCompensatoria;
        @InvocableVariable
        public Integer diariasAlteradas;
        @InvocableVariable
        public String tipoReducao;
<<<<<<< HEAD
        @InvocableVariable
        public String assinaturaFuturaId;
=======
>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65
    }
}