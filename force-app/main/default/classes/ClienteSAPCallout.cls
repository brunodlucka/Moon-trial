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

    public Customer consultar(String documento) {
        
        Map<String,String> header = new Map<String,String>();
        header.put('Cookie', this.token.obter());
        
        HttpRestBuilder builder = new HttpRestBuilder();
        
        response = builder
            .setCustomSettings('ConsultaClienteSAP')
            .addPath(montarFiltro(documento, 'S'))
            .setHeader(header)
            .send();
        
        Customers cliente = (Customers)JSON.deserialize(response.getBody(), Customers.class);
        this.log.add(builder.getHttpRequest(), response, LogTipo.INTEGRACAO_SAP );

        if(cliente.clienteEncontrado()){
            return cliente.value[0];
        }
        return null;
    }

    public Boolean cadastrar(Account conta, Boolean fornecedor) {
        
        Customer cliente = new Customer();
        cliente.converterDa(conta,fornecedor);
        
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

        return this.responseSucesso();
    }

    public void atualizar(Account conta, String formaPagamento, String banco) {
        
        Customer cliente = new Customer();
        cliente.converterAtualizarDa(conta, formaPagamento, banco);
        
        Map<String,String> header = new Map<String,String>();
        header.put('Cookie', this.token.obter());
        
        HttpRestBuilder builder = new HttpRestBuilder();
        
        String idSAP = conta.Id_SAP_txt__c ?? conta.Id_SAP__c;

        response = builder
            .setCustomSettings('AtualizaClienteSAP')
            .addPath(montarPath(idSAP))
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
        
        String idSAP = conta.Id_SAP_txt__c ?? conta.Id_SAP__c;

        response = builder
            .setCustomSettings('AtualizaClienteSAP')
            .addPath(montarPath(idSAP))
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

    private String montarFiltro(String documento, String cardType){
        return '?$filter=FederalTaxID+eq+\''+ documento +'\'+and+CardType+eq+\''+ cardType +'\'+&$orderby=CreateDate+desc&$top=1';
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

            String idSAP = conta.Id_SAP_txt__c ?? conta.Id_SAP__c;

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
            enderecoBilling.BPCode = idSAP;
            enderecoBilling.RowNum = 0;
            enderecos.add(enderecoBilling);

            BPAddress enderecoShipping = new BPAddress();
            enderecoShipping = enderecoBilling.clone();
            enderecoShipping.AddressName = CORRESPONDENCIA;
            enderecoShipping.AddressType = ENDERECO_ENTREGA;
            enderecoShipping.RowNum = 1;
            enderecos.add(enderecoShipping);

            this.BPAddresses = enderecos;
        }
    }

    public class Customers{
        public List<Customer> value { get; set; }

        public Boolean clienteEncontrado() {return value != null && !value.isEmpty();}
    }

    public class Customer {

        private transient final String CARD_TYPE = 'cCustomer';
        private transient final String CARD_TYPE_FORNECEDOR = 'S';
        private transient final String COBRANCA = 'Cobrança';
        private transient final String CORRESPONDENCIA = 'Correspondência';
        private transient final String TAXA_FISCAL = 'Isento';
        private transient final String ENDERECO_COBRANCA = 'bo_BillTo';
        private transient final String ENDERECO_ENTREGA = 'bo_ShipTo';
        private transient final String PAIS = 'BR';

        public String Phone1 { get; set; }
        public String CardCode { get; set; }
        public String CardName { get; set; }
        public String CardType { get; set; }
        public String Cellular { get; set; }
        public Integer GroupCode { get; set; }
        public String EmailAddress { get; set; }
        public String U_SBZ_CodCart { get; set; }
        public String LinkedBusinessPartner { get; set; }
        public List<BPAddress> BPAddresses { get; set; }
        public List<BPFiscalTaxIDCollection> BPFiscalTaxIDCollection { get; set; }

        public void converterDa (Account conta, Boolean fornecedor) {
            if (fornecedor) {
                this.GroupCode = 115; //Parametrizar pós-resap
                this.CardType = CARD_TYPE_FORNECEDOR;
                this.CardCode = conta.IDSAPFornecedor__c;
                this.LinkedBusinessPartner = conta.Id_SAP_txt__c ?? conta.Id_SAP__c;
            } else {
                this.GroupCode = 100; //Parametrizar pós-resap
                this.CardType = CARD_TYPE;
                this.CardCode = conta.Id_SAP_txt__c ?? conta.Id_SAP__c;
            }

            this.Phone1 = conta.Phone;
            this.Cellular = conta.Celular__c;
            this.EmailAddress = conta.Email__c;
            this.CardName = StringUtils.removerCaracterEspecial(conta?.Name?.toUpperCase());

            List<BPAddress> enderecos = new List<BPAddress>();

            BPAddress enderecoBilling = new BPAddress();
            enderecoBilling.AddressName = COBRANCA;
            enderecoBilling.Street = StringUtils.removerCaracterEspecial(conta?.BillingStreet?.toUpperCase());
            enderecoBilling.Block = StringUtils.removerCaracterEspecial(conta?.Bairro__c?.toUpperCase());
            enderecoBilling.StreetNo = conta.Numero_Local__c;
            enderecoBilling.BuildingFloorRoom = StringUtils.removerCaracterEspecial(conta?.Complemento__c?.toUpperCase());
            enderecoBilling.ZipCode = conta.BillingPostalCode;
            enderecoBilling.City = StringUtils.removerCaracterEspecial(conta?.BillingCity?.toUpperCase());
            enderecoBilling.State = StringUtils.removerCaracterEspecial(conta?.BillingState?.toUpperCase());
            enderecoBilling.AddressType = ENDERECO_COBRANCA;
            enderecoBilling.Country = PAIS;
            enderecoBilling.BPCode = fornecedor ? conta.IDSAPFornecedor__c : this.CardCode;
            enderecoBilling.RowNum = 0;
            enderecos.add(enderecoBilling);

            BPAddress enderecoShipping = new BPAddress();
            enderecoShipping = enderecoBilling.clone();
            enderecoShipping.AddressName = CORRESPONDENCIA;
            enderecoShipping.AddressType = ENDERECO_ENTREGA;
            enderecoShipping.RowNum = 1;
            enderecos.add(enderecoShipping);
          
            this.BPAddresses = enderecos;

            List<BPFiscalTaxIDCollection> dadosFiscais = new List<BPFiscalTaxIDCollection>();

            BPFiscalTaxIDCollection dadoFiscal = new BPFiscalTaxIDCollection();
            dadoFiscal.TaxId1 = TAXA_FISCAL;
            dadoFiscal.BPCode = fornecedor ? conta.IDSAPFornecedor__c : this.CardCode;

            if(conta.Tipo_do_Documento__c == CustomerDocumentType.CNPJ) {
                dadoFiscal.TaxId0 = conta.Numero_do_Documento_2__c;
            }
            else {
                dadoFiscal.TaxId4 = conta.Numero_do_Documento_2__c;
            }
            dadosFiscais.add(dadoFiscal);

            this.BPFiscalTaxIDCollection = dadosFiscais;
        }

        public void converterAtualizarDa (Account conta, String formaPagamento, String banco) {

            this.CardCode = conta.Id_SAP_txt__c ?? conta.Id_SAP__c;
            this.CardName = conta.Name;
            this.CardType = CARD_TYPE;
            this.GroupCode = 100;
            this.EmailAddress = conta.Email__c;
            this.Cellular = conta.Celular__c;
            this.Phone1 = conta.Phone;
            this.U_SBZ_CodCart = ContratoPaiPickListsValues.getCodigoOperacao(formaPagamento, banco);

            List<BPFiscalTaxIDCollection> dadosFiscais = new List<BPFiscalTaxIDCollection>();

            BPFiscalTaxIDCollection dadoFiscal = new BPFiscalTaxIDCollection();
            dadoFiscal.TaxId1 = TAXA_FISCAL;
            dadoFiscal.BPCode = this.CardCode;
            dadoFiscal.TaxId4 = conta.Numero_do_Documento_2__c;
            dadosFiscais.add(dadoFiscal);

            this.BPFiscalTaxIDCollection = dadosFiscais;
        }
    }

    public class BPAddress {

        public String City { get; set; }
        public String Block { get; set; }
        public String State { get; set; }
        public String Street { get; set; }
        public String BPCode { get; set; }
        public String County { get; set; }
        public String ZipCode { get; set; }
        public Integer RowNum { get; set; }
        public String Country { get; set; }
        public String StreetNo { get; set; }
        public String AddressName { get; set; }
        public String AddressType { get; set; }
        public String BuildingFloorRoom { get; set; }
    }
    
    public class BPFiscalTaxIDCollection {

        public String BPCode { get; set; }
        public String TaxId0 { get; set; }
        public String TaxId1 { get; set; }
        public String TaxId4 { get; set; }
    }

    public class Hotel {

        private transient final String COUNTY = ' ';
        private transient final String STREET_NUMBER = '0';
        private transient final String CARD_TYPE = 'cSupplier';
        private transient final String BUILDING_FLOOR_ROOM = null;
        private transient final String ENDERECO_COBRANCA = 'bo_BillTo';
        private transient final String NOME_ENDERECO_COBRANCA = 'Cobrança';
        private transient final String ENDERECO_CORRESPONDENCIA = 'bo_ShipTo';
        private transient final String NOME_ENDERECO_CORRESPONDENCIA = 'Correspondência';
        
        public String Phone1 { get; set; }
        public String Phone2 { get; set; }
        public String CardCode { get; set; }
        public String CardName { get; set; }
        public String CardType { get; set; }
        public String Cellular { get; set; }
        public Integer GroupCode { get; set; }
        public String EmailAddress { get; set; }
        public List<BPAddress> BPAddresses { get; set; }

        public void converterDados (Administracao_Hotelaria__c hotel) {
            ParametrosHotelaria__mdt ph = ParametrosHotelaria__mdt.getInstance('CodigosDeHotelariaSAP');

            this.CardType = CARD_TYPE;
            this.CardCode = hotel.CardCodeSAPFormula__c; 
            this.GroupCode = (Integer) (hotel.Localizacao__r.Pais_Omnibees__c == 'Brasil' ? ph.CodigoHotelariaNacionalSAP__c : ph.CodigoHotelariaInternacionalSAP__c);
            this.CardName = StringUtils.removerCaracterEspecial(hotel.Hotel_Omnibees__c?.toUpperCase());
            this.Phone1 = hotel?.Telefone_contato_1__c?.length() < 20 ? hotel.Telefone_contato_1__c : null;
            this.Phone2 = hotel?.Telefone_contato_2__c?.length() < 20 ? hotel.Telefone_contato_2__c  : null;
            this.Cellular = hotel?.Telefone_contato_2__c?.length() < 51 ? hotel.Telefone_contato_2__c : null;
            this.EmailAddress = hotel.Email_hotel_Omnibees__c == null ? null : hotel.Email_hotel_Omnibees__c;

            List<BPAddress> enderecos = new List<BPAddress>();

            BPAddress enderecoBilling = new BPAddress();
            enderecoBilling.AddressName = NOME_ENDERECO_COBRANCA;

            String ruaEndereco = hotel?.Endereco_do_hotel_Omnibees__c?.length() < 101 ? StringUtils.removerCaracterEspecial(hotel.Endereco_do_hotel_Omnibees__c.toUpperCase()) : null;
            enderecoBilling.Street = ruaEndereco;
            enderecoBilling.Block = ' ';
            enderecoBilling.ZipCode = hotel?.CEP_hotel_Omnibees__c?.length() < 101 ? hotel.CEP_hotel_Omnibees__c : null;

            String cidadeEndereco = hotel?.Localizacao__r?.Cidade_Omnibees__c?.length() < 101 ? StringUtils.removerCaracterEspecial(hotel.Localizacao__r.Cidade_Omnibees__c.toUpperCase()) : null;
            enderecoBilling.City = cidadeEndereco;
            enderecoBilling.County = COUNTY;
            enderecoBilling.Country = hotel?.Localizacao__r?.Localizacao__r?.Localizacao__r?.Pais_Omnibees__c.length() < 3 ? hotel.Localizacao__r.Localizacao__r.Localizacao__r.Pais_Omnibees__c : null;
            
            if (!String.isEmpty(enderecoBilling.Country)) {
                if (!String.isEmpty(hotel?.Localizacao__r?.Localizacao__r?.Sigla_do_estado_Omnibees__c) && hotel.Localizacao__r.Localizacao__r.Sigla_do_estado_Omnibees__c.length() < 4) {
                    enderecoBilling.State = hotel.Localizacao__r.Localizacao__r.Sigla_do_estado_Omnibees__c;
                }                
            }

            enderecoBilling.BuildingFloorRoom = BUILDING_FLOOR_ROOM;
            enderecoBilling.AddressType = ENDERECO_COBRANCA;
            enderecoBilling.StreetNo = STREET_NUMBER;
            enderecoBilling.RowNum = 0;
            enderecoBilling.BPCode = hotel.Name;

            enderecos.add(enderecoBilling);

            BPAddress enderecoShipping = new BPAddress();
            enderecoShipping = enderecoBilling.clone();
            enderecoShipping.AddressName = NOME_ENDERECO_CORRESPONDENCIA;
            enderecoShipping.AddressType = ENDERECO_CORRESPONDENCIA;
            enderecoShipping.RowNum = 1;

            enderecos.add(enderecoShipping);

            this.BPAddresses = enderecos;
        }
    }
}