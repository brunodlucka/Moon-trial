/**
 * @Author: Daniel Fehnle
 * @Descrição: Classe de teste referente a AdicionarDiariaController
 * @Data: 10/08/2022
 */
@isTest
public class AdicionarDiariaControllerTest 
{
    @TestSetup
    static void criarDados()
    {
        Account conta = TestUtils.criarConta(true);
        Contact contato = TestUtils.criarContato(conta, true);
        Entitlement direito = TestUtils.criarDireito(true, conta);
        Administracao_de_Assuntos__c admAssunto = TestUtils.criarAssunto(true, direito);
        Case caso = TestUtils.criarCaso(true, conta, contato, admAssunto);
    }

    @isTest
    static void testGetProtocoloIdSuccess() 
    {
        Id casoId = [SELECT Id FROM Case].Id;
        String keyPrefix = Protocolo__c.sObjectType.getDescribe().getKeyPrefix();

        Test.startTest();
        String protocoloId = AdicionarDiariaController.getProtocoloId(casoId);
        Test.stopTest();

        System.assertEquals(protocoloId.left(3), Protocolo__c.sObjectType.getDescribe().getKeyPrefix(), 'Id diferente do Protocolo!');
    }

    @isTest
    static void testGetProtocoloIdError() 
    {
        Test.startTest();
        String protocoloId = AdicionarDiariaController.getProtocoloId(null);
        Test.stopTest();

        System.assertNotEquals(protocoloId.left(3), Protocolo__c.sObjectType.getDescribe().getKeyPrefix(), 'Id igual do Protocolo!');
    }    
}