public class MarcarReservaOmnibeesCallout {
    private Log log = new Log();

    public MarcarReserveOmnibeesResponse marcar (Input entrada) {
        HttpRestBuilder montador = new HttpRestBuilder();

        MarcarReservaOmnibeesRequestBuilder criadorDaRequisicao = new MarcarReservaOmnibeesRequestBuilder(entrada);

        MarcarReservaOmnibeesRequest requisicao = criadorDaRequisicao.criar();

        HttpResponse resposta = montador.setCustomSettings('CriarReservaDeHotelOmnibees')
        .setHeader(requisicao.obterCabecalhos())
        .setBody(requisicao.converterParaJSON())
        .send();

        this.log.add(montador.getHttpRequest(), resposta, LogTipo.INTEGRACAO_OMNIBEES);

        System.debug(resposta.getBody());

        return (MarcarReserveOmnibeesResponse) JSON.deserialize(resposta.getBody(), MarcarReserveOmnibeesResponse.class);
    }

    public void salvarLog () {
        this.log.salvar();
    }

    public class Input {
        private Integer moeda;
        private Integer codigoDoHotel;
        private List<QuartoParaReserva> quartosParaReserva;
        private List<HospedesNomeadosOmnibees> hospedesNomeadosDosQuartos;
        private String uniqueID;

        public void definirUniqueID (String uniqueID) {
            this.uniqueID = uniqueID;
        }

        public void definirMoeda (Integer moeda) {
            this.moeda = moeda;
        }

        public void definirCodigoDoHotel (Integer codigoDoHotel) {
            this.codigoDoHotel = codigoDoHotel;
        }

        public void definirQuartosParaReserva (List<QuartoParaReserva> quartos) {
            this.quartosParaReserva = quartos;
        }

        public void definirHospedesNomeadosDosQuartos (List<HospedesNomeadosOmnibees> hospedesNomeadosDoQuarto) {
            this.hospedesNomeadosDosQuartos = hospedesNomeadosDoQuarto;
        }

        public Integer obterMoeda () {
            return moeda;
        }

        public Integer obterCodigoDoHotel () {
            return codigoDoHotel;
        }

        public List<QuartoParaReserva> obterQuartosParaReserva () {
            return quartosParaReserva;
        }

        public List<HospedesNomeadosOmnibees> obterHospedesNomeadosDosQuartos () {
            return hospedesNomeadosDosQuartos;
        }

        public String obterUniqueID() {
            return this.uniqueID;
        }
    }

    public class MarcarReservaOmnibeesRequestBuilder {
        private Input entrada;

        public MarcarReservaOmnibeesRequestBuilder (Input entrada) {
            this.entrada = entrada;
        }

        private OmnibeesData.GuaranteeAccepted criarGuaranteeAccepted () {
            OmnibeesData.GuaranteeAccepted guaranteeAccepted = new OmnibeesData.GuaranteeAccepted();

            guaranteeAccepted.setGuaranteeTypeCode(OmnibeesData.GUARANTEE_TYPE_CODE_VOUCHER);

            return guaranteeAccepted;
        }
        
        private List<OmnibeesData.GuaranteeAccepted> criarGuaranteesAccepted () {
            List<OmnibeesData.GuaranteeAccepted> guaranteesAccepted = new List<OmnibeesData.GuaranteeAccepted>();

            guaranteesAccepted.add(criarGuaranteeAccepted());

            return guaranteesAccepted;
        }

        private OmnibeesData.GuaranteesAcceptedType criarGuaranteesAcceptedType () {
            OmnibeesData.GuaranteesAcceptedType guaranteesAcceptedType = new OmnibeesData.GuaranteesAcceptedType();

            guaranteesAcceptedType.setGuaranteesAccepted(criarGuaranteesAccepted());

            return guaranteesAcceptedType;
        }

        private OmnibeesData.Guarantee criarGarantia () {
            OmnibeesData.Guarantee guarantee = new OmnibeesData.Guarantee();

            guarantee.setGuaranteesAcceptedType(criarGuaranteesAcceptedType());

            return guarantee;
        }

        private OmnibeesData.ResGlobalInfo criarResGlobalInfo () {
            OmnibeesData.ResGlobalInfo resGlobalInfo = new OmnibeesData.ResGlobalInfo();

            resGlobalInfo.setTotal(criarTotal());
            resGlobalInfo.setGuarantee(criarGarantia());
            resGlobalInfo.setHotelReservationsIDsType(criarHotelReservationsIDsType());
            resGlobalInfo.setCommentsType(criarCommentsType());

            return resGlobalInfo;
        }

        private OmnibeesData.CommentsType criarCommentsType() {
            OmnibeesData.CommentsType commentsType = new OmnibeesData.CommentsType();
            commentsType.setComments(new List<OmnibeesData.Comment> {
                criarComment()
            });

            return commentsType;
        }

        private OmnibeesData.Comment criarComment() {
            return new OmnibeesData.Comment(entrada.obterUniqueID());
        }

        private OmnibeesData.HotelReservationsIDsType criarHotelReservationsIDsType() {
            OmnibeesData.HotelReservationsIDsType hotelReservationsIDsType = new OmnibeesData.HotelReservationsIDsType();
            hotelReservationsIDsType.setHotelReservationIDs(new List<OmnibeesData.HotelReservationID> {
                criarHotelReservationID()
            });

            return hotelReservationsIDsType;
        }

        private OmnibeesData.HotelReservationID criarHotelReservationID() {
            return new OmnibeesData.HotelReservationID(entrada.obterUniqueID());
        }

        private OmnibeesData.Total criarTotal () {
            OmnibeesData.Total total = new OmnibeesData.Total();

            total.setAmountIsPackage(false);
            total.setAmountIncludingMarkup(false);

            total.setCurrencyCode(entrada.obterMoeda());
            
            total.setChargeType(OmnibeesData.CHARGE_TYPE_PER_STAY);

            Decimal totalAntesDosImpostos = 0.0;
            Decimal totalDepoisDosImpostos = 0.0;

            for (QuartoParaReserva quartoParaReserva : entrada.obterQuartosParaReserva()) {
                OmnibeesData.RoomRate roomRate = quartoParaReserva.obterRoomRate();

                totalAntesDosImpostos += roomRate.getTotalBeforeTax();
                totalDepoisDosImpostos += roomRate.getTotalAfterTax();
            }

            total.setAmountBeforeTax(totalAntesDosImpostos);
            total.setAmountAfterTax(totalDepoisDosImpostos);

            return total;
        }

        private OmnibeesData.ProfileInfo criarProfileInfo (String givenName) {
            OmnibeesData.ProfileInfo profileInfo = new OmnibeesData.ProfileInfo();

            OmnibeesData.Profile profile = new OmnibeesData.Profile();

            OmnibeesData.Customer customer = new OmnibeesData.Customer();

            OmnibeesData.PersonName personName = new OmnibeesData.PersonName();

            personName.setGivenName(givenName);
            personName.setSurname('  ');

            customer.setPersonName(personName);

            profile.setCustomer(customer);

            profileInfo.setProfile(profile);

            return profileInfo;
        }

        private OmnibeesData.Profiles criarProfiles (String profileGivenName) {
            OmnibeesData.Profiles profiles = new OmnibeesData.Profiles();

            profiles.setProfileInfos(new List<OmnibeesData.ProfileInfo> {
                criarProfileInfo(profileGivenName)
            });

            return profiles;
        }

        private List<OmnibeesData.ResGuest> criarResGuests () {
            List<OmnibeesData.ResGuest> resGuests = new List<OmnibeesData.ResGuest>();

            Integer resGuestRPH = 1;

            for (HospedesNomeadosOmnibees hospedesNomeadosDoQuarto : entrada.obterHospedesNomeadosDosQuartos()) {
                for (AdultoNomeadoOmnibees adultoNomeado : hospedesNomeadosDoQuarto.obterAdultos()) {
                    OmnibeesData.ResGuest resGuest = new OmnibeesData.ResGuest();

                    resGuest.setResGuestRPH(resGuestRPH++);
                    resGuest.setAgeQualifyingCode(OmnibeesData.AGE_QUALIFY_CODE_ADULT);

                    resGuest.setPrimaryIndicator(adultoNomeado.obterPrincipal());
                    resGuest.setProfiles(criarProfiles(adultoNomeado.obterNome()));
                    
                    resGuests.add(resGuest);
                }

                for (CriancaNomeadaOmnibees criancaNomeada : hospedesNomeadosDoQuarto.obterCriancas()) {
                    OmnibeesData.ResGuest resGuest = new OmnibeesData.ResGuest();

                    resGuest.setPrimaryIndicator(false);
                    resGuest.setResGuestRPH(resGuestRPH++);
                    resGuest.setAgeQualifyingCode(OmnibeesData.AGE_QUALIFY_CODE_CHILD);
                    
                    resGuest.setAge(criancaNomeada.obterIdade());
                    resGuest.setProfiles(criarProfiles(criancaNomeada.obterNome()));

                    resGuests.add(resGuest);
                }
            }

            // for (HospedesOmnibees hospedesDoQuarto : entrada.obterHospedesNomeadosDosQuartos()) {
            //     for (Integer indiceDoAdulto = 0; indiceDoAdulto < hospedesDoQuarto.getAdultos(); indiceDoAdulto++) {
            //         Integer currentResGuestRPH = resGuestRPH++;

            //         OmnibeesData.ResGuest resGuest = new OmnibeesData.ResGuest();

            //         resGuest.setPrimaryIndicator(false);
            //         resGuest.setAgeQualifyingCode(OmnibeesData.AGE_QUALIFY_CODE_ADULT);
                    
            //         resGuest.setResGuestRPH(currentResGuestRPH);

            //         resGuest.setProfiles(criarProfiles('Adulto ' + currentResGuestRPH));

            //         resGuests.add(resGuest);
            //     }

            //     for (CriancaOmnibees crianca : hospedesDoQuarto.getCriancas()) {
            //         Integer currentResGuestRPH = resGuestRPH++;

            //         OmnibeesData.ResGuest resGuest = new OmnibeesData.ResGuest();

            //         resGuest.setPrimaryIndicator(false);
            //         resGuest.setAgeQualifyingCode(OmnibeesData.AGE_QUALIFY_CODE_CHILD);
                    
            //         resGuest.setAge(crianca.getIdade());
            //         resGuest.setResGuestRPH(currentResGuestRPH);
                    
            //         resGuest.setProfiles(criarProfiles('Criança ' + currentResGuestRPH));

            //         resGuests.add(resGuest);
            //     }
            // }

            // String nomeDoHospedePrincipal = entrada.obterNomeDoHospedePrincipal();

            // if (resGuests.size() > 0) {
            //     OmnibeesData.ResGuest hospedePrincipal = resGuests[0];

            //     hospedePrincipal.setPrimaryIndicator(true);
            //     hospedePrincipal.setProfiles(criarProfiles(nomeDoHospedePrincipal));
            // }

            return resGuests;
        }

        private OmnibeesData.ResGuestsType criarResGuestsType () {
            OmnibeesData.ResGuestsType resGuestsType = new OmnibeesData.ResGuestsType();
            
            resGuestsType.setResGuests(criarResGuests());

            return resGuestsType;
        }

        private List<OmnibeesData.RoomType> criarRoomTypes (OmnibeesData.RoomType roomType) {
            List<OmnibeesData.RoomType> roomTypes = new List<OmnibeesData.RoomType> {
                roomType
            };

            return roomTypes;
        }

        private List<OmnibeesData.RoomRate> criarRoomRates (OmnibeesData.RoomRate roomRate) {
            List<OmnibeesData.RoomRate> roomRates = new List<OmnibeesData.RoomRate> {
                roomRate
            };

            return roomRates;
        }

        private List<OmnibeesData.RatePlan> criarRatePlans (OmnibeesData.RatePlan ratePlan) {
            List<OmnibeesData.RatePlan> ratePlans = new List<OmnibeesData.RatePlan> {
                ratePlan
            };

            return ratePlans;
        }

        private List<OmnibeesData.GuestCount> criarGuestCounts (HospedesNomeadosOmnibees hospedesNomeadosDoQuarto) {
            List<AdultoNomeadoOmnibees> adultos = hospedesNomeadosDoQuarto.obterAdultos();
            List<CriancaNomeadaOmnibees> criancas = hospedesNomeadosDoQuarto.obterCriancas();

            Integer quantidadeDeAdultos = adultos.size();
            Integer quantidadeDeCriancas = criancas.size();

            List<OmnibeesData.GuestCount> guestCounts = new List<OmnibeesData.GuestCount>();

            OmnibeesData.GuestCount guestCountAdults = new OmnibeesData.GuestCount();
            
            guestCountAdults.setCount(quantidadeDeAdultos);
            guestCountAdults.setAgeQualifyCode(OmnibeesData.AGE_QUALIFY_CODE_ADULT);

            guestCounts.add(guestCountAdults);

            if (quantidadeDeCriancas > 0) {
                OmnibeesData.GuestCount guestCountChilds = new OmnibeesData.GuestCount();

                guestCountChilds.setCount(quantidadeDeCriancas);
                guestCountChilds.setAgeQualifyCode(OmnibeesData.AGE_QUALIFY_CODE_CHILD);

                guestCounts.add(guestCountChilds);
            }           

            return guestCounts;
        }

        private OmnibeesData.GuestCountsType criarGuestCountsType (HospedesNomeadosOmnibees hospedesNomeadosDoQuarto) {
            OmnibeesData.GuestCountsType guestCountsType = new OmnibeesData.GuestCountsType();

            guestCountsType.setGuestCounts(criarGuestCounts(hospedesNomeadosDoQuarto));

            return guestCountsType;
        }

        private OmnibeesData.BasicPropertyInfo criarBasicPropertyInfo () {
            Integer codigoDoHotel = entrada.obterCodigoDoHotel();

            OmnibeesData.BasicPropertyInfo basicPropertyInfo = new OmnibeesData.BasicPropertyInfo();

            OmnibeesData.HotelRef hotelRef = new OmnibeesData.HotelRef();

            hotelRef.setHotelCode(codigoDoHotel);

            basicPropertyInfo.setHotelRef(hotelRef);

            return basicPropertyInfo;
        }
        
        private OmnibeesData.RoomStay criarRoomStay (QuartoParaReserva quarto, HospedesNomeadosOmnibees hospedesNomeadosDoQuarto) {
            OmnibeesData.RoomStay roomStay = new OmnibeesData.RoomStay();

            OmnibeesData.RoomType roomType = quarto.obterRoomType();
            OmnibeesData.RoomRate roomRate = quarto.obterRoomRate();
            roomRate.anularServiceRPHsParaEfetuarReserva();
            OmnibeesData.RatePlan ratePlan = quarto.obterRatePlan();

            OmnibeesData.Total total = roomRate.getTotal();

            roomStay.setTotal(total);
            roomStay.setRoomTypes(criarRoomTypes(roomType));
            roomStay.setRoomRates(criarRoomRates(roomRate));
            roomStay.setRatePlans(criarRatePlans(ratePlan));
            roomStay.setBasicPropertyInfo(criarBasicPropertyInfo());
            roomStay.setGuestCountsType(criarGuestCountsType(hospedesNomeadosDoQuarto));
            
            return roomStay;
        }

        private List<OmnibeesData.RoomStay> criarRoomStays () {
            List<OmnibeesData.RoomStay> roomStays = new List<OmnibeesData.RoomStay>();

            List<QuartoParaReserva> quartosParaReserva = entrada.obterQuartosParaReserva();
            List<HospedesNomeadosOmnibees> hospedesNomeadosDosQuartos = entrada.obterHospedesNomeadosDosQuartos();

            for (Integer indice = 0; indice < quartosParaReserva.size() && indice < hospedesNomeadosDosQuartos.size(); indice++) {
                QuartoParaReserva quartoParaReserva = quartosParaReserva[indice];
                HospedesNomeadosOmnibees hospedesNomeadosDoQuarto = hospedesNomeadosDosQuartos[indice];

                OmnibeesData.RoomStay roomStay = criarRoomStay(quartoParaReserva, hospedesNomeadosDoQuarto);

                roomStays.add(roomStay);
            }

            Integer resGuestRPH = 1;

            for (OmnibeesData.RoomStay roomStay : roomStays) {
                for (OmnibeesData.GuestCount guestCount : roomStay.GuestCountsType.GuestCounts) {
                    List<Integer> listOfResGuestRPH = new List<Integer>();

                    for (Integer indice = 0; indice < guestCount.Count; indice++) {
                        listOfResGuestRPH.add(resGuestRPH++);
                    }

                    guestCount.ResGuestRPH = listOfResGuestRPH;
                }
            }

            return roomStays;
        }

        private OmnibeesData.RoomStaysType criarRoomStaysType () {
            OmnibeesData.RoomStaysType roomStaysType = new OmnibeesData.RoomStaysType();

            roomStaysType.setRoomStays(criarRoomStays());

            return roomStaysType;
        }

        private OmnibeesData.ResStatus criarResStatus () {
            OmnibeesData.ResStatus resStatus = new OmnibeesData.ResStatus();

            resStatus.setTransactionActionType(OmnibeesData.TRANSACTION_ACTION_TYPE_BOOK);

            return resStatus;
        }

        private OmnibeesData.HotelReservation criarHotelReservation () {
            OmnibeesData.HotelReservation hotelReservation = new OmnibeesData.HotelReservation();

            Datetime agora = Datetime.now();

            hotelReservation.setCreateDateTime(agora);
            hotelReservation.setLastModifyDateTime(agora);
            hotelReservation.setResGlobalInfo(criarResGlobalInfo());
            hotelReservation.setResGuestsType(criarResGuestsType());
            hotelReservation.setRoomStaysType(criarRoomStaysType());
            hotelReservation.setResStatus(criarResStatus());
			hotelReservation.setDefaultPOS();
            
            return hotelReservation;
        }

        private List<OmnibeesData.HotelReservation> criarHotelReservations () {
            List<OmnibeesData.HotelReservation> hotelReservations = new List<OmnibeesData.HotelReservation>();

            hotelReservations.add(criarHotelReservation());

            return hotelReservations;
        }

        private OmnibeesData.HotelReservationsType criarHotelReservationsType () {
            OmnibeesData.HotelReservationsType hotelReservationsType = new OmnibeesData.HotelReservationsType();
    
            hotelReservationsType.setHotelReservations(criarHotelReservations());

            return hotelReservationsType;
        }

        public MarcarReservaOmnibeesRequest criar () {
            MarcarReservaOmnibeesRequest requisicao = new MarcarReservaOmnibeesRequest();

            requisicao.definirTipoDeReservasDeHotel(criarHotelReservationsType());
    
            return requisicao;
        }
    }

    public class QuartoParaReserva {
        private OmnibeesData.RatePlan ratePlan;
        private OmnibeesData.RoomType roomType;
        private OmnibeesData.RoomRate roomRate;

        public void definirRatePlan (OmnibeesData.RatePlan ratePlan) {
            this.ratePlan = ratePlan;
        }

        public void definirRoomType (OmnibeesData.RoomType roomType) {
            this.roomType = roomType;
        }

        public void definirRoomRate (OmnibeesData.RoomRate roomRate) {
            this.roomRate = roomRate;
        }    

        public OmnibeesData.RatePlan obterRatePlan () {
            return ratePlan;
        }

        public OmnibeesData.RoomType obterRoomType () {
            return roomType;
        }

        public OmnibeesData.RoomRate obterRoomRate () {
            return roomRate;
        }
    }

    public class MarcarReservaOmnibeesRequest extends RequisicaoOmnibees {
        public OmnibeesData.HotelReservationsType HotelReservationsType;

        public void definirTipoDeReservasDeHotel (OmnibeesData.HotelReservationsType tipoDeReservasDeHotel) {
            HotelReservationsType = tipoDeReservasDeHotel;
        }
    }

    public class MarcarReserveOmnibeesResponse {
        public OmnibeesData.HotelReservationsType HotelReservationsType;
        public OmnibeesData.WarningsType WarningsType;
        public OmnibeesData.ErrorsType ErrorsType;

        public Boolean sucesso () {
            return WarningsType == null && ErrorsType == null;
        }

        public String obterNumeroDaReserva () {
            return HotelReservationsType.HotelReservations[0].UniqueID.ID;
        }

        /***********************************************/
        /*   US 2392213 - Daniel Fehnle - 17/08/2022   */
        /***********************************************/

        public Decimal obterValor() {
            return HotelReservationsType.HotelReservations[0].ResGlobalInfo.Total.AmountAfterTax;
        }   

        /***********************************************/
        /* Fim US 2392213 - Daniel Fehnle - 17/08/2022 */
        /***********************************************/
    }
}