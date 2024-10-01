@isTest
public class CarrinhoDeReservaRepositoryTest {
    
    @TestSetup
    static void makeData(){
        String dadosConsulta = '{ "checkIn": "2024-09-25", "checkOut": "2024-09-25", "quartos": [ { "quantidadeAdultos": 0, "menores": [ 0 ], "codigoQuarto": 0 } ], "codigoHotel": 0 }';
        Account conta = TestUtils.criarConta(true);

        CarrinhoReserva__c carrinho = new CarrinhoReserva__c();
        carrinho.DataExpiracao__c   = System.today().addDays(1);
        carrinho.DadosConsulta__c   = dadosConsulta;
        carrinho.Token__c           = '436815f2-41ac-4366-9461-715b87913ec2';
        carrinho.Conta__c           = conta.Id;
        insert carrinho;

        CarrinhoReserva__c carrinhoExpirado = new CarrinhoReserva__c();
        carrinhoExpirado.DataExpiracao__c   = System.today().addDays(-1);
        carrinhoExpirado.DadosConsulta__c   = dadosConsulta;
        carrinhoExpirado.Token__c           = '436815f2-41ac-4366-9461-715b87913ec3';
        carrinhoExpirado.Conta__c           = conta.Id;
        insert carrinhoExpirado;
    }

    @isTest 
    static void obterPorTokenTest(){
        CarrinhoDeReservaRepository carrinhoRepo = new CarrinhoDeReservaRepository();

        test.startTest();
            List<CarrinhoReserva__c> carrinho = carrinhoRepo.obterPorToken('436815f2-41ac-4366-9461-715b87913ec2');
        test.stopTest();

        System.Assert(carrinho.size() > 0);
    }

    @isTest 
    static void obterPorContaTest(){
        CarrinhoDeReservaRepository carrinhoRepo = new CarrinhoDeReservaRepository();

        String contaId = [SELECT Id FROM Account LIMIT 1].Id;

        test.startTest();
            List<CarrinhoReserva__c> carrinho = carrinhoRepo.obterPorConta(contaId);
        test.stopTest();

        System.Assert(carrinho.size() > 0);
    }

    @isTest 
    static void obterPorContaOuTokenTest(){
        CarrinhoDeReservaRepository carrinhoRepo = new CarrinhoDeReservaRepository();

        String contaId = [SELECT Id FROM Account LIMIT 1].Id;

        test.startTest();
            List<CarrinhoReserva__c> carrinho = carrinhoRepo.obterPorContaOuToken(contaId,'436815f2-41ac-4366-9461-715b87913ec2');
        test.stopTest();

        System.Assert(carrinho.size() > 0);
    }

    @isTest 
    static void obterCarrinhosParaExcluirTest(){
        CarrinhoDeReservaRepository carrinhoRepo = new CarrinhoDeReservaRepository();

        test.startTest();
            List<CarrinhoReserva__c> carrinho = carrinhoRepo.obterCarrinhosParaExcluir();
        test.stopTest();

        System.Assert(carrinho.size() > 0);
    }
}