public class PesquisarHoteisCalloutOmnibees implements
    SincronizarHotelariaUseCase.PesquisarHoteisCalloutOmnibees,
    HorariosDeHoteisOmnibees.IHorariosDeHoteisOmnibeesCallOut
{

    private Log log;

    public PesquisarHoteisCalloutOmnibees () {
        this.log = new Log();
    }

    public PesquisarHoteisCalloutOmnibees (Log log) {
        this.log = log;
    }

    @TestVisible
    public PesquisarHoteisRequisicaoOmnibees criarRequisicaoPeloCodigoDoEstado (Integer codigoDoEstado) {
        PesquisarHoteisRequisicaoOmnibees requisicao = new PesquisarHoteisRequisicaoOmnibees();

        Criteria criteria = new Criteria();

        Criterion criterion = new Criterion();

        Address address = new Address();

        address.definirCodigoDoEstado(codigoDoEstado);

        criterion.definirAddress(address);

        criteria.definirCriterion(criterion);
        criteria.definirAvailableOnlyIndicator(true);

        requisicao.definirCriteria(criteria);

        return requisicao;
    }

    public PesquisarHoteisRespostaOmnibees pesquisarPorCodigoDoEstado (Integer codigoDoEstado) {
        HttpRestBuilder montador = new HttpRestBuilder();

        PesquisarHoteisRequisicaoOmnibees requisicao = criarRequisicaoPeloCodigoDoEstado(codigoDoEstado);

        montador
            .setCustomSettings('PesquisarHoteisOmnibees')
            .setHeader(requisicao.obterCabecalhos())
            .setBody(requisicao.converterParaJSON());

        HttpResponse resposta = montador.send();

        log.add(montador.getHttpRequest(), resposta, LogTipo.INTEGRACAO_OMNIBEES);

        if (resposta.getStatusCode() != StatusCode.OK) {
            return null;
        }

        PesquisarHoteisRespostaOmnibees resp = (PesquisarHoteisRespostaOmnibees) JSON.deserialize(
            resposta.getBody(),
            PesquisarHoteisRespostaOmnibees.class
        );

        return resp;
    }

    @TestVisible
    private PesquisarHoteisRequisicaoOmnibees criarRequisicaoPeloCodigoDoHotel(Integer codigoDoHotel) {
        PesquisarHoteisRequisicaoOmnibees requisicao = new PesquisarHoteisRequisicaoOmnibees();
        Criteria criteria = new Criteria();
        Criterion criterion = new Criterion();

        List<HotelRef> hotelRefs = new List<HotelRef>();
        HotelRef hotelRef = new hotelRef();
        hotelRef.definirHotelCode(codigoDoHotel);
        hotelRefs.add(hotelRef);

        criterion.definirHotelRefs(hotelRefs);
        criteria.definirCriterion(criterion);
        criteria.definirAvailableOnlyIndicator(true);

        requisicao.definirCriteria(criteria);

        return requisicao;
    }

    public PesquisarHoteisRespostaOmnibees pesquisarPorCodigoDoHotel(Integer codigoDoHotel) {

        PesquisarHoteisRequisicaoOmnibees requisicao = criarRequisicaoPeloCodigoDoHotel(codigoDoHotel);

        HttpRestBuilder builder = new HttpRestBuilder();
        builder
            .setCustomSettings('PesquisarHoteisOmnibees')
            .setBody(requisicao.converterParaJSON())
            .setHeader(requisicao.obterCabecalhos());

        HttpResponse response = builder.send();

        this.log.add(builder.getHttpRequest(), response, LogTipo.INTEGRACAO_OMNIBEES);

        if (response.getStatusCode() != StatusCode.OK) {
            return null;
        }

        return (PesquisarHoteisRespostaOmnibees) JSON.deserialize(response.getBody(), PesquisarHoteisRespostaOmnibees.class);
    }

    public void salvarLog () {
        this.log.salvar();
    }

    @TestVisible
    public class PesquisarHoteisRequisicaoOmnibees extends RequisicaoOmnibees {
        @TestVisible
        private Criteria Criteria; 

        private void definirCriteria (Criteria criteria) {
            this.Criteria = criteria;
        }
    }
    
    @TestVisible
    private class Criteria {
        @TestVisible
        private Criterion Criterion;

        @TestVisible
        private Boolean AvailableOnlyIndicator;

        private void definirCriterion (Criterion criterion) {
            this.Criterion = criterion;
        }

        private void definirAvailableOnlyIndicator (Boolean availableOnlyIndicator) {
            this.AvailableOnlyIndicator = availableOnlyIndicator;
        }
    }

    @TestVisible
    private class Criterion {

        @TestVisible
        private Address Address;

        private void definirAddress (Address address) {
            this.Address = address;
        }

        @TestVisible
        private List<HotelRef> HotelRefs;

        private void definirHotelRefs(List<HotelRef> hotelRefs) {
            this.HotelRefs = hotelRefs;
        }
    }

    @TestVisible
    public class PesquisarHoteisRespostaOmnibees implements 
        SincronizarHotelariaUseCase.PesquisarHoteisRespostaOmnibees,
        HorariosDeHoteisOmnibees.IHorariosDeHoteisOmnibeesResponse
    {
        private PropertiesType PropertiesType;

        public List<Property> obterPropriedades () {
            if (PropertiesType == null) {
                return new List<Property>();
            }

            return PropertiesType.obterPropriedades();
        }

        public Policy obterHorariosOmnibees() {
            return this.PropertiesType.obterPropriedades()[0].obterPoliticas();
        }
    }

    public class PropertiesType {
        public List<Property> Properties; 

        public List<Property> obterPropriedades () {
            return Properties;
        }
    }

    @TestVisible
    public class Property implements SincronizarHotelariaUseCase.PropriedadeOmnibees , BatchInternationalHotels.PropriedadeOmnibees {
        
        private Address Address;
        private HotelRef HotelRef;
        private VendorMessagesType VendorMessagesType;
        private Policy Policy;
        private ContactNumbersType ContactNumbersType;  //Kaiser - OS 2417125 - API SAP - Sincronização hotel
        private Position Position;

        public Integer obterCodigoDoHotel () {
            return HotelRef.obterCodigo();
        }

        public String obterNomeDoHotel () {
            return HotelRef.obterNome();
        }

        public String obterDescricaoDoHotel () {
            return VendorMessagesType?.obterDescricao();
        }

        public String obterNomeDaCidade () {
            return Address.obterNomeDaCidade();
        }

        public Integer obterCodigoDaCidade () {
            return Address.obterCodigoDaCidade();
        }

        public String obterNomeDoEstado () {
            return Address.obterNomeDoEstado();
        }

        public Integer obterCodigoDoEstado () {
            return Address.obterCodigoDoEstado();
        }

        public String obterNomeDoPais () {
            return Address.obterNomeDoPais();
        }

        public Integer obterCodigoDoPais () {
            return Address.obterCodigoDoPais();
        }

        public String obterEnderecoHotel () {
            return Address.obterEnderecoHotel();
        }        
        // Kaiser - OS 2417125 - API SAP - Sincronização hotel [inicio]
        public String obterCEPDoHotel () {
            return Address.obterCEPDoHotel();
        }                
        public List<ContactNumbers> obterContatos () {
            if(this.ContactNumbersType == null)
                return new List<ContactNumbers>();

            return this.ContactNumbersType.obterContatos();
        }
        // Kaiser - OS 2417125 - API SAP - Sincronização hotel [final]        

        public Policy obterPoliticas() {
            return this.Policy;
        }

        public String obterLatitude() {
            return Position.obterLatitude();
        }
        public String obterLongitude() {
            return Position.obterLongitude();
        }

    }

    //Kaiser - OS 2417125 - API SAP - Sincronização hotel - [inicio]
    @TestVisible    
    public class ContactNumbersType {
        public List<ContactNumbers> ContactNumbers; 

        public List<ContactNumbers> obterContatos () {
            return ContactNumbers;
        }
    }

    @TestVisible
    public class ContactNumbers{
        public Integer ShareSyncInd     {get; set;}
        public Integer ShareMarketInd   {get; set;}
        public String  PhoneNumber      {get; set;}
        public Integer PhoneTechType    {get; set;}
        public String  Extension        {get; set;}
        public Integer PhoneLocationType{get; set;}
    }
    //Kaiser - OS 2417125 - API SAP - Sincronização hotel - [final]    

    @TestVisible
    private class Address {
        private String AddressLine;
        private Integer CityCode;
        private String CityName;
        private String PostalCode;
        private String StateProv;

        @TestVisible
        private Integer StateProvCode;

        private Integer ZoneCode;
        private String ZoneName;
        private String CountryName;
        private Integer CountryCode;

        private void definirCodigoDoEstado (Integer codigoDoEstado) {
            this.StateProvCode = codigoDoEstado;
        }

        public String obterNomeDaCidade () {
            return CityName;
        }

        public Integer obterCodigoDaCidade () {
            return CityCode;
        }

        public String obterNomeDoEstado () {
            return StateProv;
        }

        public Integer obterCodigoDoEstado () {
            return StateProvCode;
        }

        public String obterNomeDoPais () {
            return CountryName;
        }

        public Integer obterCodigoDoPais () {
            return CountryCode;
        }

        public String obterEnderecoHotel () {
            return AddressLine;
        }
        // Kaiser - OS 2417125 - API SAP - Sincronização hotel [inicio]
        public String obterCEPDoHotel () {
            return PostalCode;
        }                
        // Kaiser - OS 2417125 - API SAP - Sincronização hotel [final]
    }

    @TestVisible
    private class Position {
        private String Latitude;
        private String Longitude;

        public String obterLatitude() {
            return Latitude;
        }
        public String obterLongitude() {
            return Longitude;
        }
    }

    @TestVisible
    private class HotelRef {
        private Integer HotelCode;
        private String HotelName;
        private String BrandName;
        private Integer ChainCode;
        private String ChainName;

        public String obterNome () {
            return HotelName;
        }

        public Integer obterCodigo () {
            return HotelCode;
        }

        private void definirHotelCode (Integer HotelCode) {
            this.HotelCode = HotelCode;
        }
    }

    private class VendorMessagesType {
        private List<VendorMessage> VendorMessages;

        private String obterDescricao () {
            VendorMessage primeiraMensagemDeFornecedor = VendorMessages[0];

            return primeiraMensagemDeFornecedor.obterDescricao();
        }
    }

    private class VendorMessage {
        private String Description;

        private String obterDescricao () {
            return Description;
        }
    }

    @TestVisible
    private class Policy implements HorariosDeHoteisOmnibees.IHorariosOmnibees {
        private String CheckInTime;
        private String CheckOutTime;

        public String obterHoraDeCheckIn() {
            return this.CheckInTime;
        }

        public String obterHoraDeCheckOut() {
            return this.CheckOutTime;
        }
    }
}