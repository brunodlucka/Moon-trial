public class AtualizarAtivosEmRenovacaoUseCase {
    public Map<Id, SBQQ__Subscription__c> oldRecordMap;
    public List<SBQQ__Subscription__c> assinaturas;
    public Map<String, List<Asset>> diariasPorContratoMap;
    public AssetRepository assetRepo;
    private List<Asset> diariasNaoUtilizadas;

    public AtualizarAtivosEmRenovacaoUseCase(Map<Id, SBQQ__Subscription__c> oldRecordMap, List<SBQQ__Subscription__c> newRecordList) {
        this.oldRecordMap = oldRecordMap;
        this.assinaturas = newRecordList;
        this.assetRepo = new AssetRepository();
        this.diariasNaoUtilizadas = new List<Asset>();
        this.diariasPorContratoMap = new Map<String, List<Asset>>();
    }

    public void executar() {
        try{
            List<Asset> diariasARenovar = obterDiariasPorContrato();
            preencherMapaDeDiariasPorContrato(diariasARenovar);
            for(SBQQ__Subscription__c assinatura : assinaturas){
                if(assinaturaAtualEstaSendoRenovada(assinatura)){
                    atribuirMaisUmAnoDeValidadeAsDiariasNaoUtilizadas(assinatura);
                }
            }

            if(!diariasNaoUtilizadas.isEmpty()){
                assetRepo.atualizar(diariasNaoUtilizadas);
            }
        }
        catch (Exception e) {
            System.debug(e);
            new Log().excecao(e);
        }
    }

    private void atribuirMaisUmAnoDeValidadeAsDiariasNaoUtilizadas(SBQQ__Subscription__c assinatura){

        assinatura.SBQQ__RenewedDate__c = assinatura.SBQQ__EndDate__c.addDays(1);
        List<Asset> diarias = diariasPorContratoMap.get(assinatura.SBQQ__Contract__c);
        if(diarias != null) {
            for(Asset diaria : diarias){
                if(!diariaJaFoiRenovada(diaria)){
                    diaria.Data_Validade_Fim__c = diaria.Data_Validade_Fim__c.addYears(1);
                }
                diariasNaoUtilizadas.add(diaria);
            }
        }
    }

    private void preencherMapaDeDiariasPorContrato(List<Asset> diarias){
        for(Asset diaria : diarias) {
            if(diaria.Name.startsWith('Diária')){
                if(!diariasPorContratoMap.containsKey(diaria.SBQQ__CurrentSubscription__r.SBQQ__Contract__c)){
                    diariasPorContratoMap.put(diaria.SBQQ__CurrentSubscription__r.SBQQ__Contract__c, new List<Asset>{diaria});
                }
                else{
                    diariasPorContratoMap.get(diaria.SBQQ__CurrentSubscription__r.SBQQ__Contract__c).add(diaria);
                }
            }
        }
    }

    /* Obtendo todas as diárias disponíveis da assinatura renovada e das assinaturas irmãs(assinaturas não renováveis) */
    private List<Asset> obterDiariasPorContrato() {
        Set<Id> contratosId = new Set<Id>();
        for(SBQQ__Subscription__c assinatura : this.assinaturas) {
            if(assinaturaAtualEstaSendoRenovada(assinatura)) {
                contratosId.add(assinatura.SBQQ__Contract__c);
            }
        }
        if(contratosId.isEmpty())
            return new List<Asset>();

        List<String> assetStatus = new List<String>{AssetPickListsValues.DISPONIVEL};
        return assetRepo.obterPorContrato(contratosId, assetStatus);
    }

    private Boolean assinaturaAtualEstaSendoRenovada(SBQQ__Subscription__c assinatura){
        return assinatura.SBQQ__RenewedDate__c != null &&
               oldRecordMap.get(assinatura.Id).SBQQ__RenewedDate__c == null;
    }

    private Boolean diariaJaFoiRenovada(Asset diaria){
        return diaria.Data_Validade_Inicio__c.monthsBetween(diaria.Data_Validade_Fim__c) > 12;
    }
}