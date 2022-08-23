/**
 * @Author: Marcus vinicius
 * @Descrição: Integração com o SAP.
 * @Data: 29/12/2021
 */
public class ClienteSAPCallout extends BaseCallOut {
    Log log;
    TokenSAP token;

    public ClienteSAPCallout (){
        this.log = new Log();
        this.token = new TokenSAP(this.log);
    }

    public ClienteSAPCallout (Log log){
        this.log = log;
        this.token = new TokenSAP(this.log);
    }

    public ClienteSAPCallout (Log log, TokenSAP token){
        this.log = log;
        this.token = token;
    }

    public void cadastrar(Account conta, String formaPagamento, String banco) {
        System.debug('chegamos no cadastrar conta no SAP');
        Customer cliente = new Customer();
        cliente.converterDa(conta, formaPagamento, banco);
        Map<String,String> header = new Map<String,String>();
        header.put('Cookie', this.token.obter());
        HttpRestBuilder builder = new HttpRestBuilder();
        response = builder
            .setCustomSettings('CriaClienteSAP')
            .setBody(JSON.serialize(cliente))
            .setHeader(header)
            .send();
        this.log.add(builder.getHttpRequest(), response, LogTipo.INTEGRACAO_SAP );
    }

    public void atualizar(Account conta, String formaPagamento, String banco) {
        Customer cliente = new Customer();
        cliente.converterDa(conta, formaPagamento, banco);
        Map<String,String> header = new Map<String,String>();
        header.put('Cookie', this.token.obter());
        HttpRestBuilder builder = new HttpRestBuilder();
        response = builder
            .setCustomSettings('AtualizaClienteSAP')
            .addPath(montarPath(conta.Id_SAP__c))
            .setBody(JSON.serialize(cliente))
            .setHeader(header)
            .send();
        this.log.add(builder.getHttpRequest(), response, LogTipo.INTEGRACAO_SAP);
    }

    public void atualizar(Account conta) {
        CustomerUpdate cliente = new CustomerUpdate();
        cliente.converterDa(conta);
        Map<String,String> header = new Map<String,String>();
        header.put('Cookie', this.token.obter());
        HttpRestBuilder builder = new HttpRestBuilder();
        response = builder
            .setCustomSettings('AtualizaClienteSAP')
            .addPath(montarPath(conta.Id_SAP__c))
            .setBody(JSON.serialize(cliente))
            .setHeader(header)
            .send();
        this.log.add(builder.getHttpRequest(), response, LogTipo.INTEGRACAO_SAP);
    }

    public String montarPath(String idSap){
        return '(\'' + idSap + '\')';
    }

    public void salvarLogs() {
        this.log.salvar();
    }

    public Boolean responseSucesso(){
        return response.getStatusCode() == 200 || response.getStatusCode() == 201 || response.getStatusCode() == 204;
    }

    public class CustomerUpdate {
        private transient final String COBRANCA = 'Cobrança';
        private transient final String CORRESPONDENCIA = 'Correspondência';
        private transient final String ENDERECO_COBRANCA = 'bo_BillTo';
        private transient final String ENDERECO_ENTREGA = 'bo_ShipTo';
        private transient final String PAIS = 'BR';
        public String CardName { get; set; }
        public String Phone1 { get; set; }
        public String Phone2 { get; set; }
        public String Cellular { get; set; }
        public String EmailAddress { get; set; }
        public List<BPAddress> BPAddresses { get; set; }

        public void converterDa (Account conta) {
            this.CardName = conta.Name;
            this.EmailAddress = conta.Email__c;
            this.Cellular = conta.Celular__c;
            this.Phone1 = conta.Phone;
            this.Phone2 = null;

            List<BPAddress> enderecos = new List<BPAddress>();
            BPAddress enderecoBilling = new BPAddress();
            enderecoBilling.AddressName = COBRANCA;
            enderecoBilling.Street = conta.BillingStreet;
            enderecoBilling.Block = conta.Bairro__c;
            enderecoBilling.StreetNo = conta.Numero_Local__c;
            enderecoBilling.BuildingFloorRoom = conta.Complemento__c;
            enderecoBilling.ZipCode = conta.BillingPostalCode;
            enderecoBilling.City = conta.BillingCity;
            enderecoBilling.State = conta.BillingState;
            enderecoBilling.AddressType = ENDERECO_COBRANCA;
            enderecoBilling.County = null;
            enderecoBilling.Country = PAIS;
            enderecoBilling.BPCode = (String)conta.Id_SAP__c;
            enderecoBilling.RowNum = 0;
            enderecos.add(enderecoBilling);

            BPAddress enderecoShipping = new BPAddress();
            enderecoShipping.AddressName = CORRESPONDENCIA;
            enderecoShipping.Street = conta.BillingStreet;
            enderecoShipping.Block = conta.Bairro__c;
            enderecoShipping.StreetNo = conta.Numero_Local__c;
            enderecoShipping.BuildingFloorRoom = conta.Complemento__c;
            enderecoShipping.ZipCode = conta.BillingPostalCode;
            enderecoShipping.City = conta.BillingCity;
            enderecoShipping.State = conta.BillingState;
            enderecoShipping.AddressType = ENDERECO_ENTREGA;
            enderecoShipping.County = null;
            enderecoShipping.Country = PAIS;
            enderecoShipping.BPCode = (String)conta.Id_SAP__c;
            enderecoShipping.RowNum = 1;
            enderecos.add(enderecoShipping);
            this.BPAddresses = enderecos;
        }
    }

    public class Customer {
        private transient final String CARD_TYPE = 'cCustomer';
        private transient final String COBRANCA = 'Cobrança';
        private transient final String CORRESPONDENCIA = 'Correspondência';
        private transient final String TAXA_FISCAL = 'Isento';
        private transient final String ENDERECO_COBRANCA = 'bo_BillTo';
        private transient final String ENDERECO_ENTREGA = 'bo_ShipTo';
        private transient final String PAIS = 'BR';
        public String CardCode { get; set; }
        public String CardName { get; set; }
        public String CardType { get; set; }
        public Integer GroupCode { get; set; }
        public String Phone1 { get; set; }
        public String Cellular { get; set; }
        public String EmailAddress { get; set; }
        public String U_SBZ_CodCart { get; set; }
        public List<BPAddress> BPAddresses { get; set; }
        public List<BPFiscalTaxIDCollection> BPFiscalTaxIDCollection { get; set; }
        public void converterDa (Account conta, String formaPagamento, String banco) {
            this.CardCode = conta.Id_SAP__c;
            this.CardName = conta.Name;
            this.CardType = CARD_TYPE;
            this.GroupCode = 113;
            this.EmailAddress = conta.Email__c;
            this.Cellular = conta.Celular__c;
            this.Phone1 = conta.Phone;
            this.U_SBZ_CodCart = ContratoPaiPickListsValues.getCodigoOperacao(formaPagamento, banco);
            List<BPAddress> enderecos = new List<BPAddress>();
            BPAddress enderecoBilling = new BPAddress();
            enderecoBilling.AddressName = COBRANCA;
            enderecoBilling.Street = conta.BillingStreet;
            enderecoBilling.Block = conta.Bairro__c;
            enderecoBilling.StreetNo = conta.Numero_Local__c;
            enderecoBilling.BuildingFloorRoom = conta.Complemento__c;
            enderecoBilling.ZipCode = conta.BillingPostalCode;
            enderecoBilling.City = conta.BillingCity;
            enderecoBilling.State = conta.BillingState;
            enderecoBilling.AddressType = ENDERECO_COBRANCA;
            enderecoBilling.County = null;
            enderecoBilling.Country = PAIS;
            enderecoBilling.BPCode = (String)conta.Id_SAP__c;
            enderecoBilling.RowNum = 0;
            enderecos.add(enderecoBilling);
            BPAddress enderecoShipping = new BPAddress();
            enderecoShipping.AddressName = CORRESPONDENCIA;
            enderecoShipping.Street = conta.BillingStreet;
            enderecoShipping.Block = conta.Bairro__c;
            enderecoShipping.StreetNo = conta.Numero_Local__c;
            enderecoShipping.BuildingFloorRoom = conta.Complemento__c;
            enderecoShipping.ZipCode = conta.BillingPostalCode;
            enderecoShipping.City = conta.BillingCity;
            enderecoShipping.State = conta.BillingState;
            enderecoShipping.AddressType = ENDERECO_ENTREGA;
            enderecoShipping.County = null;
            enderecoShipping.Country = PAIS;
            enderecoShipping.BPCode = (String)conta.Id_SAP__c;
            enderecoShipping.RowNum = 1;
            enderecos.add(enderecoShipping);
            this.BPAddresses = enderecos;
            List<BPFiscalTaxIDCollection> dadosFiscais = new List<BPFiscalTaxIDCollection>();
            BPFiscalTaxIDCollection dadoFiscal = new BPFiscalTaxIDCollection();
            dadoFiscal.TaxId1 = TAXA_FISCAL;
            dadoFiscal.BPCode = (String)conta.Id_SAP__c;
            dadoFiscal.TaxId4 = conta.Numero_do_Documento_2__c;
            dadosFiscais.add(dadoFiscal);
            this.BPFiscalTaxIDCollection = dadosFiscais;
        }
    }

    public class BPAddress {
        public String AddressName { get; set; }
        public String Street { get; set; }
        public String Block { get; set; }
        public String ZipCode { get; set; }
        public String City { get; set; }
        public String County { get; set; }
        public String Country { get; set; }
        public String State { get; set; }
        public String BuildingFloorRoom { get; set; }
        public String AddressType { get; set; }
        public String StreetNo { get; set; }
        public Integer RowNum { get; set; }
        public String BPCode { get; set; }
    }
    
    public class BPFiscalTaxIDCollection {
        public String TaxId1 { get; set; }
        public String BPCode { get; set; }
        public String TaxId4 { get; set; }
    }
}