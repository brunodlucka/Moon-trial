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
        System.debug('Request URI >>> ' + request.requestURI);
        // String email = request.requestURI.substring(request.requestURI.lastIndexOf('/')+1);
        String email = request.params.get('email');
        String cpf = request.params.get('cpf');
        System.debug('Email >>> ' + email);
        System.debug('CPF >>> ' + cpf);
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
        System.debug('Conta encontrada >>> ' + conta);

        if (conta == null) {
            RestResponse response = RestContext.response;
            response.statusCode = 404;
        }
        return conta;
    }

    @HttpPost
    global static AssinaturaMontrealUseCase.Response realizarAssinatura(String jsonRequest) {
        AssinaturaMontrealUseCase.Request assinaturaRequest = (AssinaturaMontrealUseCase.Request)JSON.deserialize(jsonRequest, AssinaturaMontrealUseCase.Request.class);
        return new AssinaturaMontrealUseCase().iniciar(assinaturaRequest);
    }
}