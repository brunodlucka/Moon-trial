public class DescricaoDeHoteisOmnibeesCallout extends BaseCallOut implements ObterDescricaoHoteisOmnibeesUseCase.IDescricaoDeHoteisOmnibeesCallout {
    static final Integer INDICE_POSICAO_IMG = 1;
    Log log;
    public DescricaoDeHoteisOmnibeesCallout(Log log) {
        this.log = log;
    }
    public HotelDescriptiveInfoResponse obter(ObterDescricaoHoteisOmnibeesUseCase.IRequisicao requisicao) {
        HotelDescriptiveInfoRequest hotelInfo = new HotelDescriptiveInfoRequestConverter().converterDo(requisicao.getCodigoDoHotel());
        return montar(hotelInfo);
    }
    public HotelDescriptiveInfoResponse obter(Integer codigoDoHotel) {
        HotelDescriptiveInfoRequest hotelInfo = new HotelDescriptiveInfoRequestConverter().converterDo(codigoDoHotel);
        return montar(hotelInfo);
    }
    private HotelDescriptiveInfoResponse montar(HotelDescriptiveInfoRequest hotelInfo) {
        HttpRestBuilder builder = new HttpRestBuilder();
        response = builder
            .setCustomSettings('ObterDescricaoDeHoteisOmnibees')
            .setBody(hotelInfo.converterParaJSON())
            .setHeader(hotelInfo.obterCabecalhos())
            .send();
        this.log.add(builder.getHttpRequest(), response, LogTipo.INTEGRACAO_OMNIBEES);
        if (response.getStatusCode() != StatusCode.OK) {
            return null;
        }
        return (HotelDescriptiveInfoResponse) JSON.deserialize(response.getBody(), HotelDescriptiveInfoResponse.class);
    }
    public void salvarLog() {
        this.log.salvar();
    }
    public class HotelDescriptiveInfoRequest extends RequisicaoOmnibees {
        public HotelDescriptiveInfosType HotelDescriptiveInfosType { get; set; }
    }
    public class HotelDescriptiveInfosType {
        public List<HotelDescriptiveInfos> HotelDescriptiveInfos { get; set; }
        public String LangRequested = 'br';
    }
    public class HotelDescriptiveInfos {
        public FacilityInfo facilityInfo { get; set; }
        public HotelInfo hotelInfo { get; set; }
        public HotelRef hotelRef { get; set; }
        public MultimediaObjects multimediaObjects { get; set; }
    }
    public class FacilityInfo {
        public Boolean SendGuestRooms;
        public GuestRoomsType GuestRoomsType { get; set; }
    }

    public class HotelAmenity {
        public String HotelAmenity {get; set;}
        public String Code {get; set;}
    }

    public class OwnershipManagementInfosType {
        public List<OwnershipManagementInfo> OwnershipManagementInfo { get; set; }
    }

    public class OwnershipManagementInfo {
        public List<String> Emails { get; set; }
    }

    public class HotelInfo {
        public Boolean SendData;
        public Descriptions Descriptions { get; set; }
        public List<HotelAmenity> HotelAmenities {get; set;}
        public OwnershipManagementInfosType OwnershipManagementInfosType {get; set;}
        private List<MultimediaDescriptions> obterMultimediaDescriptions() {
            return this.Descriptions.obterMultimediaDescriptions();
        }
    }

    public class HotelRef {
        public Integer HotelCode {get; set;}
        public String ChainName {get; set;}
    }

    public class MultimediaObjects {
        public Boolean SendData;
    }

    public class HotelDescriptiveInfoResponse implements ObterDescricaoHoteisOmnibeesUseCase.IDescricaoDeHoteisOmnibeesResponse{
        public String EchoToken { get; set; }
        public DateTime TimeStamp { get; set; }
        public HotelDescriptiveContentsType HotelDescriptiveContentsType { get; set; }
        
        public List<GuestRooms> obterDescricaoQuartos() {
            if(this.HotelDescriptiveContentsType == null) {
                return new List<GuestRooms>();
            }
            return this.HotelDescriptiveContentsType.HotelDescriptiveContents[0].FacilityInfo.GuestRoomsType.GuestRooms;
        }

        public HotelDescriptiveContents obterInformacoesAdicionais() {
            List<HotelDescriptiveContents> hdc = this.HotelDescriptiveContentsType?.HotelDescriptiveContents;
            if(hdc != null && hdc.size() > 0) {
                return hdc[0];
            }
            return null;
        }

        public List<String> obterUrlsDeImagensDoHotel() {
            List<String> urlsDeImagens = new List<String>();
            Integer limiteImgs = 150;
            if(this.HotelDescriptiveContentsType == null) return null;
            for(MultimediaDescriptions multimediaDescription : this.HotelDescriptiveContentsType.obterMultimediaDescriptions()) {
                if(multimediaDescription.ImageItemsType != null) {
                    List<ImageItem> listaDeImagens = multimediaDescription.obterImageItems();
                    for(ImageItem imageItem : listaDeImagens) {
                        urlsDeImagens.add(imageItem.URL.Address);
                        
                        if (urlsDeImagens.size() == limiteImgs)
                            break;
                    }
                }
            }
            return urlsDeImagens;
        }
    }

    public class HotelDescriptiveContentsType {
        public List<HotelDescriptiveContents> HotelDescriptiveContents { get; set; }
        private List<MultimediaDescriptions> obterMultimediaDescriptions() {
            return this.HotelDescriptiveContents[0].obterMultimediaDescriptions();
        }
    }

    public class HotelDescriptiveContents {
        public FacilityInfo FacilityInfo { get; set; }
        public HotelInfo HotelInfo { get; set; }
        public HotelRef HotelRef { get; set; }
        
        private List<MultimediaDescriptions> obterMultimediaDescriptions() {
            return this.HotelInfo.obterMultimediaDescriptions();
        }
    }

    public class GuestRoomsType {
        public List<GuestRooms> GuestRooms { get; set; }
    }

    public class GuestRooms implements ObterDescricaoHoteisOmnibeesUseCase.IQuartoOmnibees{
        public String DescriptiveText { get; set; }
        public Integer MaxOccupancy { get; set; }
        public Integer ID { get; set; }
        public MultimediaDescriptionsType MultimediaDescriptionsType { get; set; }
        public AmenitiesType AmenitiesType { get; set; }
        public String obterDescriptiveText(){
        return DescriptiveText;
        }

        public List<String> obterUrlImg() {
            List<String> imagens = new List<String>();
            if(!quartoPossuiFoto()) {
                return imagens;
            }
            for(ImageItem imageItem : MultimediaDescriptionsType.MultimediaDescriptions[INDICE_POSICAO_IMG].ImageItemsType.ImageItems) {
                imagens.add(imageItem.URL.Address);
            }
            return imagens;
        }

        public Boolean quartoPossuiFoto() {
            return MultimediaDescriptionsType != null && MultimediaDescriptionsType.MultimediaDescriptions.size() >= 2;
        }

        public Integer obterMaxOccupancy(){
            return MaxOccupancy;
        }

        public Integer obterIdQuarto(){
            return ID;
        }

        public List<String> obterRoomAmenities(){
            List<String> comodidades = new List<String>();
            if(AmenitiesType != null) {
                for (RoomAmenity RoomAmenity : AmenitiesType.RoomAmenities) {
                    if(roomAmenity.RoomAmenity == null){
                        comodidades.add('');
                    }
                    else{
                        comodidades.add(roomAmenity.RoomAmenity);
                    }
                }
            }
            return comodidades;
        }

        public List<String> obterDescription(){
            List<String> descriptionRoom = new List<String>();
            for(MultimediaDescriptions multimediaDescription : MultimediaDescriptionsType.MultimediaDescriptions){
                if(multimediaDescription.TextItemsType != null) {
                    for(TextItems textItem : multimediaDescription.TextItemsType.TextItems){
                        descriptionRoom.add(textItem.Description);
                    }
                }
            }
            return descriptionRoom;
        }
    }

    public class AmenitiesType {
        public List<RoomAmenity> RoomAmenities { get; set; }
    }

    public class Descriptions {
        public MultimediaDescriptionsType MultimediaDescriptionsType { get; set; }
        private List<MultimediaDescriptions> obterMultimediaDescriptions() {
            return this.MultimediaDescriptionsType.obterMultimediaDescriptions();
        }
    }

    public class MultimediaDescriptionsType {
        public List<MultimediaDescriptions> MultimediaDescriptions { get; set; }
        private List<MultimediaDescriptions> obterMultimediaDescriptions() {
            return this.MultimediaDescriptions;
        }
    }

    public class MultimediaDescriptions {
        public TextItemsType TextItemsType { get; set; }
        public ImageItemsType ImageItemsType { get; set; }
        private List<ImageItem> obterImageItems() {
            return this.ImageItemsType.ImageItems;
        }
    }

    public class ImageItemsType {
        public List<ImageItem> ImageItems { get; set; }
    }

    public class ImageItem {
        public URL URL { get; set; }
    }

    public class URL {
        public string Address { get; set; }
    }

    public class TextItemsType {
        public List<TextItems> TextItems { get; set; }
    }

    public class TextItems {
        public String Description { get; set; }
    }

    public class RoomAmenity {
        public String RoomAmenity { get; set; }
        public String Code { get; set; }  // US 2417125 - Benedito Reis Junior - 28/09/2022
    }

    public class HotelDescriptiveInfoRequestConverter {
        public HotelDescriptiveInfoRequest converterDo(Integer codigoDoHotel) {
            HotelDescriptiveInfoRequest  hotelDescriptiveInfoRequest = new HotelDescriptiveInfoRequest();
            HotelDescriptiveInfosType hotelDescriptiveInfosType = new HotelDescriptiveInfosType();
            HotelDescriptiveInfos hotelDescriptiveInfo = new HotelDescriptiveInfos();
            hotelDescriptiveInfoRequest.HotelDescriptiveInfosType = hotelDescriptiveInfosType;
            hotelDescriptiveInfoRequest.HotelDescriptiveInfosType.HotelDescriptiveInfos = new List<HotelDescriptiveInfos> {hotelDescriptiveInfo};
            hotelDescriptiveInfoRequest.HotelDescriptiveInfosType.HotelDescriptiveInfos[0].FacilityInfo = converterFacilityInfo();
            hotelDescriptiveInfoRequest.HotelDescriptiveInfosType.HotelDescriptiveInfos[0].HotelInfo = converterHotelInfo();
            hotelDescriptiveInfoRequest.HotelDescriptiveInfosType.HotelDescriptiveInfos[0].HotelRef = converterHotelRef(codigoDoHotel);
            hotelDescriptiveInfoRequest.hotelDescriptiveInfosType.HotelDescriptiveInfos[0].MultimediaObjects = converterMultimediaObjects();
            return hotelDescriptiveInfoRequest;
        }
        private FacilityInfo converterFacilityInfo() {
            FacilityInfo facilityInfo = new FacilityInfo();
            facilityInfo.SendGuestRooms = true;
            return facilityInfo;
        }
        private HotelInfo converterHotelInfo() {
            HotelInfo hotelInfo = new HotelInfo();
            hotelInfo.SendData = true;
            return hotelInfo;
        }
        private HotelRef converterHotelRef(Integer codigoDoHotel) {
            HotelRef hotelRef = new HotelRef();
            hotelRef.HotelCode = codigoDoHotel;
            return hotelRef;
        }
        private MultimediaObjects converterMultimediaObjects() {
            MultimediaObjects multimediaObjects = new MultimediaObjects();
            multimediaObjects.SendData = true;
            return multimediaObjects;
        }
    }
}