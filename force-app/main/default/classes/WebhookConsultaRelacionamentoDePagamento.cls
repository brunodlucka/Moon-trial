//ConsultaRelacionamentoDePagamentoTest
@RestResource (urlMapping = '/ConsultaRelacionamentoPagamento/*')
global with sharing class WebhookConsultaRelacionamentoDePagamento {

    @HttpGet
    global static void obterRelacionamentosDePagamento() {

        ResgateRepository resgateRepo = new ResgateRepository();
        QuoteLineRepository quoteLineRepo = new QuoteLineRepository();
        ItemDeManutencaoRepository itemDeManutencaoRepo = new ItemDeManutencaoRepository();

        RestRequest request = RestContext.request;
        String idVindi = request.params.get('idVindi');
        String idFatura = request.params.get('idFatura');
        String bodyRetorno;

        if(String.isEmpty(idVindi) || String.isEmpty(idFatura)){
            bodyRetorno = 'Erro: Os parâmetros não podem ser nulos ou vazios!';
            RestResponse response = obterRestResponse(400,Blob.valueOf(bodyRetorno));
        }else {

            Boolean itemComVinculoFatura = false;

            List<Item_de_manutencao__c> itens = itemDeManutencaoRepo.obterItensDeManutencaoPorIdDaFatura(idFatura, idVindi);

            for (Item_de_manutencao__c item : itens) {
                if(String.isNotEmpty(item.IdFaturaVindi__c) && item.IdFaturaVindi__c == idFatura){
                    itemComVinculoFatura = true;
                    break;
                }
            }

            List<SBQQ__QuoteLine__c> linhas = itemComVinculoFatura ? new List<SBQQ__QuoteLine__c>() : quoteLineRepo.obterPorIdVindiDaConta(idVindi);
            List<Resgate__c> resgates = resgateRepo.obterDadosDeComplemento(idVindi);
            

            if(linhas.size() > 0 || itens.size() > 0 || resgates.size() > 0){

                RetornoRelacionamentoDePagamentoUseCase useCase = new RetornoRelacionamentoDePagamentoUseCase(linhas, itens, resgates);
                bodyRetorno = useCase.construirResultado();

                if(bodyRetorno.startsWith('ERRO')){
                    RestResponse response = obterRestResponse(400,Blob.valueOf(bodyRetorno));
                }else {
                    RestResponse response = obterRestResponse(200,Blob.valueOf(bodyRetorno));
                }

            }else {
                bodyRetorno = 'Atenção: Nenhum resultado encontrado para os parâmetros informados!';
                RestResponse response = obterRestResponse(200,Blob.valueOf(bodyRetorno));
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