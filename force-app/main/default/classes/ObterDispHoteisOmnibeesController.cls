public without sharing class ObterDispHoteisOmnibeesController {

    @TestVisible
    private static final String CONTRATO_INATIVO_OU_CANCELADO = 'Não foi possível dar andamento em sua consulta, pois o seu contrato se encontra Inativo ou Cancelado.';
    private static final String ERRO_INESPERADO_MSG = 'Ocorreu um erro inesperado.';

    @AuraEnabled
    public static DisponibilidadeDeHoteisDTO executar (Requisicao requisicao, String idCaso) {
        try {
            DisponibilidadeHoteisMapper mapeador = new DisponibilidadeHoteisMapper();
            requisicao.temPlanoDuplo = false;

            Id contaId = obterIdDaConta(idCaso);

            if (contaId != null) {
                Contrato_Pai__c contratoPai = new ContratoPaiRepository().obterPor(contaId);
                if(contratoPai == null) {
                    return mapeador.definirErro(CONTRATO_INATIVO_OU_CANCELADO);
                }
                
                List<SBQQ__Subscription__c> listaAssinaturasAtivas = new SubscriptionRepository().obterPorAccountId(contaId);
                for(SBQQ__Subscription__c assinatura: listaAssinaturasAtivas) {
                    if(assinatura.SBQQ__ProductName__c.containsIgnoreCase('Duplo')) {
                        requisicao.temPlanoDuplo = true;
                        break;
                    }
                }
            }

            ObterDisponiblidadeHoteisOmnibeesUseCase.Resposta respostaDaUseCase = new ObterDisponiblidadeHoteisOmnibeesUseCase ( 
                new DisponibilidadeHoteisOmnibeesCallout(),
                new AdministracaoHotelariaRepository()).executar(requisicao);

            return mapeador.mapear(respostaDaUseCase);

        } catch (Exception ex) {
            new Log().excecao(ex);
            return new DisponibilidadeHoteisMapper().definirErro(ERRO_INESPERADO_MSG);
        }
    }

    private static Id obterIdDaConta(String idCaso) {
        if(estaNaComunidade(idCaso)){
            return new UserRepository().obterUsuarioLogado().AccountId;
        }
        return new CaseRepository().obterPorId(idCaso).AccountId;
    }
    
    private static Boolean estaNaComunidade(String idCaso) {return String.isBlank(idCaso);}

    public class Requisicao implements ObterDisponiblidadeHoteisOmnibeesUseCase.IRequisicao {

        @AuraEnabled public Boolean isModify {get; set;}
        @AuraEnabled public Boolean temPlanoDuplo {get; set;}
        @AuraEnabled public Integer codigoDaCidade {get; set;}
        @AuraEnabled public Integer codigoDoHotel {get; set;}
        @AuraEnabled public String dataDeCheckIn {get; set;}
        @AuraEnabled public String dataDeCheckOut {get; set;}
        @AuraEnabled public List<Quarto> quartos {get; set;}
        @AuraEnabled public String numeroDaReserva {get; set;}
        @AuraEnabled public String numeroDoQuarto {get; set;}

        @AuraEnabled public Integer numeroDaPagina {get; set;}
        @AuraEnabled public String identificadorDaResposta {get; set;}
        @AuraEnabled public List<AmenidadeDoHotel> amenidadesDosHoteis {get; set;}
        @AuraEnabled public List<AmenidadeDoQuarto> amenidadesDosQuartos {get; set;}
        @AuraEnabled public List<Integer> regimesDeAlimentacao {get; set;}

        public Integer getCodigoDaCidade() {
            return this.codigoDaCidade;
        }

        public Integer getCodigoDoHotel() {
            return this.codigoDoHotel;
        }

        public Date getDataDeCheckIn() {
            if (String.isBlank(this.dataDeCheckIn)) {
                return null;
            }
            return Date.valueOf(this.dataDeCheckIn);
        }

        public Date getDataDeCheckOut() {
            if (String.isBlank(this.dataDeCheckOut)) {
                return null;
            }
            return Date.valueOf(this.dataDeCheckOut);
        }

        public List<Quarto> getQuartos() {
            return this.quartos;
        }
        
        public Boolean getTemPlanoDuplo() {
            return this.temPlanoDuplo;
        }

        public Boolean getIsModify() {
            return this.isModify;
        }

        public String getNumeroDaReserva() {
            return this.numeroDaReserva;
        }

        public String getNumeroDoQuarto() {
            return this.numeroDoQuarto;
        }

        public Integer getNumeroDaPagina() {
            return this.numeroDaPagina;
        }

        public String getIdentificadorDaResposta() {
            return this.identificadorDaResposta;
        }

        public List<AmenidadeDoHotel> getAmenidadesDoHotel() {
            return this.amenidadesDosHoteis;
        }

        public List<AmenidadeDoQuarto> getAmenidadesDosQuartos() {
            return this.amenidadesDosQuartos;
        }

        public List<Integer> getRegimesDeAlimentacao() {
            return this.regimesDeAlimentacao;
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

    public class AmenidadeDoHotel implements ObterDisponiblidadeHoteisOmnibeesUseCase.IAmenidadeDoHotel {
        @AuraEnabled 
        public String codigo {get; set;}
        @AuraEnabled 
        public String amenidade {get; private set;} //na requisição só é necessário enviar o código

        public String obterCodigo() {
            return this.codigo;
        }

        public String obterAmenidade() {
            return this.amenidade;
        }
    }

    public class AmenidadeDoQuarto implements ObterDisponiblidadeHoteisOmnibeesUseCase.IAmenidadeDoQuarto {
        @AuraEnabled 
        public String codigo {get; set;}
        @AuraEnabled 
        public String amenidade {get; private set;} //na requisição só é necessário enviar o código

        public String obterCodigo() {
            return this.codigo;
        }

        public String obterAmenidade() {
            return this.amenidade;
        }
    }

    private class DisponibilidadeHoteisMapper {

        Integer qtdDias;
        Decimal fatorCambio;
        List<Product2> produtos;

        public DisponibilidadeDeHoteisDTO mapear (ObterDisponiblidadeHoteisOmnibeesUseCase.Resposta resposta) {
            AdministracaoHotelariaRepository hotelRepo = new AdministracaoHotelariaRepository();
            List<String> idsHotel = new List<String>();
            idsHotel = mapearIdsHoteis(resposta);
            Map<String,Administracao_Hotelaria__c> hotelMap = preencherMapaDeHoteisPorId(idsHotel);

            DisponibilidadeDeHoteisDTO disponibilidadeDTO = new DisponibilidadeDeHoteisDTO();
            
            disponibilidadeDTO.informacoesDePaginacao = mapearInformacoesDePaginacao(resposta.informacoesDePaginacao);
            
            disponibilidadeDTO.amenidadesDosHoteis = mapearAmenidadesDoHotel(resposta.amenidadesDosHoteis);
            disponibilidadeDTO.amenidadesDosQuartos = mapearAmenidadesDosQuartos(resposta.amenidadesDosQuartos);
            
            if(resposta.detalhesDosHoteis.isEmpty()) {
                return disponibilidadeDTO;
            }

            this.produtos = obterProdutosParaDeterminarClassificacao();
            
            for(ObterDisponiblidadeHoteisOmnibeesUseCase.DetalhesDoHotel detalhesDoHotel : resposta.detalhesDosHoteis) {
                HotelDTO hotelDTO = new HotelDTO();
                Integer numeroHoteis = disponibilidadeDTO.informacoesDePaginacao.quantidadeTotalDeEstadiaEmQuartos;

                if(hotelMap.get(String.valueOf(detalhesDoHotel.obterHotelCode())) == null || detalhesDoHotel.obterHotelBloqueado()){
                    numeroHoteis = numeroHoteis-1;
                    disponibilidadeDTO.informacoesDePaginacao.quantidadeTotalDeEstadiaEmQuartos = numeroHoteis;
                    if(hotelMap.get(String.valueOf(detalhesDoHotel.obterHotelCode())) == null) continue;
                }

                this.qtdDias = detalhesDoHotel.obterQuantidadeDeDias();
                this.fatorCambio = detalhesDoHotel.obterFatorCambio();

                hotelDTO.hotelBloqueado = detalhesDoHotel.obterHotelBloqueado();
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
                hotelDTO.amenidadesHotel = detalhesDoHotel.obterAmenidadesDoHotel();
                hotelDTO.rating = detalhesDoHotel.obterRating();
                hotelDTO.totalQuartosDisponiveis = 0;

                List<RoomTypeDTO> roomTypes = new List<RoomTypeDTO>();
                for(ObterDisponiblidadeHoteisOmnibeesUseCase.IRoomType rommTypeInterface : detalhesDoHotel.obterRoomTypes()) {
                    RoomTypeDTO roomType = new RoomTypeDTO();
                    roomType.Description = rommTypeInterface.obterRoomDescription().obterDescription();
                    roomType.MaxOccupancy = rommTypeInterface.obterMaxOccupancy();
                    roomType.RoomID = rommTypeInterface.obterRoomID();
                    roomType.RoomName = rommTypeInterface.obterRoomName();
                    roomType.NumberOfUnits = rommTypeInterface.obterNumberOfUnits();
                    roomTypes.add(roomType);

                    hotelDTO.totalQuartosDisponiveis += roomType.NumberOfUnits;
                }
                hotelDTO.roomTypes = roomTypes;

                List<RoomRateDTO> roomRates = new List<RoomRateDTO>();
                for(ObterDisponiblidadeHoteisOmnibeesUseCase.IRoomRate roomRateInterface : detalhesDoHotel.obterRoomRates()) {
                    RoomRateDTO roomRate = new RoomRateDTO();
                    roomRate.RoomID = roomRateInterface.obterRoomId();
                    roomRate.RatePlanID = roomRateInterface.obterRatePlanId();
                    roomRate.TotalAfterTax = roomRateInterface.getTotalAfterTax()  * detalhesDoHotel.obterFatorCambio();
                    roomRate.Adults = roomRateInterface.obterNumeroAdultos();
                    roomRate.Childs = roomRateInterface.obterNumeroCriancas();
                    roomRate.amountIncludingMarkup = roomRateInterface.getAmountIncludingMarkup();
                    roomRate.amountIsPackage = roomRateInterface.getAmountIsPackage();
                    roomRate.RoomStayCandidateRPH = roomRateInterface.obterRoomStayCandidateRPH();
                    roomRate.EffectiveDate = roomRateInterface.getEffectiveDate();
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
                    ratePlan.extrasIncluidos = ratePlanInterface.obterExtrasIncluidos();

                    List<CancelPenaltiesDTO> cancelPenaltiesList = new List<CancelPenaltiesDTO>();
                    for(ObterDisponiblidadeHoteisOmnibeesUseCase.ICancelPenalties politicaCancelamento : ratePlanInterface.obterPoliticasDeCancelamento()) {
                        CancelPenaltiesDTO cancelPenalties = new CancelPenaltiesDTO();
                        cancelPenalties.descricao = politicaCancelamento.obterDescription();
                        cancelPenalties.naoReembolsavel = politicaCancelamento.isNonRefundable();

                        // data de cancelamento gratis
                        Date dataCancelamentoGratis;
                        Date menorDataCancelamento;

                        if (politicaCancelamento.isNonRefundable()) {
                            dataCancelamentoGratis = Date.today().addDays(-1);
                        } else {
                            menorDataCancelamento = obterMenorDataCancelamento(hotelDTO?.roomRates[0]?.EffectiveDate.dateGmt(), politicaCancelamento.obterDeadline());
                        }
        
                        if (dataCancelamentoGratis == null || dataCancelamentoGratis > menorDataCancelamento) {
                            dataCancelamentoGratis = menorDataCancelamento;
                        }
                        cancelPenalties.dataCancelamentoGratis = dataCancelamentoGratis;
                        cancelPenaltiesList.add(cancelPenalties);
                    }
                    ratePlan.CancelPenalties = cancelPenaltiesList;
                    ratePlans.add(ratePlan);
                }
                hotelDTO.ratePlans = ratePlans;

                hotelDTO.quartos = mapearRoomTypes(hotelDTO.roomTypes,hotelDTO.roomRates,hotelDTO.ratePlans);

                hotelDTO.latitude = detalhesDoHotel.obterLatitudeDoHotel();
                hotelDTO.longitude = detalhesDoHotel.obterLongitudeDoHotel();

                disponibilidadeDTO.hoteis.add(hotelDTO);
            }

            return disponibilidadeDTO;
        }

        private Date obterMenorDataCancelamento(Date dataDeCheckIn, ObterDisponiblidadeHoteisOmnibeesUseCase.IDeadLine deadLine) {
            Date menorDataCancelamento;
            
            if (deadLine.possuiDataLimiteCancelamento() && deadLine.possuiLimiteDiasParaCancelamentoAntesCheckin()) {
                menorDataCancelamento = calcularMenorDataParaCancelamento(dataDeCheckIn, deadLine);
            } else if (deadLine.possuiDataLimiteCancelamento() && !deadLine.possuiLimiteDiasParaCancelamentoAntesCheckin()) {
                menorDataCancelamento = deadLine.dataLimiteCancelamento();
            } else if (!deadLine.possuiDataLimiteCancelamento() && deadLine.possuiLimiteDiasParaCancelamentoAntesCheckin()) {
                menorDataCancelamento = dataDeCheckIn.addDays(-(deadLine.limiteDiasParaCancelamentoAntesCheckin()));
            } else if (!deadLine.possuiDataLimiteCancelamento() && !deadLine.possuiLimiteDiasParaCancelamentoAntesCheckin()) {
                menorDataCancelamento = dataDeCheckIn.addDays(-1);
            }
            
            if (menorDataCancelamento == dataDeCheckIn) {
                menorDataCancelamento = dataDeCheckIn.addDays(-1);
            }
            
            return menorDataCancelamento;
        }

        private Date calcularMenorDataParaCancelamento(Date dataDeCheckIn, ObterDisponiblidadeHoteisOmnibeesUseCase.IDeadLine deadLine) {
            Date menorDataCancelamento;
            
            Date dataLimiteCancelamento = deadLine.dataLimiteCancelamento();
                        
            Integer quantidadeDias = deadLine.limiteDiasParaCancelamentoAntesCheckin();
            Date dataLimiteCancelamentoAntesCheckin = dataDeCheckIn.addDays(-(quantidadeDias));
            
            if (Date.today().daysBetween(dataLimiteCancelamento) < Date.today().daysBetween(dataLimiteCancelamentoAntesCheckin)) {
                menorDataCancelamento = dataLimiteCancelamento;
            } else {
                menorDataCancelamento = dataLimiteCancelamentoAntesCheckin;
            }
            return menorDataCancelamento;
        }

        private List<Product2> obterProdutosParaDeterminarClassificacao() {
            return new ProductRepository().obterTodosProdutosValidos();
        }

        private List<RoomTypeDTO> mapearRoomTypes(
            List<RoomTypeDTO> roomTypes,
            List<RoomRateDTO> roomRates,
            List<RatePlanDTO> ratePlans
        ){
            Map<Integer,RoomTypeDTO> roomTypeMap = new Map<Integer, RoomTypeDTO>();

            for(RoomTypeDTO roomType : roomTypes){
                RoomTypeDTO tipoQuarto = new RoomTypeDTO();
                tipoQuarto.roomRates = new List<RoomRateDTO>();
                tipoQuarto.MaxOccupancy = roomType.MaxOccupancy;
                tipoQuarto.NumberOfUnits = roomType.NumberOfUnits;
                tipoQuarto.RoomName = roomType.RoomName;
                tipoQuarto.RoomID = roomType.RoomID;
                tipoQuarto.Description = roomType.Description;
                if(!roomTypeMap.containsKey(tipoQuarto.roomID)){
                    roomTypeMap.put(tipoQuarto.roomID, tipoQuarto);
                }
            }

            Integer index = 0;
            for(RoomRateDTO roomRate : roomRates){
                List<Integer> adultoList = new List<Integer>();
                List<Integer> criancaList = new List<Integer>();
                if(roomTypeMap.containsKey(roomRate.RoomID)){
                    RoomRateDTO taxaQuarto = new RoomRateDTO();
                    taxaQuarto.RatePlanID = roomRate.RatePlanID;

                    // procura a classificação do quarto de acordo com os ranges dos valores de produtos Montreal
                    for (Integer i = 0; i < this.produtos.size(); i++) {
                        Decimal valorMinimoDiario = (roomRate.TotalAfterTax / this.qtdDias).setScale(2);
                        Decimal valorMinProduto = produtos[i].Valor_Minimo__c;
                        Decimal valorMaxProduto = produtos[i].Valor_Maximo__c;
                        String planoEnquadrado = produtos[i].Name;

                        if (valorMinimoDiario >= valorMinProduto && valorMinimoDiario <= valorMaxProduto ||
                            (valorMinimoDiario < valorMinProduto && i == 0)) {
                            taxaQuarto.classificacao = planoEnquadrado;
                            break;
                        }
                    }
                    taxaQuarto.classificacao = taxaQuarto.classificacao ?? 'FLEX';

                    taxaQuarto.Adults = roomRate.Adults;
                    for(Integer i = 0; i<roomRate.Adults; i++) {
                        adultoList.add(i);
                    }
                    taxaQuarto.listaDeAdultos = adultoList;
                    taxaQuarto.Childs = roomRate.Childs;
                    if(temCrianca(roomRate.Childs)) {
                        for(Integer j = 0; j<roomRate.Childs; j++) {
                            criancaList.add(j);
                        }
                        taxaQuarto.temCrianca = true;
                    }else {
                        taxaQuarto.temCrianca = false;
                    }
                    taxaQuarto.listaDeCriancas = criancaList;
                    taxaQuarto.RoomStayCandidateRPH = roomRate.RoomStayCandidateRPH;
                    taxaQuarto.NumeroQuarto = taxaQuarto.RoomStayCandidateRPH+1;
                    taxaQuarto.amountIncludingMarkup = roomRate.amountIncludingMarkup;
                    taxaQuarto.amountIsPackage = roomRate.amountIsPackage;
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
                                cancelPenalties.dataCancelamentoGratis = politicaCancelamento.dataCancelamentoGratis;
                                cancelPenaltiesList.add(cancelPenalties);
                            }
                            taxaQuarto.ratePlan.CancelPenalties = cancelPenaltiesList;
                            taxaQuarto.ratePlan.regimeAlimentacao = rp.regimeAlimentacao;
                            taxaQuarto.ratePlan.extrasIncluidos = rp.extrasIncluidos;
                            roomTypeMap.get(roomRate.RoomID).roomRates.add(taxaQuarto);
                        }
                    }
                }
            }

            /**
             * feat #8519 - Considerar tarifa mais barata de acordo com a igualdade entre as politicas. 
             * Autor: Leonardo Barão
             * Data: 10/10/2024
             */            
            for (Integer roomId : roomTypeMap.keySet()) {
                RoomTypeDTO itemDto = roomTypeMap.get(roomId);
                Map<String, List<RoomRateDTO>> mapTarifas = new Map<String, List<RoomRateDTO>>(); 

                List<RoomRateDTO> roomRatesFilter = new List<RoomRateDTO>();

                for (RoomRateDTO rrDto : itemDto.roomRates) {
                    String chave = roomId.toString() + '_' + rrDto.NumeroQuarto.toString();

                    if (!mapTarifas.containsKey(chave)) {
                        mapTarifas.put(chave, new List<RoomRateDTO> { rrDto });
                    } else {
                        List<RoomRateDTO> roomRatesAtribuidos = mapTarifas.get(chave);
                        Integer indiceParaRemover = -1;
                        RoomRateDTO roomRateIgual;

                        for (Integer i = 0; i < roomRatesAtribuidos.size(); i++) {
                            RoomRateDTO rrDtoSub = roomRatesAtribuidos[i];

                            if (rrDto.Adults == rrDtoSub.Adults &&
                                rrDto.Childs == rrDtoSub.Childs &&
                                rrDto.ratePlan?.regimeAlimentacao == rrDtoSub.ratePlan?.regimeAlimentacao &&
                                rrDto.ratePlan?.extrasIncluidos == rrDtoSub.ratePlan?.extrasIncluidos &&
                                rrDto.ratePlan?.CancelPenalties[0].dataCancelamentoGratis == rrDtoSub.ratePlan?.CancelPenalties[0].dataCancelamentoGratis &&
                                rrDto.ratePlan?.CancelPenalties[0].naoReembolsavel == rrDtoSub.ratePlan?.CancelPenalties[0].naoReembolsavel
                            ) {
                                indiceParaRemover = i;
                                roomRateIgual = rrDtoSub;
                                break;
                            }
                        }

                        if (roomRateIgual == null) {
                            roomRatesAtribuidos.add(rrDto);
                        } else if (roomRateIgual.TotalAfterTax > rrDto.TotalAfterTax) {
                            roomRatesAtribuidos.remove(indiceParaRemover);
                            roomRatesAtribuidos.add(rrDto);
                        }

                        roomRatesAtribuidos.sort();
                        mapTarifas.put(chave, roomRatesAtribuidos);
                    }
                }

                for (String chave : mapTarifas.keySet()) {
                    roomRatesFilter.addAll(mapTarifas.get(chave));
                }

                itemDto.roomRates = roomRatesFilter;

                roomTypeMap.put(roomId, itemDto);
            }

            return roomTypeMap.values();
        }

        private Boolean temCrianca(Integer crianca) {
            return crianca>0;
        }

        private List<String> mapearIdsHoteis(ObterDisponiblidadeHoteisOmnibeesUseCase.Resposta resposta) {
            List<String> idsHotel = new List<String>();

            for(ObterDisponiblidadeHoteisOmnibeesUseCase.DetalhesDoHotel hotel : resposta.detalhesDosHoteis){
                idsHotel.add(String.valueOf(hotel.obterHotelCode()));
            }

            return idsHotel;
        }

        private Map<String,Administracao_Hotelaria__c> preencherMapaDeHoteisPorId(List<String> idsHotel) {
            AdministracaoHotelariaRepository hotelRepo = new AdministracaoHotelariaRepository();
            List<Administracao_Hotelaria__c> admHotel = hotelRepo.obterPorCodigosDosHoteisAtivos(idsHotel);
            Map<String,Administracao_Hotelaria__c> hotelMap = new Map<String,Administracao_Hotelaria__c>();

            for(Administracao_Hotelaria__c at : admHotel) {
                hotelMap.put(at.Id_do_hotel_Omnibees__c, at);
            }

            return hotelMap;
        }

        private InformacoesDePaginacao mapearInformacoesDePaginacao(ObterDisponiblidadeHoteisOmnibeesUseCase.InformacoesDePaginacao informacoesDePaginacaoUseCase) {
            InformacoesDePaginacao informacoesDePaginacao = new InformacoesDePaginacao();

            informacoesDePaginacao.identificadorDaResposta = informacoesDePaginacaoUseCase?.identificadorDaResposta;
            informacoesDePaginacao.quantidadeDeEstadiaEmQuartosNaPagina = informacoesDePaginacaoUseCase.quantidadeDeEstadiaEmQuartosNaPagina;
            informacoesDePaginacao.quantidadeTotalDeEstadiaEmQuartos = informacoesDePaginacaoUseCase?.quantidadeTotalDeEstadiaEmQuartos;
            informacoesDePaginacao.quantidadeTotalDePaginas = informacoesDePaginacaoUseCase?.quantidadeTotalDePaginas;

            return informacoesDePaginacao;
        }

        private List<AmenidadeDoHotelDTO> mapearAmenidadesDoHotel(List<ObterDisponiblidadeHoteisOmnibeesUseCase.AmenidadeDoHotel> amenidades) {
            List<AmenidadeDoHotelDTO> amenidadesDosHoteis = new List<AmenidadeDoHotelDTO>();

            for(ObterDisponiblidadeHoteisOmnibeesUseCase.AmenidadeDoHotel amenidade : amenidades) {
                AmenidadeDoHotelDTO amenidadeDoHotel = new AmenidadeDoHotelDTO();
                amenidadeDoHotel.amenidade = amenidade.amenidade;
                amenidadeDoHotel.codigo = amenidade.codigo;

                amenidadesDosHoteis.add(amenidadeDoHotel);
            }

            return amenidadesDosHoteis;
        }

        private List<AmenidadeDoQuartoDTO> mapearAmenidadesDosQuartos(List<ObterDisponiblidadeHoteisOmnibeesUseCase.AmenidadeDoQuarto> amenidades) {
            List<AmenidadeDoQuartoDTO> amenidadesDosQuartos = new List<AmenidadeDoQuartoDTO>();

            for(ObterDisponiblidadeHoteisOmnibeesUseCase.AmenidadeDoQuarto amenidade : amenidades) {
                AmenidadeDoQuartoDTO amenidadeDoQuarto = new AmenidadeDoQuartoDTO();
                amenidadeDoQuarto.amenidade = amenidade.amenidade;
                amenidadeDoQuarto.codigo = amenidade.codigo;

                amenidadesDosQuartos.add(amenidadeDoQuarto);
            }

            return amenidadesDosQuartos;
        }

        public DisponibilidadeDeHoteisDTO definirErro(String erro) {
            DisponibilidadeDeHoteisDTO disponibilidadeDTO = new DisponibilidadeDeHoteisDTO();
            disponibilidadeDTO.erro = erro;

            return disponibilidadeDTO;
        }
    }


    public class DisponibilidadeDeHoteisDTO {
        @AuraEnabled public List<HotelDTO> hoteis;
        @AuraEnabled public InformacoesDePaginacao informacoesDePaginacao;
        @AuraEnabled public List<AmenidadeDoHotelDTO> amenidadesDosHoteis;
        @AuraEnabled public List<AmenidadeDoQuartoDTO> amenidadesDosQuartos;
        @AuraEnabled public String erro;

        public DisponibilidadeDeHoteisDTO() {
            this.hoteis = new List<HotelDTO>();
        }
    }

    public class InformacoesDePaginacao {
        @AuraEnabled public Integer quantidadeTotalDePaginas;
        @AuraEnabled public Integer quantidadeTotalDeEstadiaEmQuartos;
        @AuraEnabled public Integer quantidadeDeEstadiaEmQuartosNaPagina;
        @AuraEnabled public String identificadorDaResposta;
    }

    public class AmenidadeDoHotelDTO {
        @AuraEnabled public String codigo;
        @AuraEnabled public String amenidade;
    }

    public class AmenidadeDoQuartoDTO {
        @AuraEnabled public String codigo;
        @AuraEnabled public String amenidade;
    }

    public class RoomTypeDTO {
        @AuraEnabled public Integer RoomID;
        @AuraEnabled public String RoomName;
        @AuraEnabled public Integer MaxOccupancy;
        @AuraEnabled public Integer NumberOfUnits;
        @AuraEnabled public String Description;
        @AuraEnabled public List<RoomRateDTO> roomRates;
    }

    public class RoomRateDTO implements Comparable {
        @AuraEnabled public Datetime EffectiveDate;
        @AuraEnabled public Datetime ExpireDate;
        @AuraEnabled public Decimal TotalAfterTax;
        @AuraEnabled public Integer RoomID;
        @AuraEnabled public Integer RatePlanID;
        @AuraEnabled public Integer Adults;
        @AuraEnabled public Integer Childs;
        @AuraEnabled public List<Integer> listaDeAdultos;
        @AuraEnabled public List<Integer> listaDeCriancas;
        @AuraEnabled public Boolean temCrianca;
        @AuraEnabled public RatePlanDTO ratePlan;
        @AuraEnabled public String classificacao;
        @AuraEnabled public Boolean amountIncludingMarkup;
        @AuraEnabled public Boolean amountIsPackage;
        @AuraEnabled public Decimal pontuacao;
        @AuraEnabled public Integer RoomStayCandidateRPH;
        @AuraEnabled public Integer NumeroQuarto;

        public Integer compareTo(Object compareTo) {
            RoomRateDTO compareToRoomRate = (RoomRateDTO) compareTo;

            if (this.TotalAfterTax == compareToRoomRate.TotalAfterTax) return 0;
            if (this.TotalAfterTax > compareToRoomRate.TotalAfterTax) return 1;
            return -1;
        }
    }

    public class RatePlanDTO {
        @AuraEnabled public Integer RatePlanId;
        @AuraEnabled public Boolean Almoco;
        @AuraEnabled public Boolean Janta;
        @AuraEnabled public String regimeAlimentacao;
        @AuraEnabled public Integer AlimentacaoCode;
        @AuraEnabled public List<CancelPenaltiesDTO> CancelPenalties;
        @AuraEnabled public String extrasIncluidos;
    }

    public class CancelPenaltiesDTO {
        @AuraEnabled public String descricao;
        @AuraEnabled public Boolean naoReembolsavel;
        @AuraEnabled public Date dataCancelamentoGratis;
    }

    public class HotelDTO {
        @AuraEnabled public Boolean hotelBloqueado;
        @AuraEnabled public List<Decimal> pontuacao; 
        @AuraEnabled public List<RoomTypeDTO> quartos;
        @AuraEnabled public List<RoomTypeDTO> roomTypes;
        @AuraEnabled public String urlDaImagemDoHotel;
        @AuraEnabled public String nomeDoHotel;
        @AuraEnabled public String enderecoDoHotel;
        @AuraEnabled public String cidadeDoHotel;
        @AuraEnabled public String estadoDoHotel;
        @AuraEnabled public String paisDoHotel;
        @AuraEnabled public String descricaoDoHotel;
        @AuraEnabled public List<String> classificacao;
        @AuraEnabled public List<Decimal> valoresTaxaDiaria;
        @AuraEnabled public List<Integer> roomID;
        @AuraEnabled public Integer hotelCode;
        @AuraEnabled public List<Integer> mealPlanCode;
        @AuraEnabled public String politaDeCancelento;
        @AuraEnabled public List<Integer> ratePlanIds;
        @AuraEnabled public List<RatePlanDTO> ratePlans;
        @AuraEnabled public List<RoomRateDTO> roomRates;
        @AuraEnabled public String latitude;
        @AuraEnabled public String longitude;
        @AuraEnabled public List<AdministracaoHotelariaWrapper.HotelAmenity> amenidadesHotel;
        @AuraEnabled public Integer rating;
        @AuraEnabled public Integer totalQuartosDisponiveis;
    }
}