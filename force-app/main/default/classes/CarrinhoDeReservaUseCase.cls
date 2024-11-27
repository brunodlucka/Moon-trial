public without sharing class CarrinhoDeReservaUseCase {

    public List<CarrinhoReserva__c> carrinhos;
    public CarrinhoDeReservaRepository carrinhoRepo;
    public String idConta;
    public String token;
    public String dadosConsulta;
    
    public CarrinhoDeReservaUseCase(String tipo, String token, String conta, String dadosConsulta){

        this.carrinhoRepo = new CarrinhoDeReservaRepository();
        this.token = token;
        this.idConta = conta;
        this.dadosConsulta = dadosConsulta != null ? dadosConsulta.replaceAll('T00:00:00','') : dadosConsulta;
        obterRegistrosDeCarrinho(tipo);
        
    }

    public String criarAtualizarCarrinho(){

        try {
            if(this.carrinhos.size() > 0){

                List<CarrinhoReserva__c> carrinhoLista = new List<CarrinhoReserva__c>();
    
                for (CarrinhoReserva__c carrinho : this.carrinhos) {
                    if(carrinho.Conta__c == null && this.idConta != null){
                        carrinho.Conta__c = this.idConta;
    
                        carrinhoLista.add(carrinho);
                    }else {
                        if((carrinho.Conta__c == this.idConta || carrinho.Conta__c == null) && (this.dadosConsulta == carrinho.DadosConsulta__c)){
                            // assume que está enviando mesma requisição várias vezes
                            return carrinho.DadosConsulta__c;
                        }
                        if((carrinho.Conta__c == this.idConta || carrinho.Conta__c == null) && (this.dadosConsulta != carrinho.DadosConsulta__c)){
                            carrinho.DataExpiracao__c = System.today().addDays(1);
                            carrinho.DadosConsulta__c = this.dadosConsulta;
    
                            carrinhoLista.add(carrinho);
                        }
                        
                    }
                }
    
                if(carrinhoLista.size() > 0){
                    this.carrinhoRepo.atualizar(carrinhoLista[0]);
                    if(carrinhoLista.size() > 1) this.carrinhoRepo.excluir(carrinhoLista[1]);
                }else{
                    this.carrinhoRepo.cadastrar(criarCarrinho());
                }
    
            }else {
                this.carrinhoRepo.cadastrar(criarCarrinho());
            }
    
            return this.dadosConsulta;

        } catch (Exception ex) {
            return 'ERRO: ' + ex.getMessage();
        }
    }

    private CarrinhoReserva__c criarCarrinho(){

        CarrinhoReserva__c carrinho = new CarrinhoReserva__c();
        carrinho.DataExpiracao__c   = System.today().addDays(1);
        carrinho.DadosConsulta__c   = this.dadosConsulta;
        carrinho.Conta__c           = this.idConta;
        carrinho.Token__c           = this.token;

        return carrinho;

    }

    private void obterRegistrosDeCarrinho(String obterPor){
        switch on obterPor {
            when 'token' {
                this.carrinhos = this.carrinhoRepo.obterPorToken(this.token);
            }
            when 'conta' {
                this.carrinhos = this.carrinhoRepo.obterPorConta(this.idConta);
            }
            when 'todos' {
                this.carrinhos = this.carrinhoRepo.obterPorContaOuToken(this.idConta, this.token);
            }
        }
    }

}