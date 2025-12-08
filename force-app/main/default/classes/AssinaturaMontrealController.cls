/**
 * @Author: Gabriel Oliveira / John Soares
 * @Descrição: Web Service para criação de Conta, Contato, Oportunidade e Cotação via Site Montreal. 
 * @Data: 08/10/2021
 */

@RestResource (urlMapping = '/montreal/assinatura/*')
global with sharing class AssinaturaMontrealController {

    @HttpGet
    global static Account obterConta() {
        RestRequest request = RestContext.request;
        // String email = request.requestURI.substring(request.requestURI.lastIndexOf('/')+1);
        String email = request.params.get('email');
        String cpf = request.params.get('cpf');
        Account conta;
        AccountRepository accountRepo = new AccountRepository();
        if (cpf == null && email == null) {
            RestResponse response = RestContext.response;
            response.statusCode = 400;
            return conta;
        }
        if (cpf != null && email != null) {
            conta = accountRepo.obterPeloCPF(cpf);
        }
        else if (cpf != null) {
            conta = accountRepo.obterPeloCPF(cpf);
        }
        else {
            conta = accountRepo.obterPeloEmail(email);
        }

        if (conta == null) {
            RestResponse response = RestContext.response;
            response.statusCode = 404;
        }
        return conta;
    }

    @HttpPost
    global static AssinaturaMontrealUseCase.Response realizarAssinatura() {
        RestRequest request = RestContext.request;
        String jsonRequest = request.requestBody.toString();
        
        AssinaturaMontrealUseCase.Request assinaturaRequest = (AssinaturaMontrealUseCase.Request)JSON.deserialize(jsonRequest, AssinaturaMontrealUseCase.Request.class);
        return new AssinaturaMontrealUseCase().iniciar(assinaturaRequest);
    }    
}