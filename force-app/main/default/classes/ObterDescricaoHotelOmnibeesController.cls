public without sharing class ObterDescricaoHotelOmnibeesController {

    @AuraEnabled
    public static DescricaoDeHotelDTO executar (Requisicao requisicao) {
        Log log = new Log();

        try {
            ObterDescricaoHoteisOmnibeesUseCase.DetalhesDoHotel detalhesDoHotel = new ObterDescricaoHoteisOmnibeesUseCase ( 
                new DescricaoDeHoteisOmnibeesCallout(log), new PesquisarHoteisCalloutOmnibees(log)).executar(requisicao);
            System.debug('detalhesDoHotel EDU ' + detalhesDoHotel);

            return new DescricaodeHotelMapper().mapear(detalhesDoHotel);

        } catch (Exception ex) {
            new Log().excecao(ex);
            return new DescricaoDeHotelDTO();
        }
    }

    @AuraEnabled
    public static Boolean isCommunity() { return Site.getSiteId() != null; }

    public class Requisicao implements ObterDescricaoHoteisOmnibeesUseCase.IRequisicao {

        @AuraEnabled
        public Integer codigoDoHotel {get; set;}

        public Integer getCodigoDoHotel() {
            return this.codigoDoHotel;
        }
    }

    private class DescricaodeHotelMapper {

        public DescricaoDeHotelDTO mapear (ObterDescricaoHoteisOmnibeesUseCase.DetalhesDoHotel detalhesDoHotel) {
            DescricaoDeHotelDTO disponibilidadeDTO = new DescricaoDeHotelDTO();

            disponibilidadeDTO.horario.horarioDeCheckIn = detalhesDoHotel.obterHoraDeCheckIn();
            disponibilidadeDTO.horario.horarioDeCheckOut = detalhesDoHotel.obterHoraDeCheckOut();

            disponibilidadeDTO.urlsDasImagensDoHotel = detalhesDoHotel.obterUrlsDeImagensDoHotel();
            
            system.debug('disponibilidadeDTO EDU' + disponibilidadeDTO);

            for(ObterDescricaoHoteisOmnibeesUseCase.IQuartoOmnibees detalheDoQuarto : detalhesDoHotel.obterDescricaoQuartos()) {
                QuartoDTO quartoDTO = new QuartoDTO();
                quartoDTO.descriptiveText = detalheDoQuarto.obterDescriptiveText();
                quartoDTO.maxOccupancy = detalheDoQuarto.obterMaxOccupancy();
                quartoDTO.roomAmenities = detalheDoQuarto.obterRoomAmenities();
                quartoDTO.idQuarto = detalheDoQuarto.obterIdQuarto();
                quartoDTO.urlImagens = detalheDoQuarto.obterUrlImg();
                system.debug('UrlImg ' + quartoDTO.urlImagens);
                quartoDTO.description = detalheDoQuarto.obterDescription();
                system.debug('quartoDTO EDU' + quartoDTO);
                disponibilidadeDTO.quartos.add(quartoDTO);
            }
			system.debug('disponibilidadeDTO EDU 2' + disponibilidadeDTO);
            return disponibilidadeDTO;
        }

    }

    public class DescricaoDeHotelDTO {
        @AuraEnabled 
        public List<QuartoDTO> quartos;

        @AuraEnabled 
        public HorarioDTO horario;

        @AuraEnabled 
        public List<String> urlsDasImagensDoHotel;

        public DescricaoDeHotelDTO() {
            this.quartos = new List<QuartoDTO>();
            this.horario = new HorarioDTO();
            this.urlsDasImagensDoHotel = new List<String>();
        }
    }

    public class QuartoDTO {

        @AuraEnabled
        public String descriptiveText;

        @AuraEnabled
        public Integer maxOccupancy;

        @AuraEnabled
        public List<String> roomAmenities;

        @AuraEnabled
        public Integer idQuarto;

        @AuraEnabled
        public List<String> description;

        @AuraEnabled
        public List<String> urlImagens;
    }

    public class HorarioDTO {
        @AuraEnabled 
        public String horarioDeCheckIn;

        @AuraEnabled 
        public String horarioDeCheckOut;
    }
}