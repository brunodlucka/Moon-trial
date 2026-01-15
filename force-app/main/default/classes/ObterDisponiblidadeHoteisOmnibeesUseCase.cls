public class ObterDisponiblidadeHoteisOmnibeesUseCase {
    private IDisponibilidadeHoteisOmnibeesCallOut obterDisponibilidaDeHoteisOmnibees;
    private AdministracaoHotelariaRepository admHotelariaRepo;
    private Integer quantidadeHoteisBloqueados = 0;

    public ObterDisponiblidadeHoteisOmnibeesUseCase(IDisponibilidadeHoteisOmnibeesCallOut obterDisponibilidaDeHoteisOmnibees, AdministracaoHotelariaRepository admHotelariaRepo) {
        this.obterDisponibilidaDeHoteisOmnibees = obterDisponibilidaDeHoteisOmnibees;
        this.admHotelariaRepo = admHotelariaRepo;
    }

    public Resposta executar(IRequisicao requisicao) {
        IDisponibilidadeHoteisOmnibeesResponse response = this.obterDisponibilidaDeHoteisOmnibees.obter(requisicao);
        this.obterDisponibilidaDeHoteisOmnibees.salvarLog();

        return montarResposta(response, requisicao);
    }

    private Resposta montarResposta(IDisponibilidadeHoteisOmnibeesResponse disponibilidadeResponse, IRequisicao requisicao) {
        Resposta resposta = new Resposta();
        List<IEstadiaEmQuarto> estadiaQuartos = disponibilidadeResponse.obterEstadiaEmQuartos();

        InformacoesDePaginacao informacoesDePaginacao = montarInformacoesDePaginacao(disponibilidadeResponse);
        resposta.informacoesDePaginacao = informacoesDePaginacao;

        List<IEstadiaEmQuarto> estadiaQuartosFiltrada = new FiltrosHoteisOmnibees(admHotelariaRepo.obterPaisesEmMapa()).aplicar(estadiaQuartos);

        resposta.amenidadesDosHoteis = montarAmenidadesDoHotel(disponibilidadeResponse.obterTodasAsAmenidadesDoHotel());
        resposta.amenidadesDosQuartos = montarAmenidadesDosQuartos(disponibilidadeResponse.obterTodasAsAmenidadesDosQuartosDoHotel());

        if(estadiaQuartosFiltrada.isEmpty()) {
            return resposta;
        }

        List<DetalhesDoHotel> detalhesDosHoteis = montarDetalhesDosHoteis(estadiaQuartosFiltrada, requisicao);

        if(this.quantidadeHoteisBloqueados > 0){
            resposta.informacoesDePaginacao.quantidadeTotalDeEstadiaEmQuartos = resposta.informacoesDePaginacao.quantidadeTotalDeEstadiaEmQuartos - this.quantidadeHoteisBloqueados;
        }

        new DefinirMensagensDePoliticaDeCancelamento(estadiaQuartosFiltrada, requisicao.getDataDeCheckIn()).iniciar();

        resposta.detalhesDosHoteis = detalhesDosHoteis;
        return resposta;
    }

    private List<DetalhesDoHotel> montarDetalhesDosHoteis(List<IEstadiaEmQuarto> estadiaEmQuartos, IRequisicao requisicao) {
        List<Administracao_Hotelaria__c> hoteis = obterHoteisPor(estadiaEmQuartos);

        if(hoteis.isEmpty()) {
            return new List<DetalhesDoHotel>();
        }

        Map<String, List<Product2>> mapProdutos = montarMapaDeProdutos();

        Integer qntDias = obterQuantidadeDeDias(requisicao.getDataDeCheckIn(), requisicao.getDataDeCheckOut());

        List<AdministracaoHotelariaWrapper> hoteisWrapper = encapsularHoteis(hoteis, requisicao);
        MapaDeHoteisPorCodigo hoteisPorCodigo = criarMapaDeHoteisPorCodigo(hoteisWrapper);
        List<DetalhesDoHotel> detalhesDosHoteis = new List<DetalhesDoHotel>();

        for (IEstadiaEmQuarto estadiaEmQuarto : estadiaEmQuartos) {
            AdministracaoHotelariaWrapper hotelWrapper = hoteisPorCodigo.obterPor(estadiaEmQuarto);
            if(hotelWrapper == null) continue;
            PlanoHotel plano = new PlanoHotel(requisicao.getTemPlanoDuplo(), mapProdutos, qntDias, 
                                              estadiaEmQuarto.obterAmountAfterTax(), estadiaEmQuarto.obterCurrencyCode());
            detalhesDosHoteis.add(new DetalhesDoHotel(hotelWrapper, estadiaEmQuarto, plano));
        }
        return detalhesDosHoteis;
    }

    private Map<String, List<Product2>> montarMapaDeProdutos() {
        List<Product2> listaProdutos = new ProductRepository().obterTodosProdutosValidos();
        Map<String, List<Product2>> mapProdutos = new Map<String, List<Product2>>();

        for(Product2 produto: listaProdutos)
        {
            String productCode = 'FAMILIA';
            if(produto.ProductCode.contains('DUPLO'))
            {
                productCode = 'DUPLO';
            }
            if(mapProdutos.containsKey(productCode))
            {
                mapProdutos.get(productCode).add(produto);
            }else
            {
                mapProdutos.put(productCode,new List<Product2>{produto});
            }
        }

        return mapProdutos;
    }

    private InformacoesDePaginacao montarInformacoesDePaginacao(IDisponibilidadeHoteisOmnibeesResponse disponibilidadeResponse) {
        InformacoesDePaginacao informacoesDePaginacao = new InformacoesDePaginacao();

        informacoesDePaginacao.identificadorDaResposta = disponibilidadeResponse.obterIdentificadorDaResposta();
        informacoesDePaginacao.quantidadeDeEstadiaEmQuartosNaPagina = disponibilidadeResponse.obterQuantidadeDeEstadiaEmQuartosNaPagina();
        informacoesDePaginacao.quantidadeTotalDeEstadiaEmQuartos = disponibilidadeResponse.obterQuantidadeTotalDeEstadiaEmQuartos();
        informacoesDePaginacao.quantidadeTotalDePaginas = disponibilidadeResponse.obterQuantidadeTotalDePaginas();

        return informacoesDePaginacao;
    }

    private List<AmenidadeDoHotel> montarAmenidadesDoHotel(List<IAmenidadeDoHotel> amenidadesInterface) {
        List<AmenidadeDoHotel> amenidadesDosHoteis = new List<AmenidadeDoHotel>();

        for(IAmenidadeDoHotel amenidadeInterface : amenidadesInterface) {
            AmenidadeDoHotel amenidadeDoHotel = new AmenidadeDoHotel();
            amenidadeDoHotel.codigo = amenidadeInterface.obterCodigo();
            amenidadeDoHotel.amenidade = amenidadeInterface.obterAmenidade();

            amenidadesDosHoteis.add(amenidadeDoHotel);
        }

        return amenidadesDosHoteis;
    }

    private List<AmenidadeDoQuarto> montarAmenidadesDosQuartos(List<IAmenidadeDoQuarto> amenidadesInterface) {
        List<AmenidadeDoQuarto> amenidadesDosQuartos = new List<AmenidadeDoQuarto>();

        for(IAmenidadeDoQuarto amenidadeInterface : amenidadesInterface) {
            AmenidadeDoQuarto amenidadeDoQuarto = new AmenidadeDoQuarto();
            amenidadeDoQuarto.codigo = amenidadeInterface.obterCodigo();
            amenidadeDoQuarto.amenidade = amenidadeInterface.obterAmenidade();

            amenidadesDosQuartos.add(amenidadeDoQuarto);
        }

        return amenidadesDosQuartos;
    }

    private List<AdministracaoHotelariaWrapper> encapsularHoteis(List<Administracao_Hotelaria__c> hoteis, IRequisicao requisicao) {
        List<AdministracaoHotelariaWrapper> hoteisWrapper = new List<AdministracaoHotelariaWrapper>();

        Boolean hotelUnico = (hoteis.size() == 1);
        Date checkIn       = requisicao.getDataDeCheckIn();
        Date checkOut      = requisicao.getDataDeCheckOut();

        for(Administracao_Hotelaria__c hotel : hoteis) {

            Boolean bloquearHotel = false;
            Boolean sairDoLoop = false;

            for (ItensHotelaria__c congelamento : hotel.Visitas_tecnicas__r) {

                Date dataInicio  = congelamento.DataDeInicio__c;
                Date dataFim     = congelamento.DataFim__c;

                Boolean existeConflito = (checkIn <= dataFim) && (checkOut >= dataInicio);

                if (existeConflito) {

                    if(!hotelUnico){
                        sairDoLoop = true;
                    }else {
                        bloquearHotel = true;
                    }
                }
            }

            if(sairDoLoop){
                this.quantidadeHoteisBloqueados = this.quantidadeHoteisBloqueados + 1;
                continue; 
            } 

            AdministracaoHotelariaWrapper hotelWrapper = new AdministracaoHotelariaWrapper(hotel, bloquearHotel);
            hoteisWrapper.add(hotelWrapper);
        }

        return hoteisWrapper;
    }

    private List<Administracao_Hotelaria__c> obterHoteisPor(List<IEstadiaEmQuarto> estadiaEmQuartos) {
        return this.admHotelariaRepo.obterPorCodigosDosHoteis(obterCodigosDosHoteisComoString(estadiaEmQuartos));
    }

    private MapaDeHoteisPorCodigo criarMapaDeHoteisPorCodigo(List<AdministracaoHotelariaWrapper> hoteisWrapper) {
        MapaDeHoteisPorCodigo hoteisPorCodigo = new MapaDeHoteisPorCodigo();

        for(AdministracaoHotelariaWrapper hotel : hoteisWrapper) {
            hoteisPorCodigo.inserir(hotel);
        }

        return hoteisPorCodigo;
    }

    private List<String> obterCodigosDosHoteisComoString(List<IEstadiaEmQuarto> estadiaEmQuartos) {
        List<String> codigosDosHoteis = new List<String>();

        for (IEstadiaEmQuarto estadiaEmQuarto : estadiaEmQuartos) {
            String codigoDoHotel = String.valueOf(estadiaEmQuarto.obterCodigoDoHotel());
            codigosDosHoteis.add(codigoDoHotel);
        }

        return codigosDosHoteis;
    }

    public interface IDisponibilidadeHoteisOmnibeesCallOut {
        void salvarLog();
        IDisponibilidadeHoteisOmnibeesResponse obter(IRequisicao requisicao);
    }

    public interface IDisponibilidadeHoteisOmnibeesResponse {
        List<IEstadiaEmQuarto> obterEstadiaEmQuartos();

        // Informações de paginação
        Integer obterQuantidadeTotalDePaginas();
        Integer obterQuantidadeTotalDeEstadiaEmQuartos();
        Integer obterQuantidadeDeEstadiaEmQuartosNaPagina();
        String obterIdentificadorDaResposta();
        // Informações de paginação

        // Informações de amenidades
        List<IAmenidadeDoHotel> obterTodasAsAmenidadesDoHotel();
        List<IAmenidadeDoQuarto> obterTodasAsAmenidadesDosQuartosDoHotel();
        // Informações de amenidades
    }

    public interface IAmenidadeDoHotel {
        String obterCodigo();
        String obterAmenidade();
    }

    public interface IAmenidadeDoQuarto {
        String obterCodigo();
        String obterAmenidade();
    }

    public interface IEstadiaEmQuarto {
        Integer obterCodigoDoHotel();
        String obterUrlDaImagemDoHotel();
        String obterEnderecoDoHotel();
        Boolean aceitaVoucher();
        List<Decimal> obterAmountAfterTax();
        List<Integer> obterCurrencyCode();
        List<Integer> obterRoomID();
        List<Integer> obterRatePlanId();
        List<IRoomType> obterRoomTypes();
        List<IRoomRate> obterRoomRates();
        List<IRoomRate> obterRoomRatesComMenorTarifa();
        List<IRatePlan> obterRatePlans();
        String obterLatitudeDoHotel();
        String obterLongitudeDoHotel();
        Integer obterCodigoPais();
        Integer obterRating();
    }

    public interface IRoomType {
        Integer obterRoomID();
        Integer obterMaxOccupancy();
        Integer obterNumberOfUnits();
        String obterRoomName();
        IRoomDescription obterRoomDescription();
    }

    public interface IRoomDescription {
        String obterDescription();
    }

    public virtual interface IRoomRate {
        Integer obterRoomId();
        Integer obterRatePlanId();
        Integer obterCurrencyCode();
        Integer obterNumeroAdultos();
        Integer obterNumeroCriancas();
        Integer obterRoomStayCandidateRPH();
        Decimal getTotalAfterTax();
        Boolean aceitaPagamentoEmDolar();
        Boolean aceitaPagamentoEmEuro();
        Boolean aceitaPagamentoEmReal();
        Boolean getAmountIncludingMarkup();
        Boolean getAmountIsPackage();
        Datetime getEffectiveDate();
        Datetime getExpireDate();
    }

    public interface IRatePlan {
        Integer obterRatePlanId();
        List<ICancelPenalties> obterPoliticasDeCancelamento();
        String obterRegimeDeAlimentacao();
        Boolean almocoIncluso();
        Boolean jantaIncluso();
        Integer obterMealPlanCode();
        Datetime obterDataDeCheckIn();
        Boolean aceitaPagamentoEmDolar();
        Boolean aceitaPagamentoEmEuro();
        Boolean aceitaPagamentoEmReal();
        OmnibeesData.MealsIncluded obterMealsIncluded();
        String obterExtrasIncluidos();
    }

    public interface ICancelPenalties {
        String obterDescription();
        Boolean isNonRefundable();
        IDeadLine obterDeadline();
        IPenaltyDescription obterPenaltyDescription();
        void setNonRefundable(Boolean NonRefundable);
    }

    public interface IDeadLine {
        Date obterAbsoluteDeadline();
        Integer obterOffsetUnitMultiplier();
        void setAbsoluteDeadline(Date AbsoluteDeadline);
        void setOffsetUnitMultiplier(Integer OffsetUnitMultiplier);
        Date dataLimiteCancelamento();
        Integer limiteDiasParaCancelamentoAntesCheckin();
        Boolean possuiDataLimiteCancelamento();
        Boolean possuiLimiteDiasParaCancelamentoAntesCheckin();
    }

    public interface IPenaltyDescription{
        String obterDescription();
        void setDescription(String description); 
    }

    public interface IRatePlanInclusions {
        IRatePlanInclusionDescription obterRatePlanInclusionDescription();
    }

    public interface IRatePlanInclusionDescription {
        String obterDescription();
    }

    private class MapaDeHoteisPorCodigo {
        Map<String, AdministracaoHotelariaWrapper> hoteisPorCodigo;

        private MapaDeHoteisPorCodigo() {
            this.hoteisPorCodigo = new Map<String, AdministracaoHotelariaWrapper>();
        }

        private void inserir(AdministracaoHotelariaWrapper hotelWrapper) {
            this.hoteisPorCodigo.put(hotelWrapper.obterCodigoDoHotel(), hotelWrapper);
        }

        private AdministracaoHotelariaWrapper obterPor(IEstadiaEmQuarto estadiaEmQuarto) {
            return this.hoteisPorCodigo.get(String.valueOf(estadiaEmQuarto.obterCodigoDoHotel()));
        }
    }

    public class Resposta {
        public List<DetalhesDoHotel> detalhesDosHoteis;
        public InformacoesDePaginacao informacoesDePaginacao;
        public List<AmenidadeDoHotel> amenidadesDosHoteis;
        public List<AmenidadeDoQuarto> amenidadesDosQuartos;

        public Resposta() {
            this.detalhesDosHoteis = new List<DetalhesDoHotel>();
            this.amenidadesDosHoteis = new List<AmenidadeDoHotel>();
            this.amenidadesDosQuartos = new List<AmenidadeDoQuarto>();
        }
    }

    public class AmenidadeDoHotel {
        public String codigo;
        public String amenidade;
    }

    public class AmenidadeDoQuarto {
        public String codigo;
        public String amenidade;
    }

    public class InformacoesDePaginacao {
        public Integer quantidadeTotalDePaginas;
        public Integer quantidadeTotalDeEstadiaEmQuartos;
        public Integer quantidadeDeEstadiaEmQuartosNaPagina;
        public String identificadorDaResposta;
    }

    public class DetalhesDoHotel {
        private AdministracaoHotelariaWrapper admHotelaria;
        private IEstadiaEmQuarto estadiaEmQuarto;
        private PlanoHotel plano;

        public DetalhesDoHotel(AdministracaoHotelariaWrapper admHotelaria, IEstadiaEmQuarto estadiaEmQuarto, PlanoHotel plano) {
            this.admHotelaria = admHotelaria;
            this.estadiaEmQuarto = estadiaEmQuarto;
            this.plano = plano;
        }

        public Boolean obterHotelBloqueado() {
            return this.admHotelaria.obterHotelBloqueado();
        }

        public List<IRoomType> obterRoomTypes(){
            return this.estadiaEmQuarto.obterRoomTypes();
        }

        public List<IRoomRate> obterRoomRates(){
            return this.estadiaEmQuarto.obterRoomRates();
        }

        public List<IRatePlan> obterRatePlans(){
            return this.estadiaEmQuarto.obterRatePlans();
        }

        public String obterNomeDoHotel() {
            return this.admHotelaria.obterNomeDoHotel();
        }

        public List<AdministracaoHotelariaWrapper.HotelAmenity> obterAmenidadesDoHotel() {
            return this.admHotelaria.obterAmenidadesHotel();
        }

        public String obterCidadeDoHotel() {
            return this.admHotelaria.obterCidadeDoHotel();
        }

        public String obterPaisDoHotel() {
            return this.admHotelaria.obterPaisDoHotel();
        }

        public String obterEstadoDoHotel() {
            return this.admHotelaria?.obterEstadoDoHotel();
        }

        public String obterDescricaoDoHotel() {
            return this.admHotelaria.obterDescricaoDoHotel();
        }

        public String obterUrlDaImagemDoHotel() {
            return this.estadiaEmQuarto.obterUrlDaImagemDoHotel();
        }

        public String obterEnderecoDoHotel() {
            return this.estadiaEmQuarto.obterEnderecoDoHotel();
        }

        public List<Integer> obterRoomID() {
            return this.estadiaEmQuarto.obterRoomID();
        }

        public Integer obterHotelCode() {
            return this.estadiaEmQuarto.obterCodigoDoHotel();
        }

        public List<String> obterClassificacao() {
            return this.plano.calcularClassificacao();  
        }
        
        public List<Decimal> obterValoresDeTaxaDiaria() {
            return this.plano.calcularTaxaDiaria();
        }

        public Decimal obterFatorCambio() {
            return this.plano.obterFatorCambio();
        }

        public List<Integer> obterRatePlanId() {
            return this.estadiaEmQuarto.obterRatePlanId();
        }

        public String obterLatitudeDoHotel() {
            return this.estadiaEmQuarto.obterLatitudeDoHotel();
        }

        public String obterLongitudeDoHotel() {
            return this.estadiaEmQuarto.obterLongitudeDoHotel();
        }

        public Integer obterQuantidadeDeDias() {
            return this.plano.qntDias;
        }

        public Integer obterRating() {
            return this.estadiaEmQuarto.obterRating();
        }
    }

    public interface IRequisicao {
        Integer getCodigoDaCidade();
        Integer getCodigoDoHotel();
        Date getDataDeCheckIn();
        Date getDataDeCheckOut();
        List<IQuarto> getQuartos();
        Boolean getTemPlanoDuplo();
        Integer getNumeroDaPagina();
        String getIdentificadorDaResposta();
        Boolean getIsModify();
        String getNumeroDaReserva();
        String getNumeroDoQuarto();

        // Informações de amenidades
        List<IAmenidadeDoHotel> getAmenidadesDoHotel();
        List<IAmenidadeDoQuarto> getAmenidadesDosQuartos();
        List<Integer> getRegimesDeAlimentacao();
        // Informações de amenidades
    }

    public interface IQuarto {
        Integer getAdultos();
        List<ICrianca> getCriancas();
    }

    public interface ICrianca {
        Integer getIdade();
    }

    public Integer obterQuantidadeDeDias(DateTime dataHoraEntrada, DateTime dataHoraSaida) {
        Date dataEntrada = dateTimeForDate(datahoraEntrada);
        Date dataSaida = dateTimeForDate(datahoraSaida);
        return dataEntrada.daysBetween(dataSaida);
    }

    public Date dateTimeForDate(Datetime datahora) {
        return date.newInstance(datahora.year(), datahora.month(), datahora.day());
    }

    public class PlanoHotel 
    {
        List<Decimal> amountAfterTaxMin;
        Map<String,Decimal> mapAmountAfterTax;
        List<Integer> currencyCode;
        Integer qntDias;

        private Map<String, List<Product2>> mapProdutos;
        private Boolean temPlanoDuplo;
        private Decimal fatorCambio;
        private ProductRepository productRepo;

        public PlanoHotel (Boolean temPlanoDuplo, Map<String, List<Product2>> mapProdutos, Integer qntDias, List<Decimal> amountAfterTaxMin, List<Integer> currencyCode)
        {
            this.productRepo = new ProductRepository();
            this.qntDias = qntDias;
            this.amountAfterTaxMin = amountAfterTaxMin;
            this.currencyCode = currencyCode;
            this.mapProdutos = mapProdutos;

            this.temPlanoDuplo = temPlanoDuplo;
            this.fatorCambio = 1;

            if(this.currencyCode[0] != null) {
                this.fatorCambio = Conversao_Moeda_Omnibees__mdt.getInstance('X'+String.valueOf(this.currencyCode[0])).Cambio__c;
            }
        }

        public Decimal obterFatorCambio() {
            return this.fatorCambio;
        }

        private List<String> calcularClassificacao() {
            List<String> classificacao = new List<String>();
            List<Product2> lstProdutosAux = productRepo.obterTodosProdutosValidos();

            for(Decimal taxa : this.amountAfterTaxMin)
            {
                Decimal valorMinimoDiario = (taxa / this.qntDias).setScale(2) * this.fatorCambio;

                for(Product2 produto : lstProdutosAux) 
                {
                    Decimal valorMaximoProduto = (produto.Valor_Maximo__c * this.qntDias).setScale(2) * this.fatorCambio;

                    if(valorMinimoDiario >= produto.Valor_Minimo__c && valorMinimoDiario <= produto.Valor_Maximo__c) 
                    {
                        classificacao.add(produto.Name);
                        break;
                    }else if(produto.productCode.equalsIgnoreCase('BLACKFAMILIA') && valorMinimoDiario > produto.Valor_Maximo__c) 
                    {
                        classificacao.add('FLEX');
                        continue;
                    }
                }
            }
            return classificacao;
        }         

        private List<Decimal> calcularTaxaDiaria() {
            List<Decimal> valoresDiario = new List<Decimal>();
            List<Decimal> fatorCambio = new List<Decimal>();
            Decimal valorDiario;

            fatorCambio = fatorDeConversao(this.currencyCode);

            for(integer i=0; i<this.amountAfterTaxMin.size(); i++){
                valorDiario = (this.amountAfterTaxMin[i]/ this.qntDias).setScale(2)*fatorCambio[i];
                valoresDiario.add(valorDiario);
            }

            return valoresDiario;
        }

        private List<Decimal> fatorDeConversao(List<Integer> currencyCode) {
            List<Decimal> fator = new List<Decimal>();

            for(Integer fatorMoedaCorrente : currencyCode){
                fator.add(Conversao_Moeda_Omnibees__mdt.getInstance('X'+String.valueOf(fatorMoedaCorrente)).Cambio__c);
            }

            return fator;
        }
    }
}