@isTest
public class ExcluirCarrinhosDeReservaUseCaseTest {
    @TestSetup
    static void makeData(){

        Account conta = TestUtils.criarConta(true);
        Contact contato = TestUtils.criarContato(conta, true);
        Entitlement direito = TestUtils.criarDireito(true, conta);
        Administracao_de_Assuntos__c assunto = TestUtils.criarAssunto(true, direito);
        Case caso = TestUtils.criarCaso(true, conta, contato, assunto);

        String dadosConsulta = '{ "checkIn": "2024-09-25", "checkOut": "2024-09-25", "quartos": [ { "quantidadeAdultos": 0, "menores": [ 0 ], "codigoQuarto": 0 } ], "codigoHotel": 0 }';
        CarrinhoReserva__c carrinho = new CarrinhoReserva__c();
        carrinho.DataExpiracao__c   = System.today().addDays(1);
        carrinho.DadosConsulta__c   = dadosConsulta;
        carrinho.Conta__c           = conta.Id;
        insert carrinho;

        TriggerFlow__c resgateTrigger = new TriggerFlow__c();
        resgateTrigger.Resgate_Trigger__c = true;
        insert resgateTrigger;
    }

    @isTest 
    static void useCaseTest(){

        Account conta = [SELECT Id FROM Account LIMIT 1];
        Case    caso  = [SELECT Id FROM Case LIMIT 1];
        
        List<CarrinhoReserva__c> carrinhoAntesDoResgate = [SELECT Id FROM CarrinhoReserva__c WHERE Conta__c = :conta.Id];
        Integer resultadoAntesDoResgate = carrinhoAntesDoResgate.size();

        Test.startTest();
            Resgate__c resgate = TestUtils.criarResgate(true, conta, caso);
        Test.stopTest();

        List<CarrinhoReserva__c> carrinhoDepoisDoResgate = [SELECT Id FROM CarrinhoReserva__c WHERE Conta__c = :conta.Id];
        Integer resultadoDepoisDoResgate = carrinhoDepoisDoResgate.size();

        System.assertEquals(resultadoAntesDoResgate > resultadoDepoisDoResgate, true);

    }
}