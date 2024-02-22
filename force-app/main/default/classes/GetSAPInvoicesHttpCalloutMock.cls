@isTest
public with sharing class GetSAPInvoicesHttpCalloutMock implements HttpCalloutMock {

    public Integer RequestCount {get; private set;}
    public Integer responseStatusCode {get; private set;}


    private Boolean isRespondSuccess() {

        return responseStatusCode >= 200 && responseStatusCode < 300;
    }

    private List<ParcelaSAPCallout.Parcela> parcelas;

    public GetSAPInvoicesHttpCalloutMock() {
        RequestCount = 0;

        parcelas = new List<ParcelaSAPCallout.Parcela>();
        responseStatusCode = 200;
    }

    public HTTPResponse respond (HTTPRequest request) { 
        
        RequestCount = RequestCount + 1;

        HttpResponse res =  new HttpResponse();

        res.setHeader('Content-Type', 'application/json');
        res.setStatusCode(this.responseStatusCode);

        if(isRespondSuccess()) {
            
            ParcelaSAPCallout.ParcelaListResponse responseData = new ParcelaSAPCallout.ParcelaListResponse();
    
            responseData.value = parcelas;
    
            res.setBody(Json.serialize(responseData));
        }

        else {

            // TODO: implementar objeto de retorno caso necessário
        }

    
        return res;

    }

    public GetSAPInvoicesHttpCalloutMock addItemResult(ParcelaSAPCallout.Parcela parcela) {

        if(parcela != null)
        parcelas.add(parcela);

        return this;
    }

    public GetSAPInvoicesHttpCalloutMock changeStatusCodeResponse(Integer statusCode) {

        this.responseStatusCode = statusCode;

        return this;
    }

    public static string createAStaticUrlForInvoices(string queryParams) {

       string urlConsulta = 'callout:SAP/Invoices' + (queryParams != null ? ('?' + queryParams.replaceAll(' ', '+')) : '');
    
        return urlConsulta;
    }
}