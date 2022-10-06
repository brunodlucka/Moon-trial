public without sharing class FiltroHotelController {

    @AuraEnabled
    public static List<SBQQ__Subscription__c> obterAssinaturasAtivas(String Id) {
        try {
            User usuarioLogado = new UserRepository().obterUsuarioLogado();
            if(usuarioLogado == null) {
                throw new GenericException('Não possui Conta vinculada!');
            }

            Account conta = new AccountRepository().obterPorId(usuarioLogado.AccountId);
            if(conta == null) {
                Case caso = new CaseRepository().obterPorId(Id);
                Account contaPorCaso = new AccountRepository().obterPorId(caso.AccountId);
                List<SBQQ__Subscription__c> assinaturasAtivas = new SubscriptionRepository().obterPorAccountId(contaPorCaso.id);
                return assinaturasAtivas;
            }

            List<SBQQ__Subscription__c> assinaturasAtivas = new SubscriptionRepository().obterPorAccountId(usuarioLogado.AccountId);
            return assinaturasAtivas;
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }

    @AuraEnabled
    public static List<Product2> obterProdutosMontreal() {
        try {
          return new ProductRepository().obterProdutosMontreal();
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }
}