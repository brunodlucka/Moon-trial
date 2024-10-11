@isTest
public class CarrinhoDeReservaDadosUseCaseTest {
    @TestSetup
    static void makeData(){
        String dadosConsulta = '{ "checkIn": "2024-09-25", "checkOut": "2024-09-25", "quartos": [ { "quantidadeAdultos": 1, "menores": [ 1,2 ], "codigoQuarto": 0 } ], "codigoHotel": 1054 }';

        CarrinhoReserva__c carrinho = new CarrinhoReserva__c();
        carrinho.DataExpiracao__c   = System.today().addDays(1);
        carrinho.DadosConsulta__c   = dadosConsulta;
        carrinho.Token__c           = '436815f2-41ac-4366-9461-715b87913ec2';

        insert carrinho;

        Administracao_Hotelaria__c admHotelaria = TestUtils.criarAdministracaoDeHotelaria(true);
        Administracao_Hotelaria__c hotel = TestUtils.criarHotel(true, admHotelaria);
    }
    @isTest 
    static void obterDadosDeConsultaTest(){
        CarrinhoDeReservaDadosUseCase.Resultado resultado = new CarrinhoDeReservaDadosUseCase.Resultado();

        Test.startTest();
            resultado = CarrinhoDeReservaDadosUseCase.obterDadosDeConsulta('436815f2-41ac-4366-9461-715b87913ec2');
        Test.stopTest();

        System.assertEquals(1054, resultado.codigoHotel);
    }
}