public class RevisaoDeNoShowUseCase {

    String jsonNoShow;
    ResgateRepository resgateRepo;
    AssetRepository assetRepo;

    public RevisaoDeNoShowUseCase(String jsonNoShow) {
        this.jsonNoShow = jsonNoShow;
        this.resgateRepo = new ResgateRepository();
        this.assetRepo = new AssetRepository();
    }

    public void iniciar() {

        try {
            DetalhesAssinaturaDTO detalhes = (DetalhesAssinaturaDTO) JSON.deserialize(jsonNoShow, DetalhesAssinaturaDTO.class);

            String resgateId = detalhes.resgateId;

            if(String.isEmpty(resgateId)) return;

            Resgate__c resgate = resgateRepo.obterPorId(resgateId);

            atualizarAtivosEResgate(detalhes, resgate);

            // if(resgate.DataDoCancelamento__c < resgate.Check_in__c){
            //     canceladoAntesDoCheckIn(detalhes, resgate);
            // }else {
            //     if(resgate.DataDoCancelamento__c < resgate.Check_out__c){
            //         canceladoAntesDoCheckOut(detalhes, resgate);
            //     }else {
            //         canceladoDepoisDoCheckOut(detalhes, resgate);
            //     }
            // }

        } catch (Exception ex) {
            new Log().excecao(ex);
        }
    }

    public void atualizarAtivosEResgate(DetalhesAssinaturaDTO detalhes, Resgate__c resgate){

        Integer totalAtivos = 0;
        Map<String, Integer> assinaturaQuantidadeDeAtivos = new Map<String, Integer>();

        List<Asset> ativos = assetRepo.obterAtivosVinculadosAoResgate(resgate.Id);
        List<Asset> ativosParaAtualizar = new List<Asset>();

        for (AtribuirDiariasUseCase.AssinaturaDTO detalhe : detalhes.assinaturasDTO) {
            assinaturaQuantidadeDeAtivos.put(detalhe.nomeAssinatura, detalhe.diariasAUtilizar);
            totalAtivos += detalhe.diariasAUtilizar;
        }

        for (Asset ativo : ativos) {

            if (assinaturaQuantidadeDeAtivos.get(SBQQ__CurrentSubscription__r.Name) == 0) {
                Asset ativoParaAtualizar = new Asset();
                ativoParaAtualizar.Id = ativo.Id;
                ativoParaAtualizar.Status = AssetPickListsValues.DISPONIVEL;
                ativoParaAtualizar.Resgate__c = null;
                ativoParaAtualizar.Data_de_Utilizacao__c = null;

                ativosParaAtualizar.add(ativoParaAtualizar);

            }else {
                assinaturaQuantidadeDeAtivos.put(SBQQ__CurrentSubscription__r.Name, assinaturaQuantidadeDeAtivos.get(SBQQ__CurrentSubscription__r.Name) - 1);
            }
        }

        Resgate__c resgateParaAtualizar = new Resgate__c();
        resgateParaAtualizar.Id = resgate.Id;
        resgateParaAtualizar.Status__c = totalAtivos == 0 ? ResgatePickListsValues.PERDAO_NOSHOW_INTEGRAL : ResgatePickListsValues.PERDAO_NOSHOW_PARCIAL;

        resgateRepo.atualizar(resgateParaAtualizar);
        if(ativosParaAtualizar.size() > 0) assetRepo.atualizar(ativosParaAtualizar);

    }

    public class DetalhesAssinaturaDTO {
        public List<AtribuirDiariasUseCase.AssinaturaDTO> assinaturasDTO {get; set;}
        public String resgateId {get; set;}
    }
}