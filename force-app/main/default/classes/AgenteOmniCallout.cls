/**
 * Classe Callout para realizar requisições na API de Agent do Omni-Channel. 
 * Autor: Leonardo Barão
 * Data: 07/03/2024
 */
public class AgenteOmniCallout extends BaseCallOut {
    Log log;

    public AgenteOmniCallout() {
        this.log = new Log();
    }
    
    public AgenteOmniCallout(Log log) {
        this.log = log;
    }

    public String autenticar(AutenticarRequest request) {
        HttpRestBuilder builder = new HttpRestBuilder();

        response = builder
            .setCustomSettings('AgentAuthenticate')
            .setBody(JSON.serialize(request))
            .send();
        
        if (!sucesso()) {
            throw new AgenteOmniException('Endpoint: ' + builder.getHttpRequest().getendpoint() + '  -  Request body: ' + builder.getHttpRequest().getBody() + ' -  Response body: '+ response.getBody());
        }
        
        this.log.add(builder.getHttpRequest(), response, LogTipo.AGENTE_OMNI_CHANNEL);
        
        return response.getBody().replaceAll('"', '');        
    }

    public Boolean transferirConversa(TransferirConversaRequest request, String token) {
        HttpRestBuilder builder = new HttpRestBuilder();

        response = builder
            .setCustomSettings('AgentConversationTransfer')
            .setBody(JSON.serialize(request))
            .setHeader(gerarCabecalhoComToken(token))
            .send();
        
        if (!sucesso()) {
            throw new AgenteOmniException('Endpoint: ' + builder.getHttpRequest().getendpoint() + '  -  Request body: ' + builder.getHttpRequest().getBody() + ' -  Response body: '+ response.getBody());
        }
        
        this.log.add(builder.getHttpRequest(), response, LogTipo.AGENTE_OMNI_CHANNEL);
        
        return true;          
    }

    private Map<String, String> gerarCabecalhoComToken(String token) {
        Map<String, String> mapHeader = new Map<String, String>();
        mapHeader.put('Authorization', 'Bearer ' + token);
        return mapHeader;
    }

    public class AutenticarRequest {
        public String organizationId { get; set; }
        public String sfdcSessionId { get; set; }
    }

    public class TransferirConversaRequest {
        public String conversationId { get; set; }
        public String transferToId { get; set; }
        public String transferToType { get; set; }
    }

    public class TransferenciaFactory {
        public AutenticarRequest montarObjetoAutenticarRequest(String sessionId) {
            AutenticarRequest autenticarRequest = new AutenticarRequest();
            autenticarRequest.organizationId = sessionId.substringBefore('!');
            autenticarRequest.sfdcSessionId = sessionId;
            return autenticarRequest;
        }

        public TransferirConversaRequest montarObjetoTransferirConversaRequest(String conversationId, String flowId) {
            TransferirConversaRequest transfRequest = new TransferirConversaRequest();
            transfRequest.conversationId = conversationId;
            transfRequest.transferToId = flowId;
            transfRequest.transferToType = 'flow';
            return transfRequest;
        }
    }

    public class AgenteOmniException extends Exception { }
}