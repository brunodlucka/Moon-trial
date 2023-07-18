public with sharing class InformacoesComplementaresController {
    
    @AuraEnabled
    public static Boolean informacoesComplementaresDesatualizadas(){
        User userLogado = new UserRepository().obterUsuarioLogado();
        if ( userLogado != null && userLogado.AccountId != null ) {
            String accountId = userLogado.AccountId;
            Account account = new AccountRepository().obterPorId(accountId);
            return account.Informacoes_complemt_desatualizadas__c;
        } else {
            return false;
        }
    }
}