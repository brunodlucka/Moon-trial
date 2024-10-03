public class CarrinhoDeReservaDadosUseCase {
    @AuraEnabled(cacheable=true)
    public static DadosConsulta obterDadosDeConsulta(String token){

        System.debug('CarrinhoDeReservaDadosUseCase -> obterDadosDeConsulta');

        CarrinhoDeReservaRepository carrinhoRepo = new CarrinhoDeReservaRepository();
        List<CarrinhoReserva__c> carrinho = carrinhoRepo.obterPorToken(token);

        System.debug('carrinho --> ' + carrinho);

        if(carrinho.size() > 0){
            DadosConsulta dados = (DadosConsulta) System.JSON.deserialize(carrinho[0].DadosConsulta__c, DadosConsulta.class);

            System.debug('dados --> ' + dados);

            return dados;
        }else {
            return null;
        }

    }
    
    public class DadosConsulta{
        public String checkIn;
        public String checkOut;
        public List<Quartos> quartos;
        public Integer codigoHotel;
    }
    public class Quartos{
        public Integer quantidadeAdultos;
        public Integer codigoQuarto;
        public List<Integer> menores;
    }
}