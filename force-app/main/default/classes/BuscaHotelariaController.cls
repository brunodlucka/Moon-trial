@RestResource (urlMapping = '/buscaHotelaria/*')
global with sharing class BuscaHotelariaController {

    public static Integer limite = Integer.valueof(ParametrosHotelaria__mdt.getInstance('BuscaHotelariaAPI').LimiteDeRegistros__c);

    @HttpGet
    global static void obterRegistros() {

        RestRequest request = RestContext.request;
        String palavraChave = StringUtils.removerCaracterEspecial(request.params.get('searchText'));

        if (palavraChave == null || palavraChave.length() < 2) {
            Blob bodyRetorno = (palavraChave == null || String.isBlank(palavraChave)) ? obterMensagemErro('nulo') : obterMensagemErro('minimoCaracteres');
            RestResponse response = obterRestResponse(400,bodyRetorno);
        }else{

            List<Sinonimo__c> informacoesHotelaria = obterInformacoesHotelaria(palavraChave);

            if(informacoesHotelaria.size() > 0){
                RestResponse response = obterRestResponse(200,Blob.valueOf(construirResultado(informacoesHotelaria)));
            }else{
                RestResponse response = obterRestResponse(404,obterMensagemErro('naoEncontrado'));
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

    private static String construirResultado(List<Sinonimo__c> informacoesHotelaria){

        Map<String, List<ResultadoHotelaria>> agrupadoPorTipoDeRegistro = new Map<String, List<ResultadoHotelaria>>();
        Map<String,Boolean> atingiuLimite = new Map<String,Boolean>();

        atingiuLimite.put('Hoteis',false);
        atingiuLimite.put('Bairros',false);
        atingiuLimite.put('Cidades',false);
        atingiuLimite.put('Estados',false);
        atingiuLimite.put('Paises',false);

        agrupadoPorTipoDeRegistro.put('Hoteis',null);
        agrupadoPorTipoDeRegistro.put('Bairros',null);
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
                if(agrupadoPorTipoDeRegistro.get(tipoDeRegistro).size() == limite){
                    if(!atingiuLimite.get(tipoDeRegistro)) atingiuLimite.put(tipoDeRegistro,true);
                }else {
                    agrupadoPorTipoDeRegistro.get(tipoDeRegistro).add(resultado);
                }
                
            }
            
        }

        for (String tipo : atingiuLimite.keySet()) {
            if(atingiuLimite.get(tipo)){
                List<ResultadoHotelaria> listaFormatada = formatarResultadoAtingiuLimite(tipo, agrupadoPorTipoDeRegistro.get(tipo));
                agrupadoPorTipoDeRegistro.put(tipo,listaFormatada);
            }
        }

        return JSON.serialize(agrupadoPorTipoDeRegistro);
    }

    private static List<ResultadoHotelaria> formatarResultadoAtingiuLimite(String tipo, List<ResultadoHotelaria> listaResultadoHotelaria){

        List<ResultadoHotelaria> listaAtualizada = new List<ResultadoHotelaria>();
        ResultadoHotelaria resultadoAtualizado = new ResultadoHotelaria();
        String idsConcatenados = '';
        String nome = String.format('Foram encontrados {0} {1} ou mais. Por favor, filtre melhor a busca!', new List<String> { String.valueOf(limite), tipo.ToLowerCase()});

        for(ResultadoHotelaria resultado : listaResultadoHotelaria){
            idsConcatenados += resultado.id + ',';
        }
        resultadoAtualizado.nome = nome;
        resultadoAtualizado.id = idsConcatenados.substringBeforeLast(',');
        listaAtualizada.add(resultadoAtualizado);

        return listaAtualizada;
    }

    private static List<Sinonimo__c> obterInformacoesHotelaria(String palavraChave){

        String palavraChaveFormatada = '%' + palavraChave + '%';

        List<Sinonimo__c> sinonimosLista = [SELECT Id, Name, Administracao_Hotelaria__c, Administracao_Hotelaria__r.Hotel_Omnibees__c, 
                                                   Administracao_Hotelaria__r.Cidade_Omnibees__c, Administracao_Hotelaria__r.RecordType.DeveloperName, 
                                                   Administracao_Hotelaria__r.Estado_Omnibees__c, Administracao_Hotelaria__r.Bairro__c
                                            FROM Sinonimo__c 
                                            WHERE Administracao_Hotelaria__r.Ativo__c = true
                                                AND ((NomeNormalizado__c LIKE: palavraChaveFormatada AND Ativo__c = true)
                                                OR Administracao_Hotelaria__r.Nome_Normalizado__c LIKE: palavraChaveFormatada)
                                                    ORDER BY Administracao_Hotelaria__r.RecordType.DeveloperName, 
                                                                Administracao_Hotelaria__r.MontrealIndica__c DESC, 
                                                                Administracao_Hotelaria__r.HotelDestaque__c DESC, 
                                                                Name ASC];

        return sinonimosLista;

    }

    private static String obterNome(Sinonimo__c sinonimo){
        String tipoDeRegistro = sinonimo.Administracao_Hotelaria__r.RecordType.DeveloperName;

        switch on tipoDeRegistro.toLowerCase() {
            when 'hoteis' {
                return sinonimo.Administracao_Hotelaria__r.Hotel_Omnibees__c;
            }
            when 'bairros' {
                return sinonimo.Administracao_Hotelaria__r.Bairro__c;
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
                mensagem = '{"error": "O minimo de caracteres esperado para o parâmetro é 2!"}';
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