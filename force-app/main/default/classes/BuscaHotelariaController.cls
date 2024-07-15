@RestResource (urlMapping = '/buscaHotelaria/*')

global with sharing class BuscaHotelariaController {

    @HttpGet
    global static String obterRegistros() {

        String resultado;

        RestRequest request = RestContext.request;
        System.debug('Request URI --> ' + request.requestURI);
        String palavraChave = request.params.get('searchText');
        System.debug('palavraChave --> ' + palavraChave);

        if (palavraChave == null || palavraChave.length() < 3) {
            RestResponse response = RestContext.response;
            response.statusCode = 400;
            response.responseBody = palavraChave == null ? obterMensagemErro('nulo') : obterMensagemErro('minimoCaracteres');
            return resultado;
        }else{

            List<Sinonimo__c> informacoesHotelaria = obterInformacoesHotelaria(palavraChave);

            if(informacoesHotelaria.size() > 0){

                resultado = construirResultado(informacoesHotelaria);
                RestResponse response = RestContext.response;
                response.statusCode = 200;
                return resultado;

            }else{
                RestResponse response = RestContext.response;
                response.statusCode = 404;
                response.responseBody = obterMensagemErro('naoEncontrado');
                return resultado;
            }

        }

    }

    private static String construirResultado(List<Sinonimo__c> informacoesHotelaria){

        List<ResultadoHotelaria> resultadoLista = new List<ResultadoHotelaria>();

        for (Sinonimo__c informacao : informacoesHotelaria) {

            ResultadoHotelaria resultado = new ResultadoHotelaria();
            resultado.id = informacao.Administracao_Hotelaria__c;
            resultado.nome = obterNome(informacao);
            resultado.tipoDeRegistro = informacao.Administracao_Hotelaria__r.RecordType.Name;

            resultadoLista.add(resultado);
        }

        System.debug('resultadoLista TAMANHO --> ' + resultadoLista.size());

        return JSON.serialize(resultadoLista);
    }

    private static List<Sinonimo__c> obterInformacoesHotelaria(String palavraChave){

        String palavraChaveFormatada = '%' + palavraChave + '%';

        System.debug('palavraChaveFormatada --> ' + palavraChaveFormatada);

        List<Sinonimo__c> sinonimosLista = [SELECT Id, Name, Administracao_Hotelaria__c, Administracao_Hotelaria__r.Hotel_Omnibees__c, 
                                                   Administracao_Hotelaria__r.Cidade_Omnibees__c, Administracao_Hotelaria__r.RecordType.Name 
                                            FROM Sinonimo__c 
                                            WHERE Name like :palavraChaveFormatada AND Ativo__c = true];

        System.debug('sinonimosLista --> ' + sinonimosLista);
        System.debug('sinonimosLista TAMANHO --> ' + sinonimosLista.size());

        return sinonimosLista;

    }

    private static String obterNome(Sinonimo__c sinonimo){
        String tipoDeRegistro = sinonimo.Administracao_Hotelaria__r.RecordType.Name;
        return tipoDeRegistro == 'Hotéis' ? sinonimo.Administracao_Hotelaria__r.Hotel_Omnibees__c : sinonimo.Administracao_Hotelaria__r.Cidade_Omnibees__c;
    }

    private static Blob obterMensagemErro(String tipo){

        String mensagem;

        switch on tipo {
            when 'nulo' {
                mensagem = '{"error": "O parâmetro não pode ser nulo!"}';
            }
            when 'minimoCaracteres' {
                mensagem = '{"error": "O minimo de caracteres esperado para o parâmetro é 3!"}';
            }
            when 'naoEncontrado' {
                mensagem = '{"error": "Nenhum registro foi encontrado para os parâmetros informados!"}';
            }
        }

        return Blob.valueOf(mensagem);
    }

    public class ResultadoHotelaria{
        public String id;
        public String nome;
        public String tipoDeRegistro;
    }

}