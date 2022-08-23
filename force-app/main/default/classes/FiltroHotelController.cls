public with sharing class FiltroHotelController {

    @AuraEnabled
    public static List<SBQQ__Subscription__c> obterAssinaturasAtivas(String Id) {
        try {
            User usuarioLogado = new UserRepository().obterUsuarioLogado();
            System.debug('usuarioLogado ' + usuarioLogado);
            System.debug('casoId ' + Id);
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
            System.debug('Exception : ' + e.getMessage() + ' - ' + e.getStackTraceString());
            throw new AuraHandledException(e.getMessage());
        }
    }
}