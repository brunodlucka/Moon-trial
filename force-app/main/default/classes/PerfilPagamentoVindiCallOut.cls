public class PerfilPagamentoVindiCallOut extends BaseCallOut {

    Log log;

    public PerfilPagamentoVindiCallOut() {
        this.log = new Log();
    }

    public PerfilPagamentoVindiCallOut(Log log) {
        this.log = log;
    }

    public ResultadoTokenizacao tokenizar(String body) {

        String chavePublicaVindi = ConfiguracaoEmpresaUtils.obterChavePublicaVindi();

        Blob blobChave = Blob.valueOf(chavePublicaVindi + ':');
        String base64 = EncodingUtil.base64Encode(blobChave);
        String token = 'Basic ' + base64;

        Map<String,String> headers = new Map<String,String>();
        headers.put(CONTENT_TYPE, APPLICATION_JSON);
        headers.put(AUTHORIZATION, token);

        HttpRestBuilder builder = new HttpRestBuilder();
        response = builder
        .setEndpoint(ConfiguracaoEmpresaUtils.obterEndpointTokenizacaoVindi())
        .setBody(body)
        .setHeader(headers)
        .setMethod('POST')
        .send();

        if(erroServico())
            throw new  CallOutVindiException('endpoint:' + builder.getHttpRequest().getendpoint() + '  -  Request body:' + builder.getHttpRequest().getBody() +'  -  Response body:'+ response.getBody());

        ResultadoTokenizacao result = new ResultadoTokenizacao();
        result.statusCode = response.getStatusCode();
        result.ok = response.getStatusCode() >= 200 && response.getStatusCode() < 300;
        result.body = response.getBody();

        return result;
    }

    public PaymentProfileResponse cadastrar(PaymentProfileRequest paymentProfileRequest) {

        HttpRestBuilder builder = new HttpRestBuilder();
        response = builder
        .setCustomSettings('CriaPerfilPagamentoVindi')
        .setBody((JSON.serialize(paymentProfileRequest)))
        .send();

        if(erroServico())
            throw new  CallOutVindiException('endpoint:' + builder.getHttpRequest().getendpoint() + '  -  Request body:' + builder.getHttpRequest().getBody() +'  -  Response body:'+ response.getBody());

        PaymentProfileResponse paymentResponse = (PaymentProfileResponse)JSON.deserialize(response.getBody(), PaymentProfileResponse.class);

        this.log.add(builder.getHttpRequest(), response, LogTipo.INTEGRACAO_VINDI);
        return paymentResponse;
    }

    public PaymentProfileResponse verificarCartaoCredito(String paymentProfileId) {

        HttpRestBuilder builder = new HttpRestBuilder();
        response = builder
        .setCustomSettings('CriaPerfilPagamentoVindi')
        .addPath('/' + paymentProfileId)
        .addPath('/verify')
        .send();

        if(erroServico())
            throw new  CallOutVindiException('endpoint:' + builder.getHttpRequest().getendpoint() + '  -  Request body:' + builder.getHttpRequest().getBody() +'  -  Response body:'+ response.getBody());

        PaymentProfileResponse paymentResponse = (PaymentProfileResponse)JSON.deserialize(response.getBody().replace('transaction', 'transaction_z'), PaymentProfileResponse.class);

        this.log.add(builder.getHttpRequest(), response, LogTipo.INTEGRACAO_VINDI);
        return paymentResponse;
    }

    public void excluir(String paymentProfileId) {
        PaymentProfile paymentProfile;

        HttpRestBuilder builder = new HttpRestBuilder();
        response = builder
        .setCustomSettings('ExcluirPerfilPagamentoVindi')
        .addPath('/' + paymentProfileId)
        .send();

        if(sucesso()){
            PaymentProfileResponse paymentResponse = (PaymentProfileResponse)JSON.deserialize(response.getBody(), PaymentProfileResponse.class);
            paymentProfile = paymentResponse.payment_profile;
        }

        this.log.add(builder.getHttpRequest(), response, LogTipo.INTEGRACAO_VINDI);
    }

    public PaymentProfileResponse obterPerfilDePagamento(String paymentProfileId){

        HttpRestBuilder builder = new HttpRestBuilder();
        response = builder
        .setCustomSettings('CriaPerfilPagamentoVindi')
        .addPath('/' + paymentProfileId)
        .setMethod('GET')
        .send();

        if(sucesso()){
            PaymentProfileResponse paymentResponse = (PaymentProfileResponse)JSON.deserialize(response.getBody(), PaymentProfileResponse.class);
            System.debug('paymentResponse ----> ' + paymentResponse);
            System.debug('response.getBody() ----> ' + response.getBody());
            return paymentResponse;
        }
        return null;        
    }

    public PaymentProfileList obterPerfisDePagamentoPorCartao(String primeirosSeis, String ultimosQuatro){

        String query = EncodingUtil.urlEncode('card_number_first_six='+primeirosSeis+' and card_number_last_four=' + ultimosQuatro, 'UTF-8'); 

        HttpRestBuilder builder = new HttpRestBuilder();
        response = builder
        .setCustomSettings('CriaPerfilPagamentoVindi')
        .addPath('?query=' + query)
        .setMethod('GET')
        .send();

        if(sucesso()){
            PaymentProfileList paymentsResponse = (PaymentProfileList)JSON.deserialize(response.getBody(), PaymentProfileList.class);
            return paymentsResponse;
        }
        return null;        
    }

    public void salvarLogs(SBQQ__Quote__c quote) {
        if(quote != null) {
            this.log.setCotacao(quote.Id);
        }

        this.log.salvar();
    }

    public void salvarLogs(Id contaId) {
        this.log.setContaId(contaId);
        this.log.salvar();
    }

    public class PaymentProfileList{
        public List<PaymentProfilesResponse> payment_profiles { get; set; }
        public List<Error> errors { get; set; }

        public Boolean falhaNaChamada() {return errors?.size() > 0;}
    }

    public class PaymentProfilesResponse{
        public String id { get; set; }
        public String card_expiration { get; set; }
        public Customer customer { get; set; }
    }

    public class Customer{
        public String id { get; set; }
    }

    public class PaymentProfileResponse {
        public Integer statusCode {get; set;}
        public PaymentProfile payment_profile { get; set; }
        public PaymentProfileVerify transaction_z { get; set; }
        public List<Error> errors { get; set; }

        public Boolean validoNaEntidadeEmissora() {
            if(transaction_z == null) {
                return false;
            }
            return transaction_z.validoNaEntidadeEmissora();
        }

        public Boolean falhaNaChamada() {return errors?.size() > 0;}
    }

    public virtual class PaymentProfileRequest {
        public String customer_id { get; set; }
        public String payment_method_code { get; set; }
    }

    public class PaymentProfileBankDebitRequest extends PaymentProfileRequest {
        public String customer_id { get; set; }
        public String holder_name { get; set; }
        public String registry_code { get; set; }
        public String bank_branch { get; set; }
        public String bank_account { get; set; }
        public String payment_company_code { get; set; }
    }

    public class PaymentProfileCreditCardRequest extends PaymentProfileRequest {
        public String gateway_token { get; set; }
    }

    public class PaymentProfile {
        public String id { get; set; }
        public String card_number_first_six { get; set; }
        public String card_number_last_four { get; set; }
        public String card_expiration { get; set; }
    }

    public class PaymentProfileVerify {
        public String status { get; set; }
        public String payment_profile_id { get; set; }

        public Boolean validoNaEntidadeEmissora() {return status == 'success';}
    }

    public class ResultadoTokenizacao {
        @AuraEnabled public Integer statusCode;
        @AuraEnabled public Boolean ok;
        @AuraEnabled public String body;
    }

}