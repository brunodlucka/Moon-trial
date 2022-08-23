public without sharing class ObterDescricaoHotelOmnibeesController {

    @AuraEnabled
    public static DescricaoDeHotelDTO executar (Requisicao requisicao) {
        Log log = new Log();

        try {
            ObterDescricaoHoteisOmnibeesUseCase.DetalhesDoHotel detalhesDoHotel = new ObterDescricaoHoteisOmnibeesUseCase ( 
                new DescricaoDeHoteisOmnibeesCallout(log), new PesquisarHoteisCalloutOmnibees(log)).executar(requisicao);

            return new DescricaodeHotelMapper().mapear(detalhesDoHotel);

        } catch (Exception ex) {
            new Log().excecao(ex);
            return new DescricaoDeHotelDTO();
        }
    }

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

            for(ObterDescricaoHoteisOmnibeesUseCase.IQuartoOmnibees detalheDoQuarto : detalhesDoHotel.obterDescricaoQuartos()) {
                QuartoDTO quartoDTO = new QuartoDTO();
                quartoDTO.descriptiveText = detalheDoQuarto.obterDescriptiveText();
                system.debug('descriptiveText ' + quartoDTO.descriptiveText);
                quartoDTO.maxOccupancy = detalheDoQuarto.obterMaxOccupancy();
                quartoDTO.roomAmenities = detalheDoQuarto.obterRoomAmenities();
                quartoDTO.idQuarto = detalheDoQuarto.obterIdQuarto();
                quartoDTO.description = detalheDoQuarto.obterDescription();
                disponibilidadeDTO.quartos.add(quartoDTO);
            }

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
    }

    public class HorarioDTO {
        @AuraEnabled 
        public String horarioDeCheckIn;

        @AuraEnabled 
        public String horarioDeCheckOut;
    }
}