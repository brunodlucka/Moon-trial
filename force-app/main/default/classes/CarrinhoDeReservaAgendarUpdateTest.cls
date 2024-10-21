@isTest
public class CarrinhoDeReservaAgendarUpdateTest {
    @TestSetup
    static void makeData(){
        String dadosConsulta = '{ "checkIn": "2024-09-25", "checkOut": "2024-09-25", "quartos": [ { "quantidadeAdultos": 0, "menores": [ 0 ], "codigoQuarto": 0 } ], "codigoHotel": 0 }';

        CarrinhoReserva__c carrinho = new CarrinhoReserva__c();
        carrinho.DataExpiracao__c   = System.today().addDays(1);
        carrinho.DadosConsulta__c   = dadosConsulta;
        carrinho.Token__c           = '436815f2-41ac-4366-9461-715b87913ec2';

        insert carrinho;

        Account conta = TestUtils.criarConta(true);
        Contact contato = TestUtils.criarContato(conta, true);
    }

    @isTest 
    static void agendarUpdateCarrinhoTest(){

        Id contatoId = [SELECT Id FROM Contact LIMIT 1].Id;
        Id contaId = [SELECT Id FROM Account LIMIT 1].Id;

        Profile perfil = [SELECT Id,name FROM Profile where Name = 'Titular' AND UserType = 'CspLitePortal' limit 1];
        
        User usuarioPortal = new User();
        usuarioPortal.profileId = perfil.id;
        usuarioPortal.username = 'newUser@yahoo.com';
        usuarioPortal.email = 'pb@ff.com';
        usuarioPortal.emailencodingkey = 'UTF-8';
        usuarioPortal.localesidkey = 'en_US';
        usuarioPortal.languagelocalekey = 'en_US';
        usuarioPortal.timezonesidkey = 'America/Los_Angeles';
        usuarioPortal.alias='nuser';
        usuarioPortal.lastname='lastname';
        usuarioPortal.contactId = contatoId;

        
        Test.startTest();
            System.runAs(usuarioPortal) {
                CarrinhoDeReservaAgendarUpdateUseCase.agendarUpdateCarrinho('436815f2-41ac-4366-9461-715b87913ec2');
            }
        Test.stopTest();

        CarrinhoReserva__c carrinho = [SELECT Id, Conta__c FROM CarrinhoReserva__c LIMIT 1];
        
        System.assertEquals(contaId, carrinho.Conta__c);

        
    }
}