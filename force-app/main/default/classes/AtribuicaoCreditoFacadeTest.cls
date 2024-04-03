@isTest
public class AtribuicaoCreditoFacadeTest {

    @isTest
    public static void deveIniciarProcessoDeAtribuicaoDeCreditoAoDispararEventoDeAtribuicaoDeCreditoTest() {
        Account conta = TestUtils.criarConta(true);
        Contact contato = TestUtils.criarContato(conta, true);
        Entitlement direito = TestUtils.criarDireito(true, conta);
        Administracao_de_Assuntos__c assunto = TestUtils.criarAssunto(true, direito);
        Case caso = TestUtils.criarCaso(true, conta, contato, assunto);
        
        Atribuicao_Credito_Event__e event = new Atribuicao_Credito_Event__e();
        event.CasoId__c = caso.Id;
        event.Credito__c = 200.00;
        event.Preco_Lista__c = 200.00;
        event.Ciclos_Restantes__c = 11;
        event.Quantidade__c = 7;
        
        
        Test.startTest();
        Database.SaveResult sr = EventBus.publish(event);
        Test.getEventBus().deliver();
        Test.stopTest();
        
        List<Carta_de_Credito__c> cartas = [SELECT Id FROM Carta_de_Credito__c];
        System.assertEquals(1, cartas.size(), 'Deveria ter criado uma carta de crédito');
        
		List<Resgate_de_Credito__c> resgates = [SELECT Id FROM Resgate_de_Credito__c];
        System.assertEquals(1, resgates.size(), 'Deveria ter criado um resgate de crédito');
    }
}