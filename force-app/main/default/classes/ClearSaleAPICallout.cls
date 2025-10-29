public class ClearSaleAPICallout {
    private Log log;

    public ClearSaleAPICallout (Log log) {
        this.log = log;
    }

    private Map<String, String> montarCabecalhos () {
        String token = this.obterToken();

        Map<String,String> cabecalhos = new Map<String, String> {
            'Content-Type' => 'application/json',
            'Authorization' => 'Bearer ' + token
        };

        return cabecalhos;
    }
    
    private String obterToken () {
		System.debug('ClearSaleAPICallout: obterToken');
        
        CorpoDaRequisicaoAutenticacao corpo = new CorpoDaRequisicaoAutenticacao();
        corpo.montarCorpo();
        
        HttpRestBuilder montador = new HttpRestBuilder();

        Map<String,String> cabecalhos = new Map<String, String> {
            'Content-Type' => 'application/json'
        };
        
        System.debug('ClearSaleAPICallout: setCustomSettings: PostAuthenticationClearSaleAPI');
        montador.setCustomSettings('PostAuthenticationClearSaleAPI')
            .setHeader(cabecalhos)
            .setBody(corpo.converterParaJSON());
		System.debug('ClearSaleAPICallout: setCustomSettings: PostAuthenticationClearSaleAPI:after');
        HttpResponse resposta = montador.send();
        
        this.log.add(montador.getHttpRequest(), resposta, LogTipo.CONSULTA_CLEAR_SALE);
        
        Map<String,Object> tokenMap = (Map<String,Object>) JSON.deserializeUntyped(resposta.getBody());
        
        String token = (String) tokenMap.get('token');
        System.debug('ClearSaleAPICallout: obterToken:token ' + token);
        
    	return token;
    }
        
    public CorpoDaRequisicao montarCorpoDaRequisicao (String cpf) {
        CorpoDaRequisicao corpo = new CorpoDaRequisicao();

        corpo.Document = cpf;

        return corpo;
    }

    private CorpoDaResposta converterParaCorpoDaResposta (HttpResponse resposta) { 
                
        CorpoDaResposta bodyResponse = (CorpoDaResposta) JSON.deserialize(
            resposta.getBody(),
            CorpoDaResposta.class
        );
        
        System.debug('ClearSaleAPICallout: responseBody = ' + JSON.serialize(bodyResponse));
        
        return bodyResponse;
    }

    public CorpoDaResposta consultar (String cpf, Id contaId) {
        CorpoDaRequisicao corpo = montarCorpoDaRequisicao(cpf);
        System.debug('ClearSaleAPICallout: requisicao para o cpf: ' + cpf);
        HttpRestBuilder montador = new HttpRestBuilder();

        montador
            .setCustomSettings('PostConsultaClearSaleAPI')
            .setHeader(montarCabecalhos())
            .setBody(corpo.converterParaJSON());

        System.debug('ClearSaleAPICallout: send: begin');
        
        HttpResponse resposta = montador.send();
		System.debug('ClearSaleAPICallout: send: end');
        
        System.debug('ClearSaleAPICallout: setContaId: '+contaId);
        
        this.log.add(montador.getHttpRequest(), resposta, LogTipo.CONSULTA_CLEAR_SALE);
        this.log.setContaId(contaId);
        
        System.debug('ClearSaleAPICallout: response: statusCode = ' + resposta.getStatusCode());
        System.debug('ClearSaleAPICallout response::: ' + resposta);
        if (resposta.getStatusCode() != StatusCode.OK) {
            return null;
        }

        return converterParaCorpoDaResposta(resposta);
    }

    public class CorpoDaRequisicao {

        public String Document;

        public String converterParaJSON () {
            return JSON.serialize(this);
        }
    }
    
    public class CorpoDaRequisicaoAutenticacao {

        public String UserName { get; set; }
        public String Password { get; set; }
        
        public String converterParaJSON () {
            return JSON.serialize(this);
        }

        public void montarCorpo() {            
            this.UserName = Request_Parameters__c.getInstance('PostAuthenticationClearSaleAPI')?.Username__c;
            this.Password = Request_Parameters__c.getInstance('PostAuthenticationClearSaleAPI')?.Password__c;
        }
    }


    public class CorpoDaResposta {
        
        public Integer id;
        public String orderId;
        public String creationDate;
        public String referenceDate;
        public String document;
        public Integer score;
        public Boolean digital;
        public String goodFor;
        public Integer varietyIndex;
        public Integer behaviourIndex;
        public Integer profileIndex;
        public Integer statusIndex;
        public Integer postalIndex;
        public Integer rapportIndex;

    }
    
}