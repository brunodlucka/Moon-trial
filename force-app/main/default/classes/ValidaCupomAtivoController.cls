@RestResource(urlMapping = '/validaCupomAtivo/*')
public with sharing class ValidaCupomAtivoController {

    @HttpGet
    global static ApiResponse validarCupom() {
        Map<String,String> params = RestContext.request.params;

        // Extrai parâmetros
        String cupomParam   = params.get('cupom');
        String produtoParam = params.get('produto');
        String diariasParam = params.get('diarias');

        // Valida obrigatórios
        ApiResponse validation;
        if ((validation = validateParam(cupomParam, 'cupom'))   != null) return validation;
        if ((validation = validateParam(produtoParam, 'produto')) != null) return validation;
        if ((validation = validateParam(diariasParam, 'diarias')) != null) return validation;

        // Busca cupom
        List<Cupom__c> cupons = CupomRepository.obterCupomPorNome(cupomParam);

        if (cupons.isEmpty()) {
            RestContext.response.statusCode = 404;
            return ApiResponse.error('Cupom não encontrado');
        }

        Cupom__c cupom = cupons.first();

        // Valida data de validade
        if (cupom.Validade__c != null && System.today() > cupom.Validade__c) {
            RestContext.response.statusCode = 404;
            return ApiResponse.error('Cupom expirado');
        }

        RestContext.response.statusCode = 200;
        return ApiResponse.success('Cupom válido!');
    }

    private static ApiResponse validateParam(String value, String paramName) {
        if (String.isBlank(value)) {
            RestContext.response.statusCode = 400;
            return ApiResponse.error('Parâmetro "' + paramName + '" é obrigatório');
        }
        return null;
    }

    public class ApiResponse {
        public String message  { get; set; }
        public Boolean is_valid { get; set; }
        public Boolean is_error { get; set; }

        // Corrige construtor (faltava setar is_error)
        public ApiResponse(String message, Boolean isValid, Boolean isError) {
            this.message  = message;
            this.is_valid = isValid;
            this.is_error = isError;
        }

        public static ApiResponse error(String message) {
            return new ApiResponse(message, false, true);
        }

        public static ApiResponse success(String message) {
            return new ApiResponse(message, true, false);
        }
    }
}
