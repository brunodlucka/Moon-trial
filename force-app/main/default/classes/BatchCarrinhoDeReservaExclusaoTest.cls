@isTest
public class BatchCarrinhoDeReservaExclusaoTest {
   
    @TestSetup
    static void makeData(){ 

        String dadosConsulta = '{ "checkIn": "2024-09-25", "checkOut": "2024-09-25", "quartos": [ { "quantidadeAdultos": 0, "menores": [ 0 ], "codigoQuarto": 0 } ], "codigoHotel": 0 }';

        CarrinhoReserva__c carrinho = new CarrinhoReserva__c();
        carrinho.DataExpiracao__c   = System.today().addDays(-1);
        carrinho.DadosConsulta__c   = dadosConsulta;
        carrinho.Token__c           = '436815f2-41ac-4366-9461-715b87913ec2';

        insert carrinho;
    }

    @isTest 
    static void batchTest(){

        List<CarrinhoReserva__c> carrinhoAntes = [SELECT Id FROM CarrinhoReserva__c WHERE DataExpiracao__c < TODAY];
        Integer antesDoJob = carrinhoAntes.size();

        Test.startTest();
            BatchCarrinhoDeReservaExclusao batchCarrinho = new BatchCarrinhoDeReservaExclusao();   
            String chron = '0 0 0 * * ?';        
            system.schedule('Test', chron, batchCarrinho);
            Database.executeBatch(batchCarrinho);
        Test.stopTest();

        List<CarrinhoReserva__c> carrinhoDepois = [SELECT Id FROM CarrinhoReserva__c WHERE DataExpiracao__c < TODAY];
        Integer depoisDoJob = carrinhoDepois.size();
        System.assertEquals(antesDoJob > depoisDoJob, true);
    }
}