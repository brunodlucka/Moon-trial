/**
 * @Author: Gabriel Oliveira
 * @Descrição: Web Service para obter Produtos via Site Montreal. 
 * @Data: 27/10/2021
 */

@RestResource (urlMapping = '/montreal/produtos/*')
global with sharing class ProdutosMontrealController {

    @HttpGet
    global static List<PricebookEntry> obterProdutosPeloPricebookId() {
        RestRequest request = RestContext.request;
        System.debug('Request URI: ' + request.requestURI);
        String pricebookId = request.requestURI.substring(request.requestURI.lastIndexOf('/')+1);
        System.debug('Id do Pricebook: ' + pricebookId);
        return new PricebookEntryRepository().obterProdutosParaMontreal(pricebookId);
    }
}