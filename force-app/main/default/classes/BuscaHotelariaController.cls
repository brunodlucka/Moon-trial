@RestResource (urlMapping = '/buscaHotelaria/*')

global with sharing class BuscaHotelariaController {

    @HttpGet
    global static void obterRegistros() {

        String resultado;
        Blob resultadoErro;

        RestRequest request = RestContext.request;
        System.debug('Request URI --> ' + request.requestURI);
        String palavraChave = request.params.get('searchText');
        System.debug('palavraChave --> ' + palavraChave);

        if (palavraChave == null || palavraChave.length() < 3) {

            RestResponse response = RestContext.response;
            response.statusCode = 400;
            response.addHeader('Content-Type', 'application/json');
            response.responseBody = (palavraChave == null || String.isBlank(palavraChave)) ? obterMensagemErro('nulo') : obterMensagemErro('minimoCaracteres');

        }else{

            List<Sinonimo__c> informacoesHotelaria = obterInformacoesHotelaria(palavraChave);

            if(informacoesHotelaria.size() > 0){

                resultado = construirResultado(informacoesHotelaria);
                RestResponse response = RestContext.response;
                response.statusCode = 200;
                response.addHeader('Content-Type', 'application/json');
                response.responseBody = Blob.valueOf(resultado);

            }else{
                RestResponse response = RestContext.response;
                response.statusCode = 404;
                response.addHeader('Content-Type', 'application/json');
                response.responseBody = obterMensagemErro('naoEncontrado');
            }

        }

    }

    private static String construirResultado(List<Sinonimo__c> informacoesHotelaria){

        Map<String, List<ResultadoHotelaria>> agrupadoPorTipoDeRegistro = new Map<String, List<ResultadoHotelaria>>();

        agrupadoPorTipoDeRegistro.put('Hoteis',null);
        agrupadoPorTipoDeRegistro.put('Cidades',null);
        agrupadoPorTipoDeRegistro.put('Estados',null);
        agrupadoPorTipoDeRegistro.put('Paises',null);

        for (Sinonimo__c informacao : informacoesHotelaria) {

            String tipoDeRegistro = informacao.Administracao_Hotelaria__r.RecordType.DeveloperName;

            ResultadoHotelaria resultado = new ResultadoHotelaria();
            resultado.id = informacao.Administracao_Hotelaria__c;
            resultado.nome = obterNome(informacao);

            if (agrupadoPorTipoDeRegistro.get(tipoDeRegistro) == null) {

                List<ResultadoHotelaria> resultadoLista = new List<ResultadoHotelaria>();
                resultadoLista.add(resultado);

                agrupadoPorTipoDeRegistro.put(tipoDeRegistro, resultadoLista);
            }else{
                agrupadoPorTipoDeRegistro.get(tipoDeRegistro).add(resultado);
            }
            
        }

        return JSON.serialize(agrupadoPorTipoDeRegistro);
    }

    private static List<Sinonimo__c> obterInformacoesHotelaria(String palavraChave){

        String palavraChaveFormatada = '%' + palavraChave + '%';

        System.debug('palavraChaveFormatada --> ' + palavraChaveFormatada);

        List<Sinonimo__c> sinonimosLista = [SELECT Id, Name, Administracao_Hotelaria__c, Administracao_Hotelaria__r.Hotel_Omnibees__c, 
                                                   Administracao_Hotelaria__r.Cidade_Omnibees__c, Administracao_Hotelaria__r.RecordType.DeveloperName, 
                                                   Administracao_Hotelaria__r.Estado_Omnibees__c 
                                            FROM Sinonimo__c 
                                            WHERE Name like :palavraChaveFormatada AND Ativo__c = true 
                                            ORDER BY Administracao_Hotelaria__r.RecordType.DeveloperName, Name];

        System.debug('sinonimosLista --> ' + sinonimosLista);
        System.debug('sinonimosLista TAMANHO --> ' + sinonimosLista.size());

        return sinonimosLista;

    }

    private static String obterNome(Sinonimo__c sinonimo){
        String tipoDeRegistro = sinonimo.Administracao_Hotelaria__r.RecordType.DeveloperName;

        switch on tipoDeRegistro.toLowerCase() {
            when 'hoteis' {
                return sinonimo.Administracao_Hotelaria__r.Hotel_Omnibees__c;
            }
            when 'cidades' {
                return sinonimo.Administracao_Hotelaria__r.Cidade_Omnibees__c;
            }
            when 'estados'{
                return sinonimo.Administracao_Hotelaria__r.Estado_Omnibees__c;
            }
            when 'paises'{
                return sinonimo.Administracao_Hotelaria__r.Pais_Omnibees__c;
            }
            when else {
                return null;
            }
        }
        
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
    }

}