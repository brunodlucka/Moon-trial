@isTest
public class AtribuicaoCreditoFacadeTest {

    @TestSetup
    static void makeData() {
        Account conta = TestUtils.criarConta(true);
        Contact contato = TestUtils.criarContato(conta, true);
        Entitlement direito = TestUtils.criarDireito(true, conta);
        Administracao_de_Assuntos__c assunto = TestUtils.criarAssunto(true, direito);
        Case caso = TestUtils.criarCaso(true, conta, contato, assunto);
    }

    @isTest
    public static void deveRealizarAtribuicaoDeCreditoOriundaDeReducaoDeDiariasTest() {
        Case caso = TestUtils.obterPrimeiroCasoEncontrado();

        Atribuicao_Credito_Event__e event = new Atribuicao_Credito_Event__e();
        event.CasoId__c = caso.Id;
        event.Credito__c = 300.00;
        event.Reducao__c = true;
        event.ValorAbatimentoFaturas__c = 100;
        event.ValorDescontoMensalidade__c = 150;
        
        Test.startTest();
        Database.SaveResult sr = EventBus.publish(event);
        Test.stopTest();

        Test.getEventBus().deliver();

        Carta_de_Credito__c carta = [SELECT Id FROM Carta_de_Credito__c WHERE Origem__c =: CartaDeCreditoPickListsValues.REDUCAO_DIARIAS LIMIT 1];
        List<Resgate__c> resgates = [SELECT Id, RecordTypeId FROM Resgate__c ORDER BY Name];

        System.assertNotEquals(null, carta, 'Deve ter criado uma carta de crédito de origem Redução');
        System.assertEquals(2, resgates.size(), 'Deve ter gerado dois resgates');
        System.assertEquals(ResgateTipoDeRegistro.DESCONTO_MENSALIDADE, resgates[0].RecordTypeId, 'O primeiro resgate criado deve ser de desconto mensalidade');
        System.assertEquals(ResgateTipoDeRegistro.ABATIMENTO_FATURAS, resgates[1].RecordTypeId, 'O segundo resgate criado deve ser de abatimento de faturas');
        
        Resgate_de_Credito__c resgateDeCreditoDescontoMensalidade = [SELECT Id, Valor_resgatado__c FROM Resgate_de_Credito__c WHERE Resgate__c =: resgates[0].Id LIMIT 1];
        Resgate_de_Credito__c resgateDeCreditoAbatimentoFaturas = [SELECT Id, Valor_resgatado__c FROM Resgate_de_Credito__c WHERE Resgate__c =: resgates[1].Id LIMIT 1];

        System.assertEquals(150, resgateDeCreditoDescontoMensalidade.Valor_resgatado__c, 'O valor resgatado de desconto mensalidade deve ser o informado no evento');
        System.assertEquals(100, resgateDeCreditoAbatimentoFaturas.Valor_resgatado__c, 'O valor resgatado de abatimento de faturas deve ser o informado no evento');
    }

    @isTest
    public static void deveRealizarAtribuicaoDeCreditoDeManutencaoDiferenteDeReducaoDeDiariasTest() {
        Case caso = TestUtils.obterPrimeiroCasoEncontrado();

        Atribuicao_Credito_Event__e event = new Atribuicao_Credito_Event__e();
        event.CasoId__c = caso.Id;
        event.Credito__c = 200.00;
        event.Reducao__c = false;
        event.Preco_Lista__c = 200.00;
        event.Ciclos_Restantes__c = 11;
        event.Quantidade__c = 7;
        
        Test.startTest();
        Database.SaveResult sr = EventBus.publish(event);
        Test.stopTest();

        Test.getEventBus().deliver();

        Carta_de_Credito__c carta = [SELECT Id FROM Carta_de_Credito__c WHERE Origem__c !=: CartaDeCreditoPickListsValues.REDUCAO_DIARIAS LIMIT 1];
        Resgate__c resgate = [SELECT Id, RecordTypeId FROM Resgate__c LIMIT 1];
        Resgate_de_Credito__c resgateDeCredito = [SELECT Id, Valor_resgatado__c FROM Resgate_de_Credito__c LIMIT 1];

        System.assertNotEquals(null, carta, 'Deve ter criado uma carta de crédito de origem diferente de Redução');
        System.assertEquals(ResgateTipoDeRegistro.DESCONTO_MENSALIDADE, resgate.RecordTypeId, 'Deve ter criado um resgate de desconto mensalidade');
        System.assertEquals(200, resgateDeCredito.Valor_resgatado__c, 'O valor resgatado com base nos critérios do evento deve ser o valor de crédito');
    }
}