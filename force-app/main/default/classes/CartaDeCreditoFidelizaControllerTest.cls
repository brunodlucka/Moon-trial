@isTest
public class CartaDeCreditoFidelizaControllerTest {
    @TestSetup
    static void makeData(){

        Account conta = TestUtils.criarConta(true);
        Contact contato = TestUtils.criarContato(conta, true);
        Entitlement direito = TestUtils.criarDireito(true, conta);
        Administracao_de_Assuntos__c admAssunto = TestUtils.criarAssunto(true, direito);
        Case caso = TestUtils.criarCaso(true, conta, contato, admAssunto);
        Carta_de_Credito__c carta = TestUtils.criarCartaDeCredito(caso, 110.2);
        insert carta;
        
    }

    @isTest
    public static void testeSemId(){
        CartaDeCreditoFidelizaController.FlowInputs input = new CartaDeCreditoFidelizaController.FlowInputs();
        input.cartaDeCreditoId = null;
        List<CartaDeCreditoFidelizaController.FlowInputs> inputs = new List<CartaDeCreditoFidelizaController.FlowInputs>();
        inputs.add(input);

        Test.startTest();
            CartaDeCreditoFidelizaController.criarNoSAP(inputs);
        Test.stopTest();
    }

    @isTest
    public static void testeComId(){

        Id cartaId = [SELECT Id FROM Carta_de_Credito__c LIMIT 1].Id;
        CartaDeCreditoFidelizaController.FlowInputs input = new CartaDeCreditoFidelizaController.FlowInputs();
        input.cartaDeCreditoId = cartaId;
        List<CartaDeCreditoFidelizaController.FlowInputs> inputs = new List<CartaDeCreditoFidelizaController.FlowInputs>();
        inputs.add(input);

        Test.startTest();
            CartaDeCreditoFidelizaController.criarNoSAP(inputs);
        Test.stopTest();
    }

}