@isTest
public class CalculadoraLimiteDeCreditoControllerTest {
    @isTest
    static void executarTest(){

        ParametrosLimiteDeCredito__mdt parametros = [SELECT LimiteDeCredito__c, PesoCompra__c, PesoDispositivo__c, PesoPagamento__c, PesoPotencialDeConsumo__c, PesoRelacionados__c, PesoScoreGeral__c, PotencialDeConsumo__c FROM ParametrosLimiteDeCredito__mdt];
        
        List<CalculadoraLimiteDeCreditoController.FlowInput> inputs = new List<CalculadoraLimiteDeCreditoController.FlowInput>();
        CalculadoraLimiteDeCreditoController.FlowInput input = new CalculadoraLimiteDeCreditoController.FlowInput();

        input.potencialDeConsumo = 'g';
        input.relacionados       = 0;
        input.dispositivo        = 0;
        input.scoreGeral         = 0;
        input.pagamento          = 0;
        input.compra             = 0;

        input.pesoPotencialDeConsumo   = parametros.PesoPotencialDeConsumo__c;
        input.potencialDeConsumoDePara = parametros.PotencialDeConsumo__c;
        input.pesoRelacionados         = parametros.PesoRelacionados__c;
        input.limitesDeCredito         = parametros.LimiteDeCredito__c;
        input.pesoDispositivo          = parametros.PesoDispositivo__c;
        input.pesoScoreGeral           = parametros.PesoScoreGeral__c;
        input.pesoPagamento            = parametros.PesoPagamento__c;
        input.pesoCompra               = parametros.PesoCompra__c;
       
        inputs.add(input);

        Test.startTest();
            List<CalculadoraLimiteDeCreditoController.FlowOutput> outputs6Parcelas = CalculadoraLimiteDeCreditoController.executar(inputs);

            inputs[0].potencialDeConsumo = 'a';
            inputs[0].relacionados       = 1000;
            inputs[0].dispositivo        = 1000;
            inputs[0].scoreGeral         = 1000;
            inputs[0].pagamento          = 1000;
            inputs[0].compra             = 1000;

            List<CalculadoraLimiteDeCreditoController.FlowOutput> outputs1Parcela = CalculadoraLimiteDeCreditoController.executar(inputs);
        Test.stopTest();

        System.assertEquals(outputs6Parcelas[0].carencia, '6 parcelas');
        System.assertEquals(outputs1Parcela[0].carencia, '1 parcela');
        
    }

    @isTest
    static void executarExcecaoTest(){
        List<CalculadoraLimiteDeCreditoController.FlowInput> inputs = new List<CalculadoraLimiteDeCreditoController.FlowInput>();
        CalculadoraLimiteDeCreditoController.FlowInput input = new CalculadoraLimiteDeCreditoController.FlowInput();

        Test.startTest();
            List<CalculadoraLimiteDeCreditoController.FlowOutput> outputs = CalculadoraLimiteDeCreditoController.executar(inputs);
        Test.stopTest();

        System.assertEquals(outputs[0].ocorreuExcecao, true);
    }

    @isTest 
    static void calcularLimiteDeCreditoTest(){

        Opportunity oportunidade = new Opportunity();
        oportunidade.Tipo_da_Oportunidade__c = OpportunityPickListsValues.ADESAO;
        oportunidade.ClearSale_Potencial_de_Consumo__c = 'a';   
        oportunidade.ClearSale_Relacionados__c         = 200;
        oportunidade.ClearSale_Score_Geral__c          = 500; 
        oportunidade.ClearSale_Dispositivo__c          = 480;
        oportunidade.ClearSale_Pagamento__c            = 500;
        oportunidade.ClearSale_Compra__c               = 600;

        Test.startTest();
            CalculadoraLimiteDeCreditoController.calcularLimiteDeCredito(oportunidade);
        Test.stopTest();

        System.assertEquals(oportunidade.Limite_de_Credito__c != null, true);

    }
}