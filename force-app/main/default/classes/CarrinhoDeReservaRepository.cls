public class CarrinhoDeReservaRepository extends AbstractRepository{
    public List<CarrinhoReserva__c> obterPorToken(String token) {
        return [SELECT Id, Conta__c, DadosConsulta__c, DataExpiracao__c, Token__c FROM CarrinhoReserva__c WHERE Token__c = :token ORDER BY CreatedDate DESC];
    }
    public List<CarrinhoReserva__c> obterPorConta(String conta) {
        return [SELECT Id, Conta__c, DadosConsulta__c, DataExpiracao__c, Token__c FROM CarrinhoReserva__c WHERE Conta__c = :conta ORDER BY CreatedDate DESC];
    }
    public List<CarrinhoReserva__c> obterPorContas(Set<Id> idContas) {
        return [SELECT Id, Conta__c, DadosConsulta__c, DataExpiracao__c, Token__c FROM CarrinhoReserva__c WHERE Conta__c IN :idContas];
    }
    public List<CarrinhoReserva__c> obterPorContaOuToken(String conta, String token) {
        return [SELECT Id, Conta__c, DadosConsulta__c, DataExpiracao__c, Token__c FROM CarrinhoReserva__c WHERE (Conta__c = :conta OR Token__c = :token) ORDER BY CreatedDate DESC];
    }
    public List<CarrinhoReserva__c> obterCarrinhosParaExcluir() {
        return [SELECT Id FROM CarrinhoReserva__c WHERE DataExpiracao__c < TODAY];
    }
}