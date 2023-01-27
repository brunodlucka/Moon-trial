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
        Customer cliente = new Customer();
        cliente.converterDa(conta, formaPagamento, banco);
        populaCountyRequest(cliente.BPAddresses, conta.Codigo_IBGE__c);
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
        cliente.converterAtualizarDa(conta, formaPagamento, banco);
        //populaCountyRequest(cliente.BPAddresses, conta.Codigo_IBGE__c);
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
        populaCountyRequest(cliente.BPAddresses, conta.Codigo_IBGE__c);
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

    public String recuperaAbsIdPorCodigoIbge(String codigoIbge) {
        Map<String,String> params = new Map<String,String>();
        params.put('codibge', montarParamComAspas(codigoIbge));
        Map<String,String> header = new Map<String,String>();
        header.put('Cookie', this.token.obter());
        HttpRestBuilder builder = new HttpRestBuilder();
        response = builder
            .setCustomSettings('ObterAbsIdPorCodigoIbge')
            .setHeader(header)
            .setParams(params)
            .send();

        this.log.add(builder.getHttpRequest(), response, LogTipo.INTEGRACAO_SAP); 

        if (this.responseSucesso()) {
            Map<String, Object> mapResponse = (Map<String, Object>) JSON.deserializeUntyped(response.getBody());
            List<Map<String, Object>> myMaps = new List<Map<String, Object>>();
            List<Object> valores = (List<Object>) mapResponse.get('value');

            if (valores != null) {
                for (Object obj : valores) {
                    myMaps.add((Map<String, Object>)obj);
                }
            }

            if (!myMaps.isEmpty()) {
                return String.valueOf(myMaps[0].get('AbsId'));
            }
        }
        
        return null;
    } 

    // US 2417125 - Benedito Reis Junior - 22/09/2022 xx

    public Boolean cadastrarHotel(Administracao_Hotelaria__c cadastrarHotel) { 
        Hotel hotel = new Hotel();
        hotel.converterDados(cadastrarHotel);
        Map<String,String> header = new Map<String,String>();
        header.put('Cookie', this.token.obter());
        HttpRestBuilder builder = new HttpRestBuilder();
        response = builder
            .setCustomSettings('CriaClienteSAP')
            .setBody(JSON.serialize(hotel))
            .setHeader(header)
            .send();
        this.log.add(builder.getHttpRequest(), response, LogTipo.INTEGRACAO_SAP );

       return this.responseSucesso();
    }

    public Boolean atualizarHotel(Administracao_Hotelaria__c atualizarHotel) { 
        Hotel hotel = new Hotel();
        hotel.converterDados(atualizarHotel);
        Map<String,String> header = new Map<String,String>();
        header.put('Cookie', this.token.obter());
        HttpRestBuilder builder = new HttpRestBuilder();
        response = builder
            .setCustomSettings('AtualizaClienteSAP')
            .addPath(montarPath(atualizarHotel.Name))
            .setBody(JSON.serialize(hotel))
            .setHeader(header)
            .send();
        this.log.add(builder.getHttpRequest(), response, LogTipo.INTEGRACAO_SAP);

        return this.responseSucesso();
    }

    // Fim - US 2417125 - Benedito Reis Junior - 22/09/2022

    public String montarPath(String idSap){
        return '(\'' + idSap + '\')';
    }

    public String montarParamComAspas(String valor){
        return '\'' + valor + '\'';
    }    

    public void salvarLogs() {
        this.log.salvar();
    }

    public Boolean responseSucesso(){
        return response.getStatusCode() == 200 || response.getStatusCode() == 201 || response.getStatusCode() == 204;
    }

    // recupera AbsId (County) para request com o SAP
    public void populaCountyRequest(List<BPAddress> listAddress, String codigoIbge) {
        String county = recuperaAbsIdPorCodigoIbge(codigoIbge);

        for (BPAddress address : listAddress) {
            address.County = county;
        }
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

        public void converterAtualizarDa (Account conta, String formaPagamento, String banco) {
            this.CardCode = conta.Id_SAP__c;
            this.CardName = conta.Name;
            this.CardType = CARD_TYPE;
            this.GroupCode = 113;
            this.EmailAddress = conta.Email__c;
            this.Cellular = conta.Celular__c;
            this.Phone1 = conta.Phone;
            this.U_SBZ_CodCart = ContratoPaiPickListsValues.getCodigoOperacao(formaPagamento, banco);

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

    // US 2417125 - Benedito Reis Junior - 22/09/2022

    public class Hotel {
        private transient final String NOME_ENDERECO_COBRANCA = 'Cobrança';
        private transient final String NOME_ENDERECO_CORRESPONDENCIA = 'Correspondência';
        private transient final String CARD_TYPE = 'cSupplier';
        private transient final Integer GROUP_CODE = 102;
        private transient final String BUILDING_FLOOR_ROOM = null;
        private transient final String COUNTY = ' ';
        private transient final String ENDERECO_COBRANCA = 'bo_BillTo';
        private transient final String ENDERECO_CORRESPONDENCIA = 'bo_ShipTo';
        private transient final String STREET_NUMBER = '0';
        

        public String CardCode { get; set; }
        public String CardName { get; set; }
        public String CardType { get; set; }
        public Integer GroupCode { get; set; }
        public String Phone1 { get; set; }
        public String Phone2 { get; set; }
        public String Cellular { get; set; }
        public String EmailAddress { get; set; }
        public List<BPAddress> BPAddresses { get; set; }

        public void converterDados (Administracao_Hotelaria__c hotel) {
            this.CardCode = hotel.Name; 
            this.CardName = hotel.Hotel_Omnibees__c; 
            this.CardType = CARD_TYPE;
            this.GroupCode = GROUP_CODE;
            this.Phone1 = hotel.Telefone_contato_1__c == null?null: hotel.Telefone_contato_1__c.length() > 19?null:hotel.Telefone_contato_1__c;
            this.Phone2 = hotel.Telefone_contato_2__c == null?null: hotel.Telefone_contato_2__c.length() > 19?null:hotel.Telefone_contato_2__c;
            this.Cellular = hotel.Telefone_contato_2__c == null?null: hotel.Telefone_contato_2__c.length() > 50?null:hotel.Telefone_contato_2__c; 
            this.EmailAddress = hotel.Email_hotel_Omnibees__c == null?null: hotel.Email_hotel_Omnibees__c;

            List<BPAddress> enderecos = new List<BPAddress>();
            BPAddress enderecoBilling = new BPAddress();
            enderecoBilling.AddressName = NOME_ENDERECO_COBRANCA;
            enderecoBilling.Street = hotel.Endereco_do_hotel_Omnibees__c == null?null: hotel.Endereco_do_hotel_Omnibees__c.length() > 100?null:hotel.Endereco_do_hotel_Omnibees__c;
            enderecoBilling.Block = ' ';
            enderecoBilling.ZipCode = hotel.CEP_hotel_Omnibees__c == null?null: hotel.CEP_hotel_Omnibees__c.length() > 100?null:hotel.CEP_hotel_Omnibees__c;
            enderecoBilling.City = hotel.Localizacao__r.Cidade_Omnibees__c == null? null: hotel.Localizacao__r.Cidade_Omnibees__c.length() > 100?null:hotel.Localizacao__r.Cidade_Omnibees__c; 
            enderecoBilling.County = COUNTY;
            enderecoBilling.Country = hotel.Localizacao__r.Localizacao__r.Localizacao__r.Pais_Omnibees__c == null? null: hotel.Localizacao__r.Localizacao__r.Localizacao__r.Pais_Omnibees__c.length() > 2?null:hotel.Localizacao__r.Localizacao__r.Localizacao__r.Pais_Omnibees__c; 
            enderecoBilling.State = hotel.Localizacao__r.Localizacao__r.Sigla_do_estado_Omnibees__c == null? null: hotel.Localizacao__r.Localizacao__r.Sigla_do_estado_Omnibees__c.length() > 3?null:hotel.Localizacao__r.Localizacao__r.Sigla_do_estado_Omnibees__c; 
            enderecoBilling.State = enderecoBilling.Country == null? null: enderecoBilling.State;
            enderecoBilling.BuildingFloorRoom = BUILDING_FLOOR_ROOM;
            enderecoBilling.AddressType = ENDERECO_COBRANCA;
            enderecoBilling.StreetNo = STREET_NUMBER;
            enderecoBilling.RowNum = 0;
            enderecoBilling.BPCode = hotel.Name;

            enderecos.add(enderecoBilling);

            BPAddress enderecoShipping = new BPAddress();
            enderecoShipping.AddressName = NOME_ENDERECO_CORRESPONDENCIA;
            enderecoShipping.Street = hotel.Endereco_do_hotel_Omnibees__c == null?null: hotel.Endereco_do_hotel_Omnibees__c.length() > 100?null:hotel.Endereco_do_hotel_Omnibees__c;
            enderecoShipping.Block = ' ';
            enderecoShipping.ZipCode = hotel.CEP_hotel_Omnibees__c == null?null: hotel.CEP_hotel_Omnibees__c.length() > 100?null:hotel.CEP_hotel_Omnibees__c;
            enderecoShipping.City = hotel.Localizacao__r.Cidade_Omnibees__c == null? null: hotel.Localizacao__r.Cidade_Omnibees__c.length() > 100?null:hotel.Localizacao__r.Cidade_Omnibees__c;
            enderecoShipping.County = COUNTY;
            enderecoShipping.Country = hotel.Localizacao__r.Localizacao__r.Localizacao__r.Pais_Omnibees__c == null ?null: hotel.Localizacao__r.Localizacao__r.Localizacao__r.Pais_Omnibees__c.length() > 2?null:hotel.Localizacao__r.Localizacao__r.Localizacao__r.Pais_Omnibees__c;
            enderecoShipping.State = hotel.Localizacao__r.Localizacao__r.Sigla_do_estado_Omnibees__c == null? null: hotel.Localizacao__r.Localizacao__r.Sigla_do_estado_Omnibees__c.length() > 3?null:hotel.Localizacao__r.Localizacao__r.Sigla_do_estado_Omnibees__c;
            enderecoShipping.State = enderecoShipping.Country == null? null: enderecoShipping.State;
            enderecoShipping.BuildingFloorRoom = BUILDING_FLOOR_ROOM;
            enderecoShipping.AddressType = ENDERECO_CORRESPONDENCIA;
            enderecoShipping.StreetNo = STREET_NUMBER;
            enderecoShipping.RowNum = 1;
            enderecoShipping.BPCode = hotel.Name;

            enderecos.add(enderecoShipping);
            this.BPAddresses = enderecos;
        }
    }

    // Fim - US 2417125 - Benedito Reis Junior - 22/09/2022
}