/**
 * Callout para consulta das parcelinhas no SAP com seu saldo respectivo, informando um determinado parcelão.
 * Autor: Leonardo Barão
 * Data: 10/01/2025
 */
public class ParcelinhaSAPCallout extends BaseCallOut {
    Log log;
    TokenSAP token;

    public ParcelinhaSAPCallout(Log log, TokenSAP token) {
        this.log = log;
        this.token = token;
    }

    public ParcelinhaResponse obterParcelinhas(String docEntry) {
        Map<String,String> header = new Map<String,String>();
        header.put('Cookie', this.token.obter());

        Map<String, String> mapParams = new Map<String, String>();
        mapParams.put('docEntry', docEntry);

        HttpRestBuilder builder = new HttpRestBuilder();
        response = builder
                .setCustomSettings('ConsultarParcelinhasSAP')
                .setParams(mapParams)
                .setHeader(header)
                .send();
        
        this.log.add(builder.getHttpRequest(), response, LogTipo.INTEGRACAO_SAP);

        if (response.getStatusCode() == StatusCode.OK)
            return (ParcelinhaResponse) JSON.deserialize(response.getBody(), ParcelinhaResponse.class);

        return null;
    }

    public class ParcelinhaResponse {
        public List<Parcelinha> value { get; set; }
    }

    public class Parcelinha {
        public String DocEntry { get; set; }
        public Decimal DocTotal { get; set; }
        public String DocDate { get; set; }
        public String DueDate { get; set; }
        public Decimal InsTotal { get; set; }
        public Integer InstlmntID { get; set; }
        public Decimal PaidToDate { get; set; }
        public Integer U_MON_CicloCobranca { get; set; }
    }
}