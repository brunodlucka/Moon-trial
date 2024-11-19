@isTest
public class CarrinhoDeReservaUseCaseTest {
    @TestSetup
    static void makeData(){ 

        String dadosConsulta = '{ "checkIn": "2024-09-25", "checkOut": "2024-09-25", "quartos": [ { "quantidadeAdultos": 0, "menores": [ 0 ], "codigoQuarto": 0 } ], "codigoHotel": 0 }';

        CarrinhoReserva__c carrinho = new CarrinhoReserva__c();
        carrinho.DataExpiracao__c   = System.today().addDays(1);
        carrinho.DadosConsulta__c   = dadosConsulta;
        carrinho.Token__c           = '436815f2-41ac-4366-9461-715b87913ec2';

        insert carrinho;

        Account conta = TestUtils.criarConta(true);
    }

    @isTest 
    static void criarAtualizarCarrinhoDeveAtualizarConta(){

        String contaId = [SELECT Id FROM Account LIMIT 1].Id;

        test.startTest();
            CarrinhoDeReservaUseCase carrinhoUseCase = new CarrinhoDeReservaUseCase('token','436815f2-41ac-4366-9461-715b87913ec2',contaId,null);
            String teste = carrinhoUseCase.criarAtualizarCarrinho();
        test.stopTest();

        CarrinhoReserva__c carrinho = [SELECT Id, Conta__c FROM CarrinhoReserva__c LIMIT 1];
        System.AssertEquals(carrinho.Conta__c, contaId);

    }

    @isTest 
    static void criarAtualizarCarrinhoDeveAtualizarDadosConsulta(){

        String dadosConsulta = '{ "checkIn": "2024-09-25", "checkOut": "2024-09-26", "quartos": [ { "quantidadeAdultos": 0, "menores": [ 0 ], "codigoQuarto": 0 } ], "codigoHotel": 0 }';

        test.startTest();
            CarrinhoDeReservaUseCase carrinhoUseCase = new CarrinhoDeReservaUseCase('todos','436815f2-41ac-4366-9461-715b87913ec2',null,dadosConsulta);
            String teste = carrinhoUseCase.criarAtualizarCarrinho();
        test.stopTest();

        CarrinhoReserva__c carrinho = [SELECT Id, DadosConsulta__c FROM CarrinhoReserva__c LIMIT 1];
        System.AssertEquals(carrinho.DadosConsulta__c, dadosConsulta);

    }

    @isTest 
    static void criarAtualizarCarrinhoDeveCriarCarrinho(){

        String dadosConsulta = '{ "checkIn": "2024-09-25", "checkOut": "2024-09-26", "quartos": [ { "quantidadeAdultos": 0, "menores": [ 0 ], "codigoQuarto": 0 } ], "codigoHotel": 0 }';

        test.startTest();
            CarrinhoDeReservaUseCase carrinhoUseCase = new CarrinhoDeReservaUseCase('token','436815f2-41ac-4366-9461-715b87813ec2',null,dadosConsulta);
            String teste = carrinhoUseCase.criarAtualizarCarrinho();
        test.stopTest();

        CarrinhoReserva__c carrinho = [SELECT Id, DadosConsulta__c FROM CarrinhoReserva__c WHERE Token__c = '436815f2-41ac-4366-9461-715b87813ec2' LIMIT 1];
        System.assert(carrinho != null);

    }

    @isTest 
    static void deveIgnorarAtualizacaoSeDadosDaConsultaEAtual(){

        List<CarrinhoReserva__c> carrinhos = [SELECT Id, DadosConsulta__c FROM CarrinhoReserva__c WHERE Token__c = '436815f2-41ac-4366-9461-715b87913ec2' LIMIT 1];

        test.startTest();
            CarrinhoDeReservaUseCase carrinhoUseCase = new CarrinhoDeReservaUseCase('token','436815f2-41ac-4366-9461-715b87913ec2',null,carrinhos.get(0).DadosConsulta__c);
            String teste = carrinhoUseCase.criarAtualizarCarrinho();
        test.stopTest();

        System.assert(teste != null);
        CarrinhoReserva__c carrinho = [SELECT Id, DadosConsulta__c FROM CarrinhoReserva__c WHERE Token__c = '436815f2-41ac-4366-9461-715b87913ec2' LIMIT 1];
        System.assert(carrinho != null);

    }


}