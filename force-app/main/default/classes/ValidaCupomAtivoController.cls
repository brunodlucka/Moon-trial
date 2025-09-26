@RestResource(urlMapping = '/validaCupomAtivo/*')
global with sharing class ValidaCupomAtivoController {
    
    @HttpGet
    global static void validarCupom() {
        Map<String,String> params = RestContext.request.params;
        RestContext.response.headers.put('Content-Type','application/json');

        // Extrai parâmetros
        String cupomParam   = params.get('cupom');
        String produtoParam = params.get('produto');
        String diariasParam = params.get('diarias');

        // Valida obrigatórios
        Map<String,Object> validation;
        if (!validateParam(cupomParam, 'cupom')) return;
        if (!validateParam(produtoParam, 'produto')) return;
        if (!validateParam(diariasParam, 'diarias')) return;

        // Busca cupom
        List<Cupom__c> cupons = CupomRepository.obterCupomPorNome(cupomParam);

        if (cupons.isEmpty()) {
            error('Cupom não encontrado.',404);
            return ;
        }

        //Parsing
        Cupom__c cupom = cupons[0];
        Integer diarias = 0;
        try {
            diarias = Integer.valueOf(diariasParam);
        } catch (Exception e) {
            error('Parâmetros Inválidos',400);
            return;
        }

        // Valida data de validade
        if (cupom.Validade__c != null && System.today() > cupom.Validade__c) {
            error('Cupom não aplicável: cupom expirado.',404);
            return;
        }

        String produto;
        if((produto = isProdutoPermitido(produtoParam, cupom)) == null){
            error('Cupom não aplicável: produto não permitido.',422);
            return;
        }
        if(!possuiMinimoDeDiarias(cupom, diarias)){
            error('Cupom não aplicável: diárias insuficientes.',422);
            return;
        }
        success('Cupom válido!',200);
    }

    public static Boolean possuiMinimoDeDiarias(Cupom__c cupom,Integer diarias){
        return diarias >= 1 && (cupom.QuantidadeMinimaDeDiarias__c == null || cupom.QuantidadeMinimaDeDiarias__c <= diarias);
    }

    public static String isProdutoPermitido(String produto,Cupom__c cupom) {
        String produtosPermitidos = cupom.ProdutosPermitidos__c; // multipicklist é texto com ; separados

        if (String.isBlank(produto) || String.isBlank(produtosPermitidos)) {
            return null;
        }

        List<String> listaPermitidos = new List<String>();
        for (String item : produtosPermitidos.split(';')) {
            listaPermitidos.add(item.trim());
        }

        return listaPermitidos.contains(produto) 
            ? produto 
            : null;
    }

    public static void error(String message,Integer status) {
        RestContext.response.statusCode = status;
        RestContext.response.responseBody = new ApiResponse(message, false).valueOf();
    }

    public static void success(String message,Integer status) {
        RestContext.response.statusCode = status;
        RestContext.response.responseBody = new ApiResponse(message, true).valueOf();
    }


    private static Boolean validateParam(String value, String paramName) {
        if (String.isBlank(value)) {
            RestContext.response.statusCode = 400;
            RestContext.response.responseBody = new ApiResponse('Parâmetro "' + paramName + '" é obrigatório',false).valueOf();
            return false;
        }
        return true;
    }

    public class ApiResponse {
        public String message  { get; set; }
        public Boolean is_valid { get; set; }

        // Corrige construtor (faltava setar is_error)
        public ApiResponse(String message, Boolean isValid) {
            this.message  = message;
            this.is_valid = isValid;
        }
        public Blob valueOf(){
            return Blob.valueOf(JSON.serialize(this));
        }
    }
}
