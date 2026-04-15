@isTest
public class CalcularPeriodosConsumadosUseCaseTest {

    @TestSetup
    static void makeData() {

        List<Request_Parameters__c> requests = new List<Request_Parameters__c>();

        Request_Parameters__c request = new Request_Parameters__c();
        request.Name = 'ConsultaFaturaVindi';
        request.Endpoint__c = '/bills';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'GET';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'Vindi';
        requests.add(request);

        request = new Request_Parameters__c ();
        request.Name = 'ConsultarPeriodosVindi';
        request.Endpoint__c = '/periods';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'GET';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'Vindi';
        requests.add(request);

        insert requests;        
    }

    @isTest
    public static void deveCalcularPeriodosConsumadosTest() {

        Log log = new Log();

        String jsonString = '{"id":1581595,"status":"active","uses":7,"cycles":12,"quantity":1,"created_at":"2026-03-02T13:58:07.000-03:00","updated_at":"2026-03-02T14:03:15.000-03:00","product":{"id":236614,"name":"Tranquilidade Duplo","code":null},"pricing_schema":{"id":1221860,"short_format":"R$ 0,00","price":"0.0","minimum_price":null,"schema_type":"flat","pricing_ranges":[],"created_at":"2026-03-02T14:03:15.000-03:00"},"discounts":[]}';

        String assinaturaVindiId = '1152337';

        AssinaturaVindiCallout.ProductItem productItem = (AssinaturaVindiCallout.ProductItem) JSON.deserialize(jsonString, AssinaturaVindiCallout.ProductItem.class);

        CalcularPeriodosConsumadosUseCase calcularPeriodosConsumadosUseCase = new CalcularPeriodosConsumadosUseCase(log, assinaturaVindiId, productItem);

        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();
        
        StaticResourceCalloutMock mockConsultarTodasAsFaturasPorAssinatura = new StaticResourceCalloutMock();
        mockConsultarTodasAsFaturasPorAssinatura.setStaticResource('GetConsultarTodasAsFaturasPorAssinaturaResource');
        multiStaticMock.addRequestMock('callout:Vindi/bills?sort_by=created_at&sort_order=desc&query=subscription_id=1152337+AND+status!=canceled&per_page=50', mockConsultarTodasAsFaturasPorAssinatura);

        StaticResourceCalloutMock mockObterPeriodosFuturos = new StaticResourceCalloutMock();
        mockObterPeriodosFuturos.setStaticResource('GetObterPeriodosFuturosResource');
        multiStaticMock.addRequestMock('callout:Vindi/periods?query=subscription_id%3A1152337+AND+start_at%3E%3D2026-09-01', mockObterPeriodosFuturos);

        StaticResourceCalloutMock mockObterUsosPorPeriodoResource = new StaticResourceCalloutMock();
        mockObterUsosPorPeriodoResource.setStaticResource('GetObterUsosPorPeriodoResource');
        multiStaticMock.addRequestMock('callout:Vindi/periods/20097797/usages', mockObterUsosPorPeriodoResource);

        Test.setMock(HttpCalloutMock.class, multiStaticMock);

        Test.startTest();
        calcularPeriodosConsumadosUseCase.calcular();
        Test.stopTest();
    }

}