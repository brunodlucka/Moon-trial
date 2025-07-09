@isTest
public with sharing class BatchReativarProdutoCongeladoTest {
    @TestSetup
    static void makeData(){

        Request_Parameters__c request = new Request_Parameters__c();
        request.name = 'AtualizarProdutoNaAssinaturaVindi';
        request.Endpoint__c = '/product_items';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'PUT';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'Vindi';
        insert request;

        Account conta = TestUtils.criarConta(true);
        Contact contato = TestUtils.criarContato(conta, true);
        Entitlement direito = TestUtils.criarDireito(true, conta);
        Administracao_de_Assuntos__c assunto = TestUtils.criarAssunto(false, direito);
        assunto.Id_externo__c = IdExternoDeAdministracaodeAssuntos.CONGELAMENTO;
        insert assunto;

        Case caso = TestUtils.criarCaso(false, conta, contato, assunto);
        caso.Status = CasePickListsValues.FINALIZADO;
        caso.DataFimCongelamento__c = System.today();
        caso.ProdutosCongelados__c = '872082';
        insert caso;
    }

    @isTest 
    public static void executeTest(){

        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();
		multiStaticMock.validarOrdemChamada();
        StaticResourceCalloutMock putProduct1 = new StaticResourceCalloutMock();
        putProduct1.setStaticResource('PutProductItemsResource');
        multiStaticMock.addRequestMock('callout:Vindi/product_items/872082{1}', putProduct1);

        Test.setMock(HttpCalloutMock.class, multiStaticMock);
        Test.startTest();
            BatchReativarProdutoCongelado congeladoJob = new BatchReativarProdutoCongelado();
            Database.executeBatch(congeladoJob, 1);   
        Test.stopTest();
    }
}