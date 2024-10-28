@RestResource (urlMapping = '/carrinho/*')
global with sharing class CarrinhoWebhookController {
    
    @HttpGet
    global static void obterRegistros() {

        RestRequest request = RestContext.request;
        String token = request.params.get('token');
        String bodyRetorno;

        CarrinhoDeReservaRepository carrinhoRepo = new CarrinhoDeReservaRepository();

        if(String.isEmpty(token)){
            bodyRetorno = 'Erro: O parâmetro de token não podem ser nulo!';
            RestResponse response = obterRestResponse(400,Blob.valueOf(bodyRetorno));
        }else {
            
            List<CarrinhoReserva__c> carrinho = carrinhoRepo.obterPorToken(token);

            if(carrinho.size() > 0){
                RestResponse response = obterRestResponse(200,Blob.valueOf(carrinho[0].DadosConsulta__c));
            }else {
                bodyRetorno = 'Atenção: Não encontramos registro de carrinho para o token informado!';
                RestResponse response = obterRestResponse(404,Blob.valueOf(bodyRetorno));
            }
        }
    }

    @HttpPost
    global static void criarAtualizarRegistros() {

        RestRequest request = RestContext.request;
        String token = request.params.get('token');
        Blob requestBody = RestContext.request.requestBody;

        String bodyRetorno;

        if(String.isEmpty(token) || requestBody == null){
            bodyRetorno = 'Erro: Os parâmetros de token e dados de consulta não podem ser nulos!';
            RestResponse response = obterRestResponse(400,Blob.valueOf(bodyRetorno));
        }else{
            
            string dadosConsulta = requestBody.toString();

            CarrinhoDeReservaUseCase carrinhoUseCase = new CarrinhoDeReservaUseCase('token',token,null,dadosConsulta);
            String retorno = carrinhoUseCase.criarAtualizarCarrinho();

            if(retorno.startsWith('ERRO')){
                RestResponse response = obterRestResponse(400,Blob.valueOf(retorno));
            }else {
                RestResponse response = obterRestResponse(200,Blob.valueOf(retorno));
            }
        }

    }

    private static RestResponse obterRestResponse(Integer codigoRetorno, Blob bodyRetorno){
        RestResponse response = RestContext.response;
        response.statusCode = codigoRetorno;
        response.addHeader('Content-Type', 'application/json');
        response.responseBody = bodyRetorno;
        return response;
    }
}