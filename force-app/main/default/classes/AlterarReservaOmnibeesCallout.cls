public class AlterarReservaOmnibeesCallout extends BaseCallOut implements AlterarReservaOmnibeesUseCase.IAlterarReservaOmnibeesCallout
{
    Log log;

    public AlterarReservaOmnibeesCallout(Log log)
    {
        this.log = log;
    }

    public AlterarReservaOmnibeesCallout() 
    {
        this.log = new Log();
    }

    public SendHotelResModifyResponse executar(Entrada entrada, String resStatus)
    {
        SendHotelResModifyRequest requisicaoDeAlteracao = new SendHotelResModifyRequestConverter().converterDa(entrada);
        requisicaoDeAlteracao.ResStatus = resStatus;
        System.debug('AlterarReservaOmnibeesCallout.executar '+resStatus+' >>> ' + JSON.serialize(requisicaoDeAlteracao));

        HttpRestBuilder builder = new HttpRestBuilder();
        response = builder
            .setCustomSettings('AlterarReservaDeHotelOmnibees')
            .setBody(JSON.serialize(requisicaoDeAlteracao).replace('"End_x"', '"End"'))
            .setHeader(requisicaoDeAlteracao.obterCabecalhos())
            .send();

        System.debug('response na AlterarReservaOmnibeesCallout.executar '+resStatus+' >>> ' + response.getBody());

        this.log.add(builder.getHttpRequest(), response, LogTipo.INTEGRACAO_OMNIBEES);

        return (SendHotelResModifyResponse) JSON.deserialize(response.getBody(), SendHotelResModifyResponse.class);
    }    

    public void salvarLog()
    {
        this.log.salvar();
    } 

    public class Entrada
    {
        public Integer codigoDoHotel                            {get; set;}
        public String numeroDaReserva                           {get; set;}
        public String transactionIdentifier                     {get; set;}
        public String numeroDoQuarto                            {get; set;}
        public Date dataCancelamentoGratis                      {get; set;}
        public Boolean isCommit                                 {get; set;}
        public List<HospedesNomeadosOmnibees> hospedesNomeados  {get; set;}
        public List<OmnibeesData.RoomRate> quartosTarifados     {get; set;}
        public OmnibeesData.GuestCountsType guestCountsType     {get; set;}
        public Decimal valorTotalReservaAposTaxas               {get; set;}

        public Entrada()
        {
            this.isCommit = false;
        }
    }

    public class SendHotelResModifyRequestConverter
    {
        public SendHotelResModifyRequest converterDa(Entrada entrada)
        {
            SendHotelResModifyRequest modifyRequest = new SendHotelResModifyRequest();
            OmnibeesData.HotelResModifiesType hotelResModifiesType = new OmnibeesData.HotelResModifiesType();

            OmnibeesData.UniqueID uniqueId = new OmnibeesData.UniqueID();
            uniqueId.setID(entrada.numeroDaReserva);
            uniqueId.setType(OmnibeesData.TYPE_RESERVATION);

            OmnibeesData.HotelResModify hotelResModify = new OmnibeesData.HotelResModify();
            hotelResModify.setUniqueID(uniqueID);

            if(!entrada.isCommit)
            {
                //Hospedes - ResGuests
                OmnibeesData.ResGuestsType resGuestsType = new OmnibeesData.ResGuestsType();
                resGuestsType.setResGuests(criarResGuests(entrada.hospedesNomeados));

                //Quartos - roomStay
                OmnibeesData.RoomStaysType roomStaysType = new OmnibeesData.RoomStaysType();
                roomStaysType.MoreIndicator = false;
                OmnibeesData.RoomStay roomStay = new OmnibeesData.RoomStay();
                roomStay.setIndexNumber(entrada.numeroDaReserva + '/' + entrada.numeroDoQuarto);
                roomStay.setGuestCountsType(criarGuestCountsType(entrada.hospedesNomeados));
                roomStay.setRoomRates(entrada.quartosTarifados);
                roomStay.RPH = 0;
                roomStay.setBasicPropertyInfo(criarBasicPropertyInfo(entrada.codigoDoHotel));

                roomStaysType.setRoomStays(new List<OmnibeesData.RoomStay>{roomStay});

                hotelResModify.setRoomStaysType(roomStaysType);
                hotelResModify.setResGuestsType(resGuestsType);
            }

            hotelResModifiesType.setHotelResModifiesType(new List<OmnibeesData.HotelResModify> {hotelResModify});
            
            modifyRequest.TransactionIdentifier = entrada.transactionIdentifier;
            modifyRequest.RetransmissionIndicator = false;

            modifyRequest.HotelResModifiesType = hotelResModifiesType;
            return modifyRequest;
        }

        private OmnibeesData.ProfileInfo criarProfileInfo(String givenName)
        {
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
    
        private OmnibeesData.Profiles criarProfiles(String profileGivenName)
        {
            OmnibeesData.Profiles profiles = new OmnibeesData.Profiles();
    
            profiles.setProfileInfos(new List<OmnibeesData.ProfileInfo> {
                criarProfileInfo(profileGivenName)
            });
    
            return profiles;
        }
    
        private List<OmnibeesData.ResGuest> criarResGuests(List<HospedesNomeadosOmnibees> hospedesNomeados)
        {
            List<OmnibeesData.ResGuest> resGuests = new List<OmnibeesData.ResGuest>();
    
            Integer resGuestRPH = 1;
    
            for (HospedesNomeadosOmnibees hospedesNomeadosDoQuarto : hospedesNomeados) 
            {
                for (AdultoNomeadoOmnibees adultoNomeado : hospedesNomeadosDoQuarto.obterAdultos()) 
                {
                    OmnibeesData.ResGuest resGuest = new OmnibeesData.ResGuest();
    
                    resGuest.setResGuestRPH(resGuestRPH++);
                    resGuest.setAgeQualifyingCode(OmnibeesData.AGE_QUALIFY_CODE_ADULT);
    
                    resGuest.setPrimaryIndicator(adultoNomeado.obterPrincipal());
                    resGuest.setProfiles(criarProfiles(adultoNomeado.obterNome()));
                    
                    resGuests.add(resGuest);
                }
    
                for (CriancaNomeadaOmnibees criancaNomeada : hospedesNomeadosDoQuarto.obterCriancas()) 
                {
                    OmnibeesData.ResGuest resGuest = new OmnibeesData.ResGuest();
    
                    resGuest.setPrimaryIndicator(false);
                    resGuest.setResGuestRPH(resGuestRPH++);
                    resGuest.setAgeQualifyingCode(OmnibeesData.AGE_QUALIFY_CODE_CHILD);
                    
                    resGuest.setAge(criancaNomeada.obterIdade());
                    resGuest.setProfiles(criarProfiles(criancaNomeada.obterNome()));
    
                    resGuests.add(resGuest);
                }
            }
    
            return resGuests;
        }
        private OmnibeesData.GuestCountsType criarGuestCountsType(List<HospedesNomeadosOmnibees> hospedesNomeados)
        {
            OmnibeesData.GuestCountsType guestCountsType = new OmnibeesData.GuestCountsType();
    
            guestCountsType.setGuestCounts(criarGuestCounts(hospedesNomeados));
    
            return guestCountsType;
        }    
    
        private List<OmnibeesData.GuestCount> criarGuestCounts(List<HospedesNomeadosOmnibees> hospedesNomeados)
        {
            Integer resGuestRPH = 1;
    
            Map<String, OmnibeesData.GuestCount> mapGuestCount = new Map<String, OmnibeesData.GuestCount>();
            for (HospedesNomeadosOmnibees hospedesNomeadosDoQuarto : hospedesNomeados) 
            {
                for (AdultoNomeadoOmnibees adultoNomeado : hospedesNomeadosDoQuarto.obterAdultos()) 
                {
                    OmnibeesData.GuestCount guestCountAdults = new OmnibeesData.GuestCount();
                    List<Integer> lstResGuestRPH = new List<Integer>();
                    guestCountAdults.setCount(1);

                    if(mapGuestCount.containsKey('Adulto'))
                    {
                        guestCountAdults = mapGuestCount.get('Adulto');
                        lstResGuestRPH = guestCountAdults.ResGuestRPH;
                        guestCountAdults.setCount(guestCountAdults.Count + 1);
                    }
                    lstResGuestRPH.add(resGuestRPH++);
                    guestCountAdults.setAgeQualifyCode(OmnibeesData.AGE_QUALIFY_CODE_ADULT);
                    guestCountAdults.setResGuestRPH(lstResGuestRPH);
                    mapGuestCount.put('Adulto', guestCountAdults);
                }
    
                for (CriancaNomeadaOmnibees criancaNomeada : hospedesNomeadosDoQuarto.obterCriancas()) 
                {
                    String keyMap = 'Crianca_'+ String.valueOf(criancaNomeada.obterIdade());
                    OmnibeesData.GuestCount guestCountChilds = new OmnibeesData.GuestCount();
                    List<Integer> lstResGuestRPH = new List<Integer>();
                    guestCountChilds.setCount(1);

                    if(mapGuestCount.containsKey(keyMap))
                    {
                        guestCountChilds = mapGuestCount.get(keyMap);
                        lstResGuestRPH = guestCountChilds.ResGuestRPH;
                        guestCountChilds.setCount(guestCountChilds.Count + 1);
                    }
                    lstResGuestRPH.add(resGuestRPH++);
                    guestCountChilds.setAgeQualifyCode(OmnibeesData.AGE_QUALIFY_CODE_CHILD);
                    guestCountChilds.setResGuestRPH(lstResGuestRPH);
                    guestCountChilds.setAge(criancaNomeada.obterIdade());

                    mapGuestCount.put(keyMap, guestCountChilds);
                }
            }
   
            return mapGuestCount.values();
        }
        private OmnibeesData.BasicPropertyInfo criarBasicPropertyInfo(Integer codigoDoHotel)
        {
            OmnibeesData.BasicPropertyInfo basicPropertyInfo = new OmnibeesData.BasicPropertyInfo();
            OmnibeesData.HotelRef hotelRef = new OmnibeesData.HotelRef();

            hotelRef.setHotelCode(codigoDoHotel);
            basicPropertyInfo.setHotelRef(hotelRef);

            return basicPropertyInfo;
        }              
    }    

    public class SendHotelResModifyRequest extends RequisicaoOmnibees
    {
        public OmnibeesData.HotelResModifiesType HotelResModifiesType;
        public String ResStatus;
        public String TransactionIdentifier;
        public Boolean RetransmissionIndicator;
    }

    public class SendHotelResModifyResponse implements AlterarReservaOmnibeesUseCase.IAlterarReservaOmnibeesResponse
    {
        public OmnibeesData.HotelResModifiesType HotelResModifiesType {get; set;}
        public OmnibeesData.Success Success {get; set;}
        public OmnibeesData.WarningsType WarningsType {get; set;}
        public String ResResponseType {get; set;}
        public ErrorType ErrorsType {get; set;}

        public Decimal obterValorAposTaxas()
        {
            return this.HotelResModifiesType.getAmountAfterTax();
        }

        public Decimal obterValorTotalReservaAposTaxas()
        {
            return this.HotelResModifiesType?.getTotalAmountAfterTax();
        }

        public OmnibeesData.RatePlan obterRatePlan()
        {
            return this.HotelResModifiesType.HotelResModifies[0].RoomStaysType.RoomStays[0].RatePlans[0];
        }

        public List<OmnibeesData.RatePlan> obterTodosRatePlans()
        {
            return this.HotelResModifiesType.HotelResModifies[0].RoomStaysType.RoomStays[0].RatePlans;
        }   

        public Boolean alteracaoConcluidaComSucesso(Boolean finalStep)
        {
            /********************************************************************************/
            /*   US 2432218 - Omnibees - Alteração de reservas - Daniel Fehnle 09/09/2022   */
            /* Validações necessárias quando o ResStatus for igual a "Initiate" ou "Commit" */
            /********************************************************************************/
            Boolean alteracaoComSucesso = false;
            if((finalStep && (this.ResResponseType == 'Committed' || this.ResResponseType == 'Ignored') ) || (!finalStep && this.ResResponseType == 'Pending'))
            {
                alteracaoComSucesso = true;
            }           
            /********************************************************************************/
            /* Fim US 2432218 - Omnibees - Alteração de reservas - Daniel Fehnle 09/09/2022 */
            /********************************************************************************/

            if(this.Success != null && this.WarningsType == null && this.ErrorsType == null && alteracaoComSucesso)
            {
                return true;
            }

            return false;
        }
    }

    private class ErrorType 
    {
        public List<Errors> Errors {get;set;}
    }

    private class Errors 
    {
        public Integer Code;
        public String Language;
        public String ShortText;
    }
}