global with sharing class MyCallback implements SBQQ.CalculateCallBack {
    
    global void callback(String quoteJSON) {
        SBQQ.ServiceRouter.save('SBQQ.QuoteAPI.QuoteSaver', quoteJSON);  
    }
}