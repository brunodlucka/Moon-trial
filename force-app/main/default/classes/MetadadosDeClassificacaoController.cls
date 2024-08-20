@RestResource (urlMapping = '/v1/hoteis/metadadosclassificacao')
global with sharing class MetadadosDeClassificacaoController {
    
    @HttpGet
    global static void obterParametros() {

        List<Produtos> produtosList = new List<Produtos>();
        List<Cambio> cambioList     = new List<Cambio>();
        
        try {

            List<Conversao_Moeda_Omnibees__mdt> moedasMDT = obterConversaoMoedaMDT();
            List<Product2> listaProdutos = new ProductRepository().obterTodosProdutosValidos();

            for (Conversao_Moeda_Omnibees__mdt moeda : moedasMDT) {
                Cambio cambio = new Cambio();
                cambio.moeda  = moeda.CodigoDaMoeda__c;
                cambio.taxa   = moeda.Cambio__c;

                cambioList.add(cambio);
            }

            for (Product2 produto : listaProdutos) {

                Produtos produtos = new Produtos();
                produtos.id = produto.Id;
                produtos.code = produto.ProductCode;
                produtos.nome = produto.Name;
                produtos.valorMinimo = produto.Valor_Minimo__c;
                produtos.valorMaximo = produto.Valor_Maximo__c;

                produtosList.add(produtos);
            }

            Resultado resultado = new Resultado();
            resultado.cambio    = cambioList;
            resultado.produtos  = produtosList;

            RestRequest request = RestContext.request;

            RestResponse response = obterRestResponse(200,Blob.valueOf(JSON.serialize(resultado)));
            
        } catch (Exception ex) {
            RestResponse response = obterRestResponse(400,Blob.valueOf('{"error": '+ ex.getMessage() +'}'));
        }

    }

    private static List<Conversao_Moeda_Omnibees__mdt> obterConversaoMoedaMDT(){
        return [SELECT Cambio__c, CodigoDaMoeda__c FROM Conversao_Moeda_Omnibees__mdt];
    }

    private static RestResponse obterRestResponse(Integer codigoRetorno, Blob bodyRetorno){
        RestResponse response = RestContext.response;
        response.statusCode = codigoRetorno;
        response.addHeader('Content-Type', 'application/json');
        response.responseBody = bodyRetorno;
        return response;
    }

    public class Resultado{
        List<Cambio> cambio;
        List<Produtos> produtos;
    }

    public class Cambio{
        public String moeda;
        public Decimal taxa;
    }

    public class Produtos{
        public String id;
        public String nome;
        public String code;
        public Decimal valorMinimo;
        public Decimal valorMaximo;
    }

}