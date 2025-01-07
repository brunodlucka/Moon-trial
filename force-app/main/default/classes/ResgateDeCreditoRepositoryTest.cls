@isTest
public class ResgateDeCreditoRepositoryTest {

	@testSetup
    public static void setup() {
        Account conta = TestUtils.criarConta(true);
        Contact contato = TestUtils.criarContato(conta, true);
        
     	Entitlement direito = TestUtils.criarDireito(true, conta);
        Administracao_de_Assuntos__c assunto = TestUtils.criarAssunto(true, direito);

        Case caso = TestUtils.criarCaso(true, conta, contato, assunto);

        Resgate__c resgate = TestUtils.criarResgate(false, conta, caso);
        resgate.IdVindiFatura__c = null;
        insert resgate;    
        
        Carta_de_Credito__c carta1 = TestUtils.criarCartaDeCredito(caso, 200);
        carta1.DocEntry_SAP__c = '123123';
        insert carta1;
        
        TestUtils.criarResgateDeCredito(resgate, carta1, conta, 200, true);
    }
    
    @isTest
    public static void obterPorResgatesTest() {
        Resgate__c resgate = TestUtils.obterPrimeiroResgateEncontrado();
        List<Resgate_de_Credito__c> resgatesCredito = new ResgateDeCreditoRepository().obterPorResgates(new List<String>{resgate.Id});
        System.assertEquals(1, resgatesCredito.size());
    }

    @isTest 
    public static void obterResgatesDeCreditoParaReconciliacaoTest() {
        Carta_de_Credito__c carta = [SELECT Id FROM Carta_de_Credito__c LIMIT 1];
        List<Resgate_de_Credito__c> resgatesCredito = new ResgateDeCreditoRepository().obterResgatesDeCreditoParaReconciliacao(carta.Id);
        System.assertEquals(1, resgatesCredito.size());
    }
}