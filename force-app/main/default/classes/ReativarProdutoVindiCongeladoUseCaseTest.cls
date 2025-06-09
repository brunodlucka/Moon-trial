@isTest
public class ReativarProdutoVindiCongeladoUseCaseTest {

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
    }
    
    @isTest 
    public static void executeTest(){

        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();
		multiStaticMock.validarOrdemChamada();
        StaticResourceCalloutMock putProduct1 = new StaticResourceCalloutMock();
        putProduct1.setStaticResource('PutProductItemsResource');
        multiStaticMock.addRequestMock('callout:Vindi/product_items/872082{1}', putProduct1);

        Datetime executionTime = Datetime.now().addMinutes(1);
        String cronExpression = 
        executionTime.second() + ' ' + 
        executionTime.minute() + ' ' + 
        executionTime.hour() + ' ' + 
        executionTime.day() + ' ' + 
        executionTime.month() + ' ? ' + 
        executionTime.year();

        List<String> idsProduto = new List<String>{'872082'};
        ReativarProdutoVindiCongeladoUseCase job = new ReativarProdutoVindiCongeladoUseCase(idsProduto);

        Test.setMock(HttpCalloutMock.class, multiStaticMock);
        Test.startTest();
            System.schedule('(Vindi) Reativar Produto Id: 872082', cronExpression, job);
        Test.stopTest();
    }
}