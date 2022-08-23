public without sharing class ObterDispHoteisOmnibeesController {

    @AuraEnabled
    public static DisponibilidadeDeHoteisDTO executar (Requisicao requisicao) {
        try {
            List<ObterDisponiblidadeHoteisOmnibeesUseCase.DetalhesDoHotel> detalhesDosHoteis = new ObterDisponiblidadeHoteisOmnibeesUseCase ( 
                new DisponibilidadeHoteisOmnibeesCallout(),
                new AdministracaoHotelariaRepository()).executar(requisicao);
            return new DisponibilidadeHoteisMapper().mapear(detalhesDosHoteis);

        } catch (Exception ex) {
            new Log().excecao(ex);
            return new DisponibilidadeDeHoteisDTO();
        }
    }

    public class Requisicao implements ObterDisponiblidadeHoteisOmnibeesUseCase.IRequisicao {
        @AuraEnabled
        public Integer codigoDaCidade {get; set;}

        @AuraEnabled
        public Integer codigoDoHotel {get; set;}

        @AuraEnabled
        public Datetime dataDeCheckIn {get; set;}

        @AuraEnabled
        public Datetime dataDeCheckOut {get; set;}

        @AuraEnabled
        public List<Quarto> quartos {get; set;}

        public Integer getCodigoDaCidade() {
            return this.codigoDaCidade;
        }

        public Integer getCodigoDoHotel() {
            return this.codigoDoHotel;
        }

        public Datetime getDataDeCheckIn() {
            return this.dataDeCheckIn;
        }

        public Datetime getDataDeCheckOut() {
            return this.dataDeCheckOut;
        }

        public List<Quarto> getQuartos() {
            return this.quartos;
        }
    }

    public class Quarto implements ObterDisponiblidadeHoteisOmnibeesUseCase.IQuarto {
        @AuraEnabled
        public Integer adultos {get; set;}

        @AuraEnabled
        public List<Crianca> criancas {get; set;}

        public Integer getAdultos () {
            return this.adultos;
        }

        public List<Crianca> getCriancas () {
            return this.criancas;
        }
    }

    public class Crianca implements ObterDisponiblidadeHoteisOmnibeesUseCase.ICrianca {
        @AuraEnabled
        public Integer idade {get; set;}

        public Integer getIdade () {
            return this.idade;
        }
    }

    private class DisponibilidadeHoteisMapper {
        public DisponibilidadeDeHoteisDTO mapear (List<ObterDisponiblidadeHoteisOmnibeesUseCase.DetalhesDoHotel> detalhesDosHoteis) {
            DisponibilidadeDeHoteisDTO disponibilidadeDTO = new DisponibilidadeDeHoteisDTO();
            for(ObterDisponiblidadeHoteisOmnibeesUseCase.DetalhesDoHotel detalhesDoHotel : detalhesDosHoteis) {
                HotelDTO hotelDTO = new HotelDTO();

                hotelDTO.urlDaImagemDoHotel = detalhesDoHotel.obterUrlDaImagemDoHotel();
                hotelDTO.nomeDoHotel = detalhesDoHotel.obterNomeDoHotel();
                hotelDTO.enderecoDoHotel = detalhesDoHotel.obterEnderecoDoHotel();
                hotelDTO.cidadeDoHotel = detalhesDoHotel.obterCidadeDoHotel();
                hotelDTO.estadoDoHotel = detalhesDoHotel.obterEstadoDoHotel();
                hotelDTO.paisDoHotel = detalhesDoHotel.obterPaisDoHotel();
                hotelDTO.descricaoDoHotel = detalhesDoHotel.obterDescricaoDoHotel();
                hotelDTO.classificacao = detalhesDoHotel.obterClassificacao();
                hotelDTO.valoresTaxaDiaria = detalhesDoHotel.obterValoresDeTaxaDiaria();
                hotelDTO.roomID = detalhesDoHotel.obterRoomID();
                hotelDTO.hotelCode = detalhesDoHotel.obterHotelCode();
                hotelDTO.ratePlanIds = detalhesDoHotel.obterRatePlanId();
                hotelDTO.amenidadesHotel = detalhesDoHotel.obterAmenidadesHotel();
                hotelDTO.amenidadesQuarto = detalhesDoHotel.obterAmenidadesQuarto();

                List<RoomTypeDTO> roomTypes = new List<RoomTypeDTO>();
                for(ObterDisponiblidadeHoteisOmnibeesUseCase.IRoomType rommTypeInterface : detalhesDoHotel.obterRoomTypes()) {
                    RoomTypeDTO roomType = new RoomTypeDTO();
                    roomType.Description = rommTypeInterface.obterRoomDescription().obterDescription();
                    roomType.MaxOccupancy = rommTypeInterface.obterMaxOccupancy();
                    roomType.RoomID = rommTypeInterface.obterRoomID();
                    roomType.RoomName = rommTypeInterface.obterRoomName();
                    roomTypes.add(roomType);
                }
                hotelDTO.roomTypes = roomTypes;

                List<RoomRateDTO> roomRates = new List<RoomRateDTO>();
                for(ObterDisponiblidadeHoteisOmnibeesUseCase.IRoomRate roomRateInterface : detalhesDoHotel.obterRoomRates()) {
                    RoomRateDTO roomRate = new RoomRateDTO();
                    roomRate.RoomID = roomRateInterface.obterRoomId();
                    roomRate.RatePlanID = roomRateInterface.obterRatePlanId();
                    roomRate.TotalAfterTax = roomRateInterface.getTotalAfterTax();
                    roomRates.add(roomRate);
                }
                hotelDTO.roomRates = roomRates;

                List<RatePlanDTO> ratePlans = new List<RatePlanDTO>();
                for(ObterDisponiblidadeHoteisOmnibeesUseCase.IRatePlan ratePlanInterface : detalhesDoHotel.obterRatePlans()) {
                    RatePlanDTO ratePlan = new RatePlanDTO();
                    ratePlan.AlimentacaoCode = ratePlanInterface.obterMealPlanCode();
                    ratePlan.Almoco = ratePlanInterface.almocoIncluso();
                    ratePlan.Janta = ratePlanInterface.jantaIncluso();
                    ratePlan.RatePlanId = ratePlanInterface.obterRatePlanId();
                    ratePlan.regimeAlimentacao = ratePlanInterface.obterRegimeDeAlimentacao();

                    List<CancelPenaltiesDTO> cancelPenaltiesList = new List<CancelPenaltiesDTO>();
                    for(ObterDisponiblidadeHoteisOmnibeesUseCase.ICancelPenalties politicaCancelamento : ratePlanInterface.obterPoliticasDeCancelamento()) {
                        CancelPenaltiesDTO cancelPenalties = new CancelPenaltiesDTO();
                        cancelPenalties.descricao = politicaCancelamento.obterDescription();
                        cancelPenalties.naoReembolsavel = politicaCancelamento.isNonRefundable();                        
                        cancelPenaltiesList.add(cancelPenalties);
                    }
                    ratePlan.CancelPenalties = cancelPenaltiesList;
                    ratePlans.add(ratePlan);
                }
                hotelDTO.ratePlans = ratePlans;

                hotelDTO.quartos = mapearRoomTypes(hotelDTO.roomTypes,hotelDTO.roomRates,hotelDTO.ratePlans,hotelDTO.classificacao);
                hotelDTO.latitude = detalhesDoHotel.obterLatitudeDoHotel();
                hotelDTO.longitude = detalhesDoHotel.obterLongitudeDoHotel();
                disponibilidadeDTO.hoteis.add(hotelDTO);
            }
            return disponibilidadeDTO;
        }

        private List<RoomTypeDTO> mapearRoomTypes(
            List<RoomTypeDTO> roomTypes,
            List<RoomRateDTO> roomRates,
            List<RatePlanDTO> ratePlans,
            List<String> classificacao
        ){
            Map<Integer,RoomTypeDTO> roomTypeMap = new Map<Integer, RoomTypeDTO>();

            for(RoomTypeDTO roomType : roomTypes){
                RoomTypeDTO tipoQuarto = new RoomTypeDTO();
                tipoQuarto.roomRates = new List<RoomRateDTO>();
                tipoQuarto.MaxOccupancy = roomType.MaxOccupancy;
                tipoQuarto.RoomName = roomType.RoomName;
                tipoQuarto.RoomID = roomType.RoomID;
                tipoQuarto.Description = roomType.Description;
                if(!roomTypeMap.containsKey(tipoQuarto.roomID)){
                    roomTypeMap.put(tipoQuarto.roomID, tipoQuarto);
                }
            }

            Integer index = 0;
            for(RoomRateDTO roomRate : roomRates){
                if(roomTypeMap.containsKey(roomRate.RoomID)){
                    RoomRateDTO taxaQuarto = new RoomRateDTO();
                    taxaQuarto.RatePlanID = roomRate.RatePlanID;
                    taxaQuarto.classificacao = classificacao[index];
                    taxaQuarto.RoomID = roomRate.RoomID;
                    taxaQuarto.TotalAfterTax = roomRate.TotalAfterTax;
                    taxaQuarto.ratePlan = new RatePlanDTO();
                    for(RatePlanDTO rp : ratePlans){
                        if(roomRate.RatePlanID == rp.RatePlanID){
                            taxaQuarto.ratePlan.RatePlanId = rp.RatePlanID;

                            List<CancelPenaltiesDTO> cancelPenaltiesList = new List<CancelPenaltiesDTO>();

                            for(CancelPenaltiesDTO politicaCancelamento : rp.CancelPenalties) {
                                CancelPenaltiesDTO cancelPenalties = new CancelPenaltiesDTO();
                                cancelPenalties.descricao = politicaCancelamento.descricao;
                                cancelPenalties.naoReembolsavel = politicaCancelamento.naoReembolsavel;
                                cancelPenaltiesList.add(cancelPenalties);
                            }
                            taxaQuarto.ratePlan.CancelPenalties = cancelPenaltiesList;
                            taxaQuarto.ratePlan.regimeAlimentacao = rp.regimeAlimentacao;
                            roomTypeMap.get(roomRate.RoomID).roomRates.add(taxaQuarto);
                        }
                    }
                }
                index++;
            }
            return roomTypeMap.values();
        }
    }

    public class DisponibilidadeDeHoteisDTO {
        @AuraEnabled public List<HotelDTO> hoteis;

        public DisponibilidadeDeHoteisDTO() {
            this.hoteis = new List<HotelDTO>();
        }
    }

    public class RoomTypeDTO {
        @AuraEnabled
        public Integer RoomID;
        @AuraEnabled
        public String RoomName;
        @AuraEnabled
        public Integer MaxOccupancy;
        @AuraEnabled
        public String Description;
        @AuraEnabled
        public List<RoomRateDTO> roomRates;
    }

    public class RoomRateDTO {
        @AuraEnabled
        public Datetime EffectiveDate;
        @AuraEnabled
        public Datetime ExpireDate;
        @AuraEnabled
        public Decimal TotalAfterTax;
        @AuraEnabled
        public Integer RoomID;
        @AuraEnabled
        public Integer RatePlanID;
        @AuraEnabled
        public RatePlanDTO ratePlan;
        @AuraEnabled
        public String classificacao;
    }

    public class RatePlanDTO {
        @AuraEnabled
        public Integer RatePlanId;
        @AuraEnabled
        public Boolean Almoco;
        @AuraEnabled
        public Boolean Janta;
        @AuraEnabled
        public String regimeAlimentacao;
        @AuraEnabled
        public Integer AlimentacaoCode;
        @AuraEnabled
        public List<CancelPenaltiesDTO> CancelPenalties;
    }

    public class CancelPenaltiesDTO {
        @AuraEnabled
        public String descricao;
        @AuraEnabled
        public Boolean naoReembolsavel;
    }

    public class HotelDTO {
        @AuraEnabled
        public List<RoomTypeDTO> quartos;

        @AuraEnabled
        public List<RoomTypeDTO> roomTypes;

        @AuraEnabled
        public String urlDaImagemDoHotel;

        @AuraEnabled
        public String nomeDoHotel;

        @AuraEnabled
        public String enderecoDoHotel;

        @AuraEnabled
        public String cidadeDoHotel;

        @AuraEnabled
        public String estadoDoHotel;

        @AuraEnabled
        public String paisDoHotel;

        @AuraEnabled
        public String descricaoDoHotel;

        @AuraEnabled
        public List<String> classificacao;

        @AuraEnabled
        public List<Decimal> valoresTaxaDiaria;

        @AuraEnabled
        public List<Integer> roomID;

        @AuraEnabled
        public Integer hotelCode;

        @AuraEnabled
        public List<Integer> mealPlanCode;

        @AuraEnabled
        public String politaDeCancelento;

        @AuraEnabled
        public List<Integer> ratePlanIds;

        @AuraEnabled
        public List<RatePlanDTO> ratePlans;

        @AuraEnabled
        public List<RoomRateDTO> roomRates;

        @AuraEnabled
        public String latitude;

        @AuraEnabled
        public String longitude;

        @AuraEnabled
        public List<AdministracaoHotelariaWrapper.HotelAmenity> amenidadesHotel;

        @AuraEnabled
        public List<AdministracaoHotelariaWrapper.RoomAmenity> amenidadesQuarto;
    }
}