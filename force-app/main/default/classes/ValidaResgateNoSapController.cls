public with sharing class ValidaResgateNoSapController {

    @InvocableMethod(label='Valida Resgate no SAP' description='Valida no sap se o Pedido de compra e o pedido de venda estão abertos no sap' category='Resgate__c')
    public static List<RedemptionDTO> validaResgateNoSAP(List<FlowInput> inputs){
        String nomeDoResgate = inputs[0].resgateName;
        Log log = new Log();
        TokenSAP token = new TokenSAP(log);
        HttpRestBuilder builder = new HttpRestBuilder()
            .setCustomSettings('ObterReconhecimentoDeUso')
            .setParams(new Map<String,String>{
                'redemptionName' => '\''+nomeDoResgate+'\''
            })
            .setHeader(new Map<String,String>{
                'Cookie' => token.obter()
            });
        HttpResponse response = builder.send();
        log.add(builder.getHttpRequest(),response,'Integração SAP');
        log.salvar();
        ResponseWrapper body = (ResponseWrapper)JSON.deserialize(response.getBody(), ResponseWrapper.class);
        return new List<RedemptionDTO>{body.value.size() > 0 ?body.value[0]: new RedemptionDTO()};
    } 

    public class FlowInput {
        @InvocableVariable(label='Nome do resgate' required=true)
        public String resgateName;
    }

    public class ResponseWrapper{
        public List<RedemptionDTO> value;
    }
    public class RedemptionDTO {
        @InvocableVariable public String RedemptionName;
        @InvocableVariable public String CardCode;
        @InvocableVariable public Integer MainUsage;
        @InvocableVariable public String RecognitionTaxDate;
        @InvocableVariable public Integer OrderEntry;
        @InvocableVariable public String OrderStatus;
        @InvocableVariable public Integer RecognitionEntry;
        @InvocableVariable public Integer RecognitionCode;
    }

}