/**
 * @Author: Bruno Pereira
 * @Descrição: 
 * @Data:13/10/2021
 */

@isTest
public class AccountValidationTest {
    @testSetup static void criarDados() {
        Account conta = TestUtils.criarConta(true);
        
        TriggerFlow__c contaTrigger = new TriggerFlow__c();
        contaTrigger.Conta_Trigger__c = true;
        
        insert contaTrigger;
    }
    
    @isTest static void verificarCPF() {
        Account conta = [SELECT ID, Numero_do_Documento_1__c FROM Account LIMIT 1];
        Boolean respTest;
        conta.Numero_do_Documento_1__c = '16750148255';
        
        test.startTest();
        try{
            update conta;
        }catch(Exception e){
            respTest = true;
        }
        System.assertEquals(true, respTest);
        	
        test.stopTest();
    }

    @isTest static void devePermitirAtualizarEmailNaoRepetidoDeContaSemContato() {
        Account conta = [SELECT ID, Email__c FROM Account LIMIT 1];
        
        conta.Email__c = 'joaoteste@teste.com';
        
        test.startTest();
        
            update conta;
       
        test.stopTest();

        List<Account> contaAtualizada = [SELECT Id, Email__c FROM Account WHERE Email__c = 'joaoteste@teste.com'];
        System.assertEquals(1, contaAtualizada.size());
    }

    @isTest static void naoDevePermitirCadastrarEmailRepetidoEmContaSemContato() {
        Account conta = TestUtils.criarConta(false);
        conta.Email__c = 'pedroteste@teste.com';
        conta.Numero_do_Documento_1__c = '68058463582';
        Boolean respTest;

        insert conta;

        conta.Email__c = 'email@test.com';
        
        test.startTest();
        try{
            update conta; 
        }catch(Exception e){
            respTest = true;
        }
        System.assertEquals(true, respTest);

        test.stopTest();
    }
    
     @isTest static void naoDevePermitirAtualizarEmailDeContaComEmailDeContatoDeOutraConta() {
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        Contact contato = TestUtils.criarContato(conta, true);

        Account conta2 = TestUtils.criarConta(false);
        conta2.Email__c = 'conta2@teste.com';
        conta2.Numero_do_Documento_1__c = '00900558105';
        insert conta2;
        
        Contact contato2 = TestUtils.criarContato(conta2, false);
        contato2.Email = 'contato2@teste.com';
        insert contato2;
        
        Boolean naoPermitiuCadastrarEmailJaExistenteEmUmContato = false;
        test.startTest();
        try{
            conta.Email__c = 'contato2@teste.com';
            update conta;
        }catch(Exception e){
            naoPermitiuCadastrarEmailJaExistenteEmUmContato = true;
        }
        test.stopTest();

        System.assert(naoPermitiuCadastrarEmailJaExistenteEmUmContato);
     }

     @isTest static void devePermitirAtualizarEmailDeContaComEmailDeContatoDaMesmaConta() {
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        Contact contato = TestUtils.criarContato(conta, true);

        Account conta2 = TestUtils.criarConta(false);
        conta2.Email__c = 'conta2@teste.com';
        conta2.Numero_do_Documento_1__c = '00900558105';
        insert conta2;
        
        Contact contato2 = TestUtils.criarContato(conta2, false);
        contato2.Email = 'contato2@teste.com';
        insert contato2;
        
        test.startTest();
        conta2.Email__c = 'contato2@teste.com';
        update conta2;
        test.stopTest();

        Account contaAValidar = [SELECT Id FROM Account WHERE Email__c = 'contato2@teste.com' LIMIT 1];
        System.assert(contaAValidar != null);
     }
}