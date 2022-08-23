public class CalcularDiariasAssinaturaUseCase {
    List<String> assinaturaIds;
    AssetRepository assetRepo;
    SubscriptionRepository subscriptionRepo;

    public CalcularDiariasAssinaturaUseCase(List<String> assinaturaIds) {
        this.assinaturaIds = assinaturaIds;
        this.assetRepo = new AssetRepository();
        this.subscriptionRepo = new SubscriptionRepository();
    }

    public void iniciar() {
        List<Asset> assets = this.assetRepo.obterPor(this.assinaturaIds);
        List<SBQQ__Subscription__c> subscriptions = new List<SBQQ__Subscription__c>();

        for(String assId : this.assinaturaIds) {
            SBQQ__Subscription__c sub = new SBQQ__Subscription__c(Id = assId, DiariasNaoUtilizadas__c = 0, DiariasUtilizadas__c = 0);
            calcularDiariasNaoUtilizadas(sub, assets);
            calcularDiariasUtilizadas(sub, assets);
            subscriptions.add(sub);
        }

        this.subscriptionRepo.atualizar(subscriptions);
    }

    private void calcularDiariasNaoUtilizadas(SBQQ__Subscription__c sub, List<Asset> assets) {
        for(Asset asset : assets) {
            if(asset.SBQQ__CurrentSubscription__c == sub.Id && (asset.Status == AssetPickListsValues.INDISPONIVEL || asset.Status == AssetPickListsValues.DISPONIVEL)) {
                sub.DiariasNaoUtilizadas__c += 1;
            }
        }
    }

    private void calcularDiariasUtilizadas(SBQQ__Subscription__c sub, List<Asset> assets) {
        for(Asset asset : assets) {
            if(asset.SBQQ__CurrentSubscription__c == sub.Id && ((asset.Status == AssetPickListsValues.UTILIZADO || asset.Status == AssetPickListsValues.CONVERTIDO) && !asset.Credito__c)) {
                sub.DiariasUtilizadas__c += 1;
            }
        }
    }
}