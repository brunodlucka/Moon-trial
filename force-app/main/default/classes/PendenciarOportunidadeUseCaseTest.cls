@isTest
public class PendenciarOportunidadeUseCaseTest {
    @TestSetup
    static void makeData() {
        Account conta = TestUtils.criarConta(true);
        Contact contato = TestUtils.criarContato(conta, true);
        
        Opportunity opp = TestUtils.criarOportunidade(conta, 'Cartão de Crédito', false);
        opp.StageName = OpportunityPickListsValues.VALIDACAO_DADOS_BANCARIOS;
        opp.Tipo_da_Oportunidade__c = OpportunityPickListsValues.ADESAO;
        insert opp;

        Request_Parameters__c request = new Request_Parameters__c();
        request.Name = 'DeletaAssinaturaVindi';
        request.Endpoint__c = '/subscriptions/';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'DELETE';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'Vindi';
        insert request;
    }

    @isTest
    public static void devePendenciarOportunidadeComSucessoTest() {
        StaticResourceCalloutMock mockDeletaAssinaturaVindi = new StaticResourceCalloutMock();
        mockDeletaAssinaturaVindi.setStaticResource('DeleteAssinaturaVindiResource');
        Test.setMock(HttpCalloutMock.class, mockDeletaAssinaturaVindi);

        String jsonWebHook = '{"charge":{"payment_method":{"type":"PaymentMethod::CreditCard","public_name":"Cartão de crédito"},"last_transaction":{"gateway_message":"Transação não permitida"},"due_at":"2024-04-25T02:59:59.000Z","customer":{"id":"1894520"},"bill":{"id":"12880070"},"attempt_count":1,"amount":"499.24"}}';
        String customerVindiId = '1260087';
        Decimal tentativa = 1;

        Test.startTest();
        new PendenciarOportunidadeUseCase(customerVindiId, jsonWebHook, tentativa).executar();
        Test.stopTest();

        System.debug(JSON.serializePretty([SELECT Id, Excecao__c FROM Log__c WHERE Tipo__c =: LogTipo.EXCECAO ORDER BY CreatedDate DESC]));

        Opportunity oppPendenciada = [SELECT Id, StageName FROM Opportunity LIMIT 1];
        Account contaAtualizada = [SELECT Id, Id_Assinatura_Vindi__c FROM Account LIMIT 1];

        Assert.isTrue(oppPendenciada.StageName == OpportunityPickListsValues.PENDENTE);
        Assert.isNull(contaAtualizada.Id_Assinatura_Vindi__c);
    }

    @isTest
    public static void deveGerarUmaNovaTentativaDePendenciarPorFaltaDeIdVindiTest() {
        StaticResourceCalloutMock mockDeletaAssinaturaVindi = new StaticResourceCalloutMock();
        mockDeletaAssinaturaVindi.setStaticResource('DeleteAssinaturaVindiResource');
        Test.setMock(HttpCalloutMock.class, mockDeletaAssinaturaVindi);

        String jsonWebHook = '{"charge":{"payment_method":{"type":"PaymentMethod::CreditCard","public_name":"Cartão de crédito"},"last_transaction":{"gateway_message":"Transação não permitida"},"due_at":"2024-04-25T02:59:59.000Z","customer":{"id":"1894520"},"bill":{"id":"12880070"},"attempt_count":1,"amount":"499.24"}}';
        String customerVindiId = 'fake_id';
        Decimal tentativa = 5;

        Test.startTest();
        new PendenciarOportunidadeUseCase(customerVindiId, jsonWebHook, tentativa).executar();
        Test.stopTest();

        Opportunity oppSemAlteracao = [SELECT Id, StageName FROM Opportunity LIMIT 1];

        System.assertNotEquals(OpportunityPickListsValues.PENDENTE, oppSemAlteracao.StageName);
    }

    
    @isTest
    public static void deveGerarUmaNovaTentativaDePendenciarPorFalhaNaVindiTest() {
        String jsonWebHook = '{"charge":{"payment_method":{"type":"PaymentMethod::CreditCard","public_name":"Cartão de crédito"},"last_transaction":{"gateway_message":"Transação não permitida"},"due_at":"2024-04-25T02:59:59.000Z","customer":{"id":"1894520"},"bill":{"id":"12880070"},"attempt_count":1,"amount":"499.24"}}';
        String customerVindiId = '1260087';
        Decimal tentativa = 5;

        Test.startTest();
        new PendenciarOportunidadeUseCase(customerVindiId, jsonWebHook, tentativa).executar();
        Test.stopTest();

        Opportunity oppSemAlteracao = [SELECT Id, StageName FROM Opportunity LIMIT 1];

        System.assertNotEquals(OpportunityPickListsValues.PENDENTE, oppSemAlteracao.StageName);
    }
}