public class CobrancaVindiCallout extends BaseCallOut {
    public static final String BOLETO_CODIGO_DE_METODO_DE_PAGAMENTO = 'bank_slip';

    private static final String URL_CONSULTA_COBRANCAS_NAO_PAGAS = 'customer_id={0}+AND+status!=paid';

    private Log log;

    public CobrancaVindiCallout() {
        this.log = new Log();
    }

    public ChargeResponse consultarCobrancaPor(String CustomerIdVindi) {
        String parametro1 = String.format(URL_CONSULTA_COBRANCAS_NAO_PAGAS, new String[]{CustomerIdVindi});
        Map<String, String> paramsUrl = new Map<String, String>();
        paramsUrl.put('query', parametro1);

        HttpRestBuilder builder = new HttpRestBuilder();
        response = builder
            .setCustomSettings('VerificarAdimplenciaVindi')
            .setParams(paramsUrl)
            .send();

        if(erroServico())
            throw new  CallOutVindiException('endpoint:' + builder.getHttpRequest().getendpoint() + '  -  Request body:' + builder.getHttpRequest().getBody() +'  -  Response body:'+ response.getBody());

        this.log.add(builder.getHttpRequest(), response, LogTipo.INTEGRACAO_VINDI);

        ChargeResponse response = (ChargeResponse)JSON.deserialize(response.getBody(), ChargeResponse.class);

        return response;
    }

    public ChargeResponse reemitirCobranca(Charge charge, String idCobranca) {

        HttpRestBuilder builder = new HttpRestBuilder();
        response = builder
            .setCustomSettings('ReemiteCobrancaVindi')
            .setBody(JSON.serialize(charge))
            .addPath(idCobranca)
            .addPath('/reissue')
            .send();

        if(erroServico())
            throw new CallOutVindiException('endpoint:' + builder.getHttpRequest().getendpoint() + '  -  Request body:' + builder.getHttpRequest().getBody() +'  -  Response body:'+ response.getBody());

        this.log.add(builder.getHttpRequest(), response, LogTipo.INTEGRACAO_VINDI);

        ChargeResponse chargeResponse = (ChargeResponse)JSON.deserialize(response.getBody(), ChargeResponse.class);

        return chargeResponse;
    }

    public ChargeResponse consultarCobranca(String idCobranca) {

        HttpRestBuilder builder = new HttpRestBuilder();
        response = builder
            .setCustomSettings('ConsultaCobrancaVindi')
            .addPath(idCobranca)
            .send();

        if(erroServico())
            throw new CallOutVindiException('endpoint:' + builder.getHttpRequest().getendpoint() + '  -  Request body:' + builder.getHttpRequest().getBody() +'  -  Response body:'+ response.getBody());

        this.log.add(builder.getHttpRequest(), response, LogTipo.INTEGRACAO_VINDI);

        ChargeResponse chargeResponse = (ChargeResponse)JSON.deserialize(response.getBody(), ChargeResponse.class);

        return chargeResponse;
    }

    private static String escaparParametroDaRequisicao (String parametro) {
        return EncodingUtil.urlEncode(parametro, 'UTF-8');
    }

    public static String montarQueryDeCobrancasAbertas (String idDoCliente) {
        String modeloParametroQuery = 'customer_id={0} AND (status=pending OR (status=processing AND due_at < {1}))';
        
        Integer quantidadeDeDiasParaExtensao = ConfiguracaoEmpresaUtils.obterDiaParaConsultarAdimplencia();

        Datetime dataDeHojeEstendida = Datetime.now()
            .addDays(-quantidadeDeDiasParaExtensao);
        
        String dataDeHojeEstendidaFormatada = dataDeHojeEstendida.format('dd/MM/yyyy');

        String parametroQuery = String.format(modeloParametroQuery, new List<String> {
            idDoCliente,
            dataDeHojeEstendidaFormatada
        });

        return escaparParametroDaRequisicao(parametroQuery);
    }

    public ChargeResponse consultarCobrancasAbertasPeloIdDoCliente (String idDoCliente) {
        HttpRestBuilder montador = new HttpRestBuilder();

        Map<String, String> parametros = new Map<String, String> {
            'query' =>  montarQueryDeCobrancasAbertas(idDoCliente)
        };

        montador.setCustomSettings('ConsultaCobrancaVindi')
            .setParams(parametros);

        response = montador.send();

        if (!sucesso()) {
            throw new CobrancaVindiCalloutException('Endpoint: ' + montador.getHttpRequest().getEndpoint() + ' - Request body:' + montador.getHttpRequest().getBody() + ' - Response body:' + response.getBody());
        }

        this.log.add(montador.getHttpRequest(), response, LogTipo.INTEGRACAO_VINDI);

        ChargeResponse respostaDeCobranca = (ChargeResponse) JSON.deserialize(
            response.getBody(),
            ChargeResponse.class
        );

        return respostaDeCobranca;
    }

    public void salvarLogs() {
        this.log.salvar();
    }

    public class CobrancaVindiCalloutException extends Exception {}

    public class ChargeResponse {
        public List<Charge> charges { get; set; }
        public Charge charge { get; set; }

        public Boolean naoTemCobrancas () {
            return charges.size() == 0;
        }
    }

    public class Charge {
        public string status { get; set; }
        public DateTime due_at { get; set; }
        public DateTime paid_at { get; set; }
        public String print_url { get; set; }
        public String id { get; set; }
        public String amount { get; set; }
        public Integer installments { get; set; }
        public Integer attempt_count { get; set; }
        public String created_at { get; set; }
        public String updated_at { get; set; }
        public PaymentMethod payment_method { get; set; }
        public Bill bill { get; set; }
        public String payment_method_code { get; set; }
        public Customer customer { get; set; }
        public LastTransaction last_transaction { get; set; }

        public Boolean isBoleto () {
            return payment_method.code == BOLETO_CODIGO_DE_METODO_DE_PAGAMENTO;
        }
    }

    public class Bill {
        public Integer id { get; set; }
    }

    public class Customer {
        public Integer id { get; set; }
        public string name { get; set; }
        public string email { get; set; }
    }

    public class PaymentMethod {
        public String id { get; set; }
        public String public_name { get; set; }
        public String name { get; set; }
        public String code { get; set; }
    }

    public class LastTransaction {
        public GatewayResponseFields gateway_response_fields { get; set; }
    }

    public class GatewayResponseFields {
        // public string barcode { get; set; }
        public string typable_barcode { get; set; }
    }
}