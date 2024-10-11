// Classe de testes: CarrinhoDeReservaAgendarUpdateTest
public without sharing class CarrinhoDeReservaAgendarUpdateUseCase implements Queueable {

    private String token;
    public CarrinhoDeReservaAgendarUpdateUseCase(){}
    public CarrinhoDeReservaAgendarUpdateUseCase(String token) {
        this.token = token;
    }

    public void execute(QueueableContext context) {

        try {
            Id accountId = obterAccountId();

            if(accountId != null && this.token != null){

                CarrinhoDeReservaUseCase carrinhoUseCase = new CarrinhoDeReservaUseCase('token',this.token,accountId,null);
                String retorno = carrinhoUseCase.criarAtualizarCarrinho();
            }

        } catch (Exception e) {
            System.debug('Erro ao atualizar o registro: ' + e.getMessage());
        }
    }

    @AuraEnabled
    public static void agendarUpdateCarrinho(String token){
        System.enqueueJob(new CarrinhoDeReservaAgendarUpdateUseCase(token));
    }

    private Id obterAccountId(){
        return new UserRepository().obterUsuarioLogado().AccountId;
    }
}