public class ParcelaSAPCallout extends BaseCallOut{
    Log log;
    TokenSAP token;

    public ParcelaSAPCallout(Log log, TokenSap token) {
        this.log = log;
        this.token = token;
    }

    public Parcela criarNotaFiscalDeEntrada(Parcela parcela) {
        Map<String,String> header = new Map<String,String>();
        header.put('Cookie', this.token.obter());

        HttpRestBuilder builder = new HttpRestBuilder();
        response = builder
            .setCustomSettings('CriarNotaFiscalDeEntradaSAP')
            .setBody(JSON.serialize(parcela, true))
            .setHeader(header)
            .send();

        this.log.add(builder.getHttpRequest(), response, LogTipo.INTEGRACAO_PARCELA_SAP);            

        return (Parcela) JSON.deserialize(response.getBody().replace('T00:00:00Z', ''), Parcela.class);
    }
    
    public Parcela criarParcela(Parcela parcela) {
        Map<String,String> header = new Map<String,String>();
        header.put('Cookie', this.token.obter());

        HttpRestBuilder builder = new HttpRestBuilder();
        response = builder
            .setCustomSettings('CriarParcelaSAP')
            .setBody(JSON.serialize(parcela, true))
            .setHeader(header)
            .send();

        parcela = (Parcela)JSON.deserialize(response.getBody().replace('T00:00:00Z', ''), Parcela.class);
        this.log.add(builder.getHttpRequest(), response, LogTipo.INTEGRACAO_PARCELA_SAP);
        System.debug('PARCELA API: ' + parcela);
        return parcela;
    }

    public List<Parcela> recuperarParcelas(String filter, String selectProperties) {

        Map<String,String> header = new Map<String,String>();
        header.put('Cookie', this.token.obter());

        Map<String, String> mapParams = new Map<String,String>();

        if(filter != null) {

            filter = filter.replaceAll(' ', '+');

            mapParams.put('$filter', filter);
        }
        
        if(selectProperties != null) {
            mapParams.put('$select', selectProperties);
        }


        HttpRestBuilder builder = new HttpRestBuilder();
        response = builder
            .setCustomSettings('CriarParcelaSAP')
            .setMethod('GET')
            .setParams(mapParams)
            .setHeader(header)
            .send();

        if(!sucesso()) 
        {
            throw new CallOutSAPException('Houve um erro ao tentar consultar as parcelas --> ' + response.getBody());

        }

        ParcelaListResponse getResult = (ParcelaListResponse)JSON.deserialize(response.getBody().replace('T00:00:00Z', ''), ParcelaListResponse.class);
        this.log.add(builder.getHttpRequest(), response, LogTipo.INTEGRACAO_PARCELA_SAP);
       
        return getResult?.value;
    }

    public Integer atualizar(String DocEntry, String payload){
        Map<String,String> header = new Map<String,String>();
        header.put('Cookie', this.token.obter());

        HttpRestBuilder builder = new HttpRestBuilder();
        response = builder
                .setCustomSettings('AtualizarParcelaSAP')
                .addPath('(' + DocEntry + ')')
                .setHeader(header)
                .setBody(payload)
                .send();
        
        this.log.add(builder.getHttpRequest(), response, LogTipo.INTEGRACAO_SAP);
        return response.getStatusCode();
    }

    public Parcela obter(String DocEntry){
        Map<String,String> header = new Map<String,String>();
        header.put('Cookie', this.token.obter());

        HttpRestBuilder builder = new HttpRestBuilder();
        response = builder
                .setCustomSettings('ConsultarParcelaSAP')
                .addPath('(' + DocEntry + ')')
                .setHeader(header)
                .send();
        
        this.log.add(builder.getHttpRequest(), response, LogTipo.INTEGRACAO_SAP);

        if (response.getStatusCode() == StatusCode.OK)
            return (Parcela) JSON.deserialize(response.getBody().replace('T00:00:00Z', ''), Parcela.class);

        return null;
    }

    public List<Parcela> recuperarParcelas() {
       return recuperarParcelas(null, null);
    }

    public Integer cancelar(String DocEntry) {

        Map<String,String> header = new Map<String,String>();
        header.put('Cookie', this.token.obter());

        HttpRestBuilder builder = new HttpRestBuilder();
        response = builder
                .setCustomSettings('CancelarParcelaSAP')
                .addPath('(' + DocEntry + ')/Cancel')
                .setHeader(header)
                .send();
        
        this.log.add(builder.getHttpRequest(), response, LogTipo.INTEGRACAO_SAP);

        return response.getStatusCode();
    }

    
    public class Parcela {
        public String CardCode { get; set; }
        public String BPL_IDAssignedToInvoice { get; set; }
        public String DocType { get; set; }
        public String DocEntry { get; set; }
        public String DocNum { get; set; }
        public String TransNum { get; set; }
        public String DocDate { get; set; }
        public String DocDueDate { get; set; }
        public String NumAtCard { get; set; }
        public String SequenceCode { get; set; }
        public String SequenceSerial { get; set; }
        public String Comments { get; set; }
        public String ControlAccount { get; set; }
        public String BaseEntry { get; set; }
        public String BaseRef { get; set; }
        public String JournalMemo { get; set; }
        public Integer NumberOfInstallments { get; set; }
        public Integer PaymentGroupCode { get; set; }
        public Decimal DocTotal { get; set; }
        public Decimal PaidToDate { get; set; }
        public ItemParcela[] DocumentLines { get; set; }
        public Parcelinha[] DocumentInstallments { get; set; }
        public Tax TaxExtension  { get; set; }
        public String U_MON_AssinaturaSF { get; set; }
        public String U_Mon_Resgate { get; set; }

        public Boolean criada() {return String.isNotEmpty(DocEntry);}
    }
    
    public class ItemParcela {
        public String ItemCode { get; set; }
        public Decimal Quantity { get; set; }
        public Decimal UnitPrice { get; set; }
        public String AgreementNo { get; set; }
        public String AgreementRowNumber { get; set; }
        public String Usage { get; set; }
        public String CostingCode2 { get; set; }
        public String U_TypeId { get; set; }
        public String U_IdAux { get; set; }
        public String CostingCode { get; set; }
        public String TaxCode { get; set; }
    }

    public virtual class Parcelinha {
        public String InstallmentId { get; set; }
        public Date DueDate { get; set; }
        public Decimal Total { get; set; }
        public Integer U_MON_CicloCobranca { get; set; }
    }

    public class ParcelinhaCustom extends Parcelinha {
        public Boolean abatimentoTotal { get; set; }
    }

    public class Tax {
        public String MainUsage { get; set; }
    }
    
    public class ParcelaListResponse {
      
        public List<Parcela> value {get; set;}
    }
}