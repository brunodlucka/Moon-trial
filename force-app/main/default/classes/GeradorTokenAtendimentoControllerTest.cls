@isTest
public with sharing class GeradorTokenAtendimentoControllerTest {
    @isTest 
    public static void gerarTokenTest(){
        
        List<GeradorTokenAtendimentoController.FlowOutputs> outputs = new List<GeradorTokenAtendimentoController.FlowOutputs>();

        Test.startTest();
            outputs = GeradorTokenAtendimentoController.gerarToken();
        Test.stopTest();

        System.assert(outputs[0].token != null);
    }
}