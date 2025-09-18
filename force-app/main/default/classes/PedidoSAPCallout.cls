public class PedidoSAPCallout extends BaseCallOut {
    Log log;
    TokenSAP token;

    public PedidoSAPCallout(Log log) {
        this.log = log;
        this.token = new TokenSAP(this.log);
    }

    public PedidoSAPCallout(Log log, TokenSAP token) {
        this.log = log;
        this.token = token;
    }

    public PedidoResponse consultar(String filtro){
        Map<String,String> header = new Map<String,String>();
        header.put('Cookie', this.token.obter());

        HttpRestBuilder builder = new HttpRestBuilder();
        response = builder
            .setCustomSettings('ConsultaPedidosVendaSap')
            .addPath(filtro)
            .setHeader(header)
            .send();

        PedidoResponse pedidoResponse = (PedidoResponse)JSON.deserialize(response.getBody(), PedidoResponse.class);
        this.log.add(builder.getHttpRequest(), response, LogTipo.INTEGRACAO_SAP);
        return pedidoResponse;
    }

    public PedidoResponse consultar(String filtro, String path){
        Map<String,String> header = new Map<String,String>();
        header.put('Cookie', this.token.obter());

        System.debug('Path::: ' + path);

        HttpRestBuilder builder = new HttpRestBuilder();
        response = builder
            .setEndpoint('callout:SAP' + path)
            .setMethod('GET')
            .addPath(filtro.replaceAll(' ', '+'))
            .setHeader(header)
            .send();
        System.debug('Endpoint::: ' + builder.getHttpRequest().getEndpoint());

        PedidoResponse pedidoResponse = (PedidoResponse)JSON.deserialize(response.getBody(), PedidoResponse.class);
        this.log.add(builder.getHttpRequest(), response, LogTipo.INTEGRACAO_SAP);
        return pedidoResponse;
    }

    public Pedido consultarPedidoVendaComDocEntry(String docEntry){
        Map<String,String> header = new Map<String,String>();
        header.put('Cookie', this.token.obter());

        HttpRestBuilder builder = new HttpRestBuilder();
        response = builder
            .setCustomSettings('ConsultaPedidosVendaSap')
            .addPath('(' + docEntry + ')')
            .setHeader(header)
            .send();

        Pedido pedidoResponse = (Pedido)JSON.deserialize(response.getBody(), Pedido.class);
        this.log.add(builder.getHttpRequest(), response, LogTipo.INTEGRACAO_SAP);
        return pedidoResponse;
    }

    public Pedido consultarPedidoCompraComDocEntry(String docEntry){
        Map<String,String> header = new Map<String,String>();
        header.put('Cookie', this.token.obter());

        HttpRestBuilder builder = new HttpRestBuilder();
        response = builder
            .setCustomSettings('ConsultaPedidoCompraSap')
            .addPath('(' + docEntry + ')')
            .setHeader(header)
            .send();

        Pedido pedidoResponse = (Pedido)JSON.deserialize(response.getBody(), Pedido.class);
        this.log.add(builder.getHttpRequest(), response, LogTipo.INTEGRACAO_SAP);
        return pedidoResponse;
    }

    public Pedido criarPedidoVenda(Pedido pedido) {
        Map<String,String> header = new Map<String,String>();
        header.put('Cookie', this.token.obter());

        HttpRestBuilder builder = new HttpRestBuilder();
        response = builder
            .setCustomSettings('CriarPedidoVendaSAP')
            .setBody(JSON.serialize(pedido, true))
            .setHeader(header)
            .send();

        pedido = (Pedido)JSON.deserialize(response.getBody(), Pedido.class);
        this.log.add(builder.getHttpRequest(), response, LogTipo.INTEGRACAO_SAP);
        return pedido;
    }

    public Pedido criarPedidoCompra(Pedido pedido) {
        Map<String,String> header = new Map<String,String>();
        header.put('Cookie', this.token.obter());

        HttpRestBuilder builder = new HttpRestBuilder();
        response = builder
            .setCustomSettings('CriarPedidoCompraSAP')
            .setBody(JSON.serialize(pedido, true))
            .setHeader(header)
            .send();

        pedido = (Pedido)JSON.deserialize(response.getBody(), Pedido.class);
        this.log.add(builder.getHttpRequest(), response, LogTipo.INTEGRACAO_SAP);
        return pedido;
    }

    public Boolean cancelarPedidoVenda(String docEntry) {
        Map<String,String> header = new Map<String,String>();
        header.put('Cookie', this.token.obter());

        HttpRestBuilder builder = new HttpRestBuilder();
        response = builder
            .setCustomSettings('CriarPedidoVendaSAP')
            .addPath('(' + docEntry + ')/Cancel')
            .setHeader(header)
            .send();

        this.log.add(builder.getHttpRequest(), response, LogTipo.INTEGRACAO_SAP);
        return sucesso();
    }

    public Boolean cancelarPedidoCompra(String docEntry) {
        Map<String,String> header = new Map<String,String>();
        header.put('Cookie', this.token.obter());

        HttpRestBuilder builder = new HttpRestBuilder();
        response = builder
            .setCustomSettings('CriarPedidoCompraSAP')
            .addPath('(' + docEntry + ')/Cancel')
            .setHeader(header)
            .send();

        this.log.add(builder.getHttpRequest(), response, LogTipo.INTEGRACAO_SAP);
        return sucesso();
    }

    public class PedidoResponse {
        public List<Pedido> value { get; set; }

        public Boolean clienteTemPedidoAberto() {return value != null && !value.isEmpty();}
    }

    public class Pedido {
        public String CardCode { get; set; }
        public String DocDueDate { get; set; }
        public String TaxDate { get; set; }
        public String DocEntry { get; set; }
        public String DocNum { get; set; }
        public String TransNum { get; set; }
        public String DocumentStatus { get; set; }
        public String DocDate { get; set; }
        public String NumAtCard { get; set; }
        public String SequenceSerial { get; set; }
        public String ControlAccount { get; set; }
        public String BPL_IDAssignedToInvoice { get; set; }
        public String Comments { get; set; }
        public String DocType { get; set; }
        public String U_Mon_Resgate { get; set; }
        public ItemPedido[] DocumentLines { get; set; }
        public Tax TaxExtension  { get; set; }

        public Boolean pedidoCriado() {return String.isNotEmpty(DocEntry);}
    }
    
    public class ItemPedido {
        public String ItemCode { get; set; }
        public Decimal Quantity { get; set; }
        public Decimal UnitPrice { get; set; }
        public Decimal LineTotal { get; set; }
        public String AgreementNo { get; set; }
        public String AgreementRowNumber { get; set; }
        public String Usage { get; set; }
        public String U_ConvertionId { get; set; }
        public String U_Category { get; set; }
        public String CostingCode2 { get; set; }
        public String CostingCode { get; set; }
        public String U_TypeId { get; set; }
        public String FreeText { get; set; }
        public String U_BookingId { get; set; }
        public String U_Mon_Reserva { get; set; }
        public String U_Mon_Resgate { get; set; }
        public String U_AssetCode { get; set; }
    }

    public class Tax {
        public String MainUsage { get; set; }
    }
}