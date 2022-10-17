public class ObterDisponiblidadeHoteisOmnibeesUseCase {
    private IDisponibilidadeHoteisOmnibeesCallOut obterDisponibilidaDeHoteisOmnibees;
    private AdministracaoHotelariaRepository admHotelariaRepo;

    public ObterDisponiblidadeHoteisOmnibeesUseCase(IDisponibilidadeHoteisOmnibeesCallOut obterDisponibilidaDeHoteisOmnibees, AdministracaoHotelariaRepository admHotelariaRepo) {
        this.obterDisponibilidaDeHoteisOmnibees = obterDisponibilidaDeHoteisOmnibees;
        this.admHotelariaRepo = admHotelariaRepo;
    }

    public List<DetalhesDoHotel> executar(IRequisicao requisicao) {
        IDisponibilidadeHoteisOmnibeesResponse response = this.obterDisponibilidaDeHoteisOmnibees.obter(requisicao);
        this.obterDisponibilidaDeHoteisOmnibees.salvarLog();

        List<IEstadiaEmQuarto> estadiaQuartos = response.obterEstadiaEmQuartos();
        List<IEstadiaEmQuarto> estadiaQuartosFiltrada = new FiltrosHoteisOmnibees(admHotelariaRepo.obterPaisesEmMapa()).aplicar(estadiaQuartos);

        // Fim - Solução temporária para teste Bene 25/08
        //List<IEstadiaEmQuarto> estadiaQuartosFiltrada = estadiaQuartos;
        if(estadiaQuartosFiltrada.isEmpty()){
            return new List<DetalhesDoHotel>();
        }

        new DefinirMensagensDePoliticaDeCancelamento(estadiaQuartosFiltrada,requisicao.getDataDeCheckIn()).iniciar();
        return montarDetalhesDosHoteis(estadiaQuartosFiltrada, requisicao);
    }
/*
    private List<IEstadiaEmQuarto> aplicarFiltrosDeHoteis(List<IEstadiaEmQuarto> estadiaQuartos) {
        List<IEstadiaEmQuarto> estadiaDeQuartosFiltradasPelaFormaDePagamento = filtrarFormaDePagamentoDeEstadiaEmQuarto(estadiaQuartos);
        //List<IEstadiaEmQuarto> estadiaDeQuartosFiltradasPelaMoeda = filtrarPorMoeda(estadiaDeQuartosFiltradasPelaFormaDePagamento);
        //filtrarTarifas(estadiaDeQuartosFiltradasPelaMoeda);
        //System.debug('Passei pelos dois filtros e vou retornar uma lista com tantos itens: ' + estadiaDeQuartosFiltradasPelaMoeda.size());
        return estadiaDeQuartosFiltradasPelaFormaDePagamento;
    }

    private void filtrarTarifas(List<IEstadiaEmQuarto> estadiaQuartos) {
        for(IEstadiaEmQuarto estadiaEmQuarto : estadiaQuartos){
            system.debug('bruno>>> Há essas tarifas: ' + estadiaEmQuarto.obterRatePlans().size());
            for(Integer i = estadiaEmQuarto.obterRatePlans().size()-1; i>=0; i--) {
                if(estadiaEmQuarto.obterRatePlans()[i].obterMealPlanCode() == 0) {
                    estadiaEmQuarto.obterRatePlans().remove(i) ;
                }
            }
            system.debug('bruno>>> Filtrou e saiu essas tarifas:' + estadiaEmQuarto.obterRatePlans().size());
        }
    }

    private List<IEstadiaEmQuarto> filtrarPorMoeda(List<IEstadiaEmQuarto> estadiaQuartos) {
        List<IEstadiaEmQuarto> estadiaDeQuartosFiltradas = new List<IEstadiaEmQuarto>();

        for(IEstadiaEmQuarto estadiaEmQuarto : estadiaQuartos){
            system.debug('bruno>> vou verificar as moedas desse hotel>>>>> ' + estadiaEmQuarto.obterCurrencyCodeDoQuarto());
            if(moedaEmRealDolarOuEuro(estadiaEmQuarto.obterCurrencyCodeDoQuarto())){
                system.debug('bruno>> verifiquei se o codigo é um dos aceitos, e retornei que é verdadeiro e add na lista');
                estadiaDeQuartosFiltradas.add(estadiaEmQuarto);
            }
        }

        return estadiaDeQuartosFiltradas;
    }

    private Boolean moedaEmRealDolarOuEuro(Integer currencyCode) {
        return (currencyCode == 16 || currencyCode == 109 || currencyCode ==34);
    }

    private List<IEstadiaEmQuarto> filtrarFormaDePagamentoDeEstadiaEmQuarto(List<IEstadiaEmQuarto> estadiaQuartos){
        List<IEstadiaEmQuarto> estadiaDeQuartosFiltradas = new List<IEstadiaEmQuarto>();

        for(IEstadiaEmQuarto estadiaEmQuarto : estadiaQuartos){
            system.debug('Aqui estou verificando se ele aceita voucher');
            if(estadiaEmQuarto.aceitaVoucher()){
                estadiaDeQuartosFiltradas.add(estadiaEmQuarto);
            }
        }

        return estadiaDeQuartosFiltradas;
    }*/

    private List<DetalhesDoHotel> montarDetalhesDosHoteis(List<IEstadiaEmQuarto> estadiaEmQuartos,IRequisicao requisicao) {
        List<Administracao_Hotelaria__c> hoteis = obterHoteisPor(estadiaEmQuartos);

        //US 2432396 - Daniel Fehnle - 19/09/2022                     
        List<Product2> listaProdutos = new ProductRepository().obterTodosProdutosValidos();
        Map<String, List<Product2>> mapProdutos = new Map<String, List<Product2>>();

        for(Product2 produto: listaProdutos)
        {
            String productCode = 'TRIPLO';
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

        //Fim US 2432396 - Daniel Fehnle - 19/09/2022             


        Integer qntDias = obterQuantidadeDeDias(requisicao.getDataDeCheckIn(), requisicao.getDataDeCheckOut());
        if(hoteis.isEmpty()) {
            return new List<DetalhesDoHotel>();
        }

        List<AdministracaoHotelariaWrapper> hoteisWrapper = encapsularHoteis(hoteis);
        MapaDeHoteisPorCodigo hoteisPorCodigo = criarMapaDeHoteisPorCodigo(hoteisWrapper);
        List<DetalhesDoHotel> detalhesDosHoteis = new List<DetalhesDoHotel>();

        for (IEstadiaEmQuarto estadiaEmQuarto : estadiaEmQuartos) {
            AdministracaoHotelariaWrapper hotelWrapper = hoteisPorCodigo.obterPor(estadiaEmQuarto);
            PlanoHotel plano = new PlanoHotel(requisicao.getTemPlanoDuplo(), mapProdutos, qntDias, 
                                              estadiaEmQuarto.obterAmountAfterTax(), estadiaEmQuarto.obterCurrencyCode());
            detalhesDosHoteis.add(new DetalhesDoHotel(hotelWrapper, estadiaEmQuarto, plano));
        }
        System.debug('bruno montarDetalhesDosHoteis>>' + detalhesDosHoteis[0].obterAmenidadesHotel());
        System.debug('bruno montarDetalhesDosHoteis>>' + detalhesDosHoteis[0].obterAmenidadesQuarto());
        return detalhesDosHoteis;
    }

    private List<AdministracaoHotelariaWrapper> encapsularHoteis(List<Administracao_Hotelaria__c> hoteis) {
        List<AdministracaoHotelariaWrapper> hoteisWrapper = new List<AdministracaoHotelariaWrapper>();

        for(Administracao_Hotelaria__c hotel : hoteis) {
            AdministracaoHotelariaWrapper hotelWrapper = new AdministracaoHotelariaWrapper(hotel);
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

    public interface IEstadiaEmQuarto {
        Integer obterCodigoDoHotel();
        String obterUrlDaImagemDoHotel();
        String obterEnderecoDoHotel();
        Boolean aceitaVoucher();
        // Decimal obterAmountAfterTaxMinimo();
        List<Decimal> obterAmountAfterTax();
        List<Integer> obterCurrencyCode();
        List<Integer> obterRoomID();
        //String obterPoliticaDeCancelamento();
        List<Integer> obterRatePlanId();
        //List<Integer> obterMealPlanCode();
        //List<Boolean> almocoIncluso();
        //List<Boolean> jantaIncluso();
        List<IRoomType> obterRoomTypes();
        List<IRoomRate> obterRoomRates();
        List<IRoomRate> obterRoomRatesComMenorTarifa();
        List<IRatePlan> obterRatePlans();
        String obterLatitudeDoHotel();
        String obterLongitudeDoHotel();
        Integer obterCodigoPais();
        //void setRoomRates(List<IRoomRate> roomRates);
        //void setRatePlans(List<IRatePlan> ratePlans);
    }

    public interface IRoomType {
        Integer obterRoomID();
        Integer obterMaxOccupancy();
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
        Decimal getTotalAfterTax();
        Boolean aceitaPagamentoEmDolar();
        Boolean aceitaPagamentoEmEuro();
        Boolean aceitaPagamentoEmReal();
        Boolean getAmountIncludingMarkup ();
        Boolean getAmountIsPackage ();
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
    }

    public interface ICancelPenalties {
        String obterDescription();
        Boolean isNonRefundable();
        IDeadLine obterDeadline();
        IPenaltyDescription obterPenaltyDescription();
        void setNonRefundable(Boolean NonRefundable);
    }

    public interface IDeadLine{
        Date obterAbsoluteDeadline();
        Integer obterOffsetUnitMultiplier();
        void setAbsoluteDeadline(Date AbsoluteDeadline);
        void setOffsetUnitMultiplier(Integer OffsetUnitMultiplier);
    }

    public interface IPenaltyDescription{
        String obterDescription();
        void setDescription(String description); 
    }

    public interface IDisponibilidadeHoteisOmnibeesResponse {
        List<IEstadiaEmQuarto> obterEstadiaEmQuartos();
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

    public class DetalhesDoHotel {
        private AdministracaoHotelariaWrapper admHotelaria;
        private IEstadiaEmQuarto estadiaEmQuarto;
        private PlanoHotel plano;

        public DetalhesDoHotel(AdministracaoHotelariaWrapper admHotelaria, IEstadiaEmQuarto estadiaEmQuarto, PlanoHotel plano) {
            this.admHotelaria = admHotelaria;
            this.estadiaEmQuarto = estadiaEmQuarto;
            this.plano = plano;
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

        // US 2392210 - Benedito Reis Junior - 10/08/2022 
        // public List<Decimal> obterPontuacao() {
        //     return this.plano.calcularPontuacao();
        // }
        // US 2392210 - Benedito Reis Junior - 10/08/2022 

        public List<String> obterClassificacao() {
            //US 2432396 - Daniel Fehnle - 17/09/2022             
            return this.plano.calcularClassificacao();  
            // return this.plano.calcularTipoPlano();
            //Fim US 2432396 - Daniel Fehnle - 17/09/2022 
        }
        
        public List<Decimal> obterValoresDeTaxaDiaria() {
            return this.plano.calcularTaxaDiaria();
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

        public List<AdministracaoHotelariaWrapper.HotelAmenity> obterAmenidadesHotel() {
            return this.admHotelaria.obterAmenidadesHotel();
        }

        public List<AdministracaoHotelariaWrapper.RoomAmenity> obterAmenidadesQuarto() {
            return this.admHotelaria.obterAmenidadesQuarto();
        }
    }

    public interface IRequisicao {
        Integer getCodigoDaCidade();
        Integer getCodigoDoHotel();
        Date getDataDeCheckIn();
        Date getDataDeCheckOut();
        List<IQuarto> getQuartos();
        Boolean getTemPlanoDuplo();
        Boolean getIsModify();
        String getNumeroDaReserva();
        String getNumeroDoQuarto();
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

        //US 2432396 - Daniel Fehnle - 17/09/2022 
        private Map<String, List<Product2>> mapProdutos;
        private Boolean temPlanoDuplo;
        private Decimal fatorCambio;
        //Fim US 2432396 - Daniel Fehnle - 17/09/2022         

        public PlanoHotel (Boolean temPlanoDuplo, Map<String, List<Product2>> mapProdutos, Integer qntDias, List<Decimal> amountAfterTaxMin, List<Integer> currencyCode)
        {
            this.qntDias = qntDias;
            this.amountAfterTaxMin = amountAfterTaxMin;
            this.currencyCode = currencyCode;
            this.mapProdutos = mapProdutos;

            //US 2432396 - Daniel Fehnle - 17/09/2022 
            this.temPlanoDuplo = temPlanoDuplo;
            this.fatorCambio = 1;
            System.debug('currencyCode ' + this.currencyCode);
            
            if(this.currencyCode[0] != null)
            {	
                this.fatorCambio = Conversao_Moeda_Omnibees__mdt.getInstance('X'+String.valueOf(this.currencyCode[0])).Cambio__c;
            }              

            //Fim US 2432396 - Daniel Fehnle - 17/09/2022 
        }

        //US 2432396 - Daniel Fehnle - 17/09/2022 
        // private void calcularPontuacaoEClassificacao(Map<String, List<Product2>> mapProdutos)
        // {
        //     System.debug('fatorCambio ' + fatorCambio);

        //     for(Decimal taxa : this.amountAfterTaxMin)
        //     {
        //         Decimal valorMinimoDiario = (taxa / this.qntDias).setScale(2) * this.fatorCambio;
        //         System.debug('>>>>>>>>> valorMinimoDiario ' + valorMinimoDiario);
        //         System.debug('>>>>>>>>> DUPLO <<<<<<<<<<< ');
        //         for(Product2 produto : mapProdutos.get('DUPLO')) 
        //         {
        //             Decimal valorMaximoProduto = (produto.Valor_Maximo__c * this.qntDias).setScale(2) * this.fatorCambio;
        //             System.debug('>>>>>>>>> valorMaximoProduto ' + valorMaximoProduto);
        //             System.debug('>>>>>>>>> produto.Valor_Minimo__c ' + produto.Valor_Minimo__c);
        //             System.debug('>>>>>>>>> produto.Valor_Maximo__c ' + produto.Valor_Maximo__c);
        //             System.debug('>>>>>>>>> valorMinimoDiario >= produto.Valor_Minimo__c ' + (valorMinimoDiario >= produto.Valor_Minimo__c));
        //             System.debug('>>>>>>>>> valorMinimoDiario <= produto.Valor_Maximo__c ' + (valorMinimoDiario <= produto.Valor_Maximo__c));

        //             if(valorMinimoDiario >= produto.Valor_Minimo__c && valorMinimoDiario <= produto.Valor_Maximo__c) 
        //             {
        //                 this.classificacao.add(produto.Name);
        //                 mapNewAmount.put(taxa, valorMaximoProduto);
        //                 break;        
        //             }
        //         }

        //         if(mapNewAmount.containsKey(taxa))
        //         {
        //             continue;
        //         }     

        //         System.debug('>>>>>>>>> TRIPLO <<<<<<<<<<< ');
        //         for(Product2 produto : mapProdutos.get('TRIPLO')) 
        //         {
        //             Decimal valorMaximoProduto = (produto.Valor_Maximo__c * this.qntDias).setScale(2) * this.fatorCambio;
        //             System.debug('>>>>>>>>> valorMaximoProduto ' + valorMaximoProduto);
        //             System.debug('>>>>>>>>> produto.Valor_Minimo__c ' + produto.Valor_Minimo__c);
        //             System.debug('>>>>>>>>> produto.Valor_Maximo__c ' + produto.Valor_Maximo__c);
        //             System.debug('>>>>>>>>> valorMinimoDiario >= produto.Valor_Minimo__c ' + (valorMinimoDiario >= produto.Valor_Minimo__c));
        //             System.debug('>>>>>>>>> valorMinimoDiario <= produto.Valor_Maximo__c ' + (valorMinimoDiario <= produto.Valor_Maximo__c));

        //             if(valorMinimoDiario >= produto.Valor_Minimo__c && valorMinimoDiario <= produto.Valor_Maximo__c) 
        //             {
        //                 this.classificacao.add(produto.Name);
        //                 mapNewAmount.put(taxa, valorMaximoProduto);
        //                 break;        
        //             }else if(produto.productCode.equalsIgnoreCase('BLACKTRIPLO') && valorMinimoDiario > produto.Valor_Maximo__c) 
        //             {
        //                 this.classificacao.add('FLEX');
        //                 mapNewAmount.put(taxa, valorMaximoProduto);
        //                 break;
        //             }
        //         }                   
        //     }
        // }   
        
        private List<String> calcularClassificacao()
        {
            System.debug('fatorCambio ' + fatorCambio);
            List<String> classificacao = new List<String>();
            List<Product2> lstProdutos = mapProdutos.get('DUPLO');
            lstProdutos.addAll(mapProdutos.get('TRIPLO'));

            for(Decimal taxa : this.amountAfterTaxMin)
            {
                Decimal valorMinimoDiario = (taxa / this.qntDias).setScale(2) * this.fatorCambio;
                System.debug('>>>>>>>>> valorMinimoDiario ' + valorMinimoDiario);

                for(Product2 produto : lstProdutos) 
                {
                    Decimal valorMaximoProduto = (produto.Valor_Maximo__c * this.qntDias).setScale(2) * this.fatorCambio;
                    System.debug('>>>>>>>>> valorMaximoProduto ' + valorMaximoProduto);
                    System.debug('>>>>>>>>> produto.Valor_Minimo__c ' + produto.Valor_Minimo__c);
                    System.debug('>>>>>>>>> produto.Valor_Maximo__c ' + produto.Valor_Maximo__c);
                    System.debug('>>>>>>>>> valorMinimoDiario >= produto.Valor_Minimo__c ' + (valorMinimoDiario >= produto.Valor_Minimo__c));
                    System.debug('>>>>>>>>> valorMinimoDiario <= produto.Valor_Maximo__c ' + (valorMinimoDiario <= produto.Valor_Maximo__c));

                    if(valorMinimoDiario >= produto.Valor_Minimo__c && valorMinimoDiario <= produto.Valor_Maximo__c) 
                    {
                        classificacao.add(produto.Name);
                        continue;        
                    }else if(produto.productCode.equalsIgnoreCase('BLACKTRIPLO') && valorMinimoDiario > produto.Valor_Maximo__c) 
                    {
                        classificacao.add('FLEX');
                        continue;
                    }
                }

                // System.debug('>>>>>>>>> temPlanoDuplo ' + temPlanoDuplo);
                // System.debug('>>>>>>>>> DUPLO <<<<<<<<<<< ');

                // if(temPlanoDuplo)
                // {
                //     for(Product2 produto : mapProdutos.get('DUPLO')) 
                //     {
                //         Decimal valorMaximoProduto = (produto.Valor_Maximo__c * this.qntDias).setScale(2) * this.fatorCambio;
                //         System.debug('>>>>>>>>> valorMaximoProduto ' + valorMaximoProduto);
                //         System.debug('>>>>>>>>> produto.Valor_Minimo__c ' + produto.Valor_Minimo__c);
                //         System.debug('>>>>>>>>> produto.Valor_Maximo__c ' + produto.Valor_Maximo__c);
                //         System.debug('>>>>>>>>> valorMinimoDiario >= produto.Valor_Minimo__c ' + (valorMinimoDiario >= produto.Valor_Minimo__c));
                //         System.debug('>>>>>>>>> valorMinimoDiario <= produto.Valor_Maximo__c ' + (valorMinimoDiario <= produto.Valor_Maximo__c));
    
                //         if(valorMinimoDiario >= produto.Valor_Minimo__c && valorMinimoDiario <= produto.Valor_Maximo__c) 
                //         {
                //             classificacao.add(produto.Name);
                //             break;        
                //         }
                //     }
                // }
                // System.debug('>>>>>>>>> TRIPLO <<<<<<<<<<< ');
                // for(Product2 produto : mapProdutos.get('TRIPLO')) 
                // {
                //     Decimal valorMaximoProduto = (produto.Valor_Maximo__c * this.qntDias).setScale(2) * this.fatorCambio;
                //     System.debug('>>>>>>>>> valorMaximoProduto ' + valorMaximoProduto);
                //     System.debug('>>>>>>>>> produto.Valor_Minimo__c ' + produto.Valor_Minimo__c);
                //     System.debug('>>>>>>>>> produto.Valor_Maximo__c ' + produto.Valor_Maximo__c);
                //     System.debug('>>>>>>>>> valorMinimoDiario >= produto.Valor_Minimo__c ' + (valorMinimoDiario >= produto.Valor_Minimo__c));
                //     System.debug('>>>>>>>>> valorMinimoDiario <= produto.Valor_Maximo__c ' + (valorMinimoDiario <= produto.Valor_Maximo__c));

                //     if(valorMinimoDiario >= produto.Valor_Minimo__c && valorMinimoDiario <= produto.Valor_Maximo__c) 
                //     {
                //         classificacao.add(produto.Name);
                //         break;        
                //     }else if(produto.productCode.equalsIgnoreCase('BLACKTRIPLO') && valorMinimoDiario > produto.Valor_Maximo__c) 
                //     {
                //         classificacao.add('FLEX');
                //         break;
                //     }
                // }
                System.debug('>>>>>>>>> classificacao: '+classificacao);

            }
            return classificacao;
        }         

        // private List<String> calcularTipoPlano() {
        //     List<String> classificacao = new List<String>();
        //     List<Decimal> fatorCambio = new List<Decimal>();
        //     Map<String, Product2> mapProdutos = new Map<String, Product2>();
        //     Decimal valorMinimoDiario;

        //     System.debug('currencyCode ' + this.currencyCode);

        //     fatorCambio = ConfiguracaoConversaoOmnibeesUtils.obterFatorDeConversao(currencyCode);

        //     System.debug('fatorCambio ' + fatorCambio);

        //     //for(Decimal taxa : this.amountAfterTaxMin){
        //     for(integer i=0; i<this.amountAfterTaxMin.size(); i++){
        //         valorMinimoDiario = (this.amountAfterTaxMin[i]/ this.qntDias).setScale(2)*fatorCambio[i];
                
        //         for(Product2 produto : this.produtos) {
        //             mapProdutos.put(produto.ProductCode, produto);
        //         }
                
        //         if( valorMinimoDiario >= 0 && valorMinimoDiario <= mapProdutos.get('BASICODUPLO').Valor_Maximo__c) {
        //             classificacao.add(mapProdutos.get('BASICODUPLO').Name);
        //             continue;
        //         }

        //         else if( valorMinimoDiario>= mapProdutos.get('BASICOTRIPLO').Valor_Maximo__c && valorMinimoDiario <= mapProdutos.get('BASICOTRIPLO').Valor_Maximo__c) {
        //             classificacao.add(mapProdutos.get('BASICODUPLO').Name);
        //             continue;
        //         }

        //         else if(valorMinimoDiario >= mapProdutos.get('COMPLETODUPLO').Valor_Minimo__c && valorMinimoDiario <= mapProdutos.get('COMPLETODUPLO').Valor_Maximo__c) {
        //             classificacao.add(mapProdutos.get('COMPLETODUPLO').Name);
        //             continue;
        //         }

        //         else if(valorMinimoDiario >= mapProdutos.get('COMPLETOTRIPLO').Valor_Minimo__c && valorMinimoDiario <= mapProdutos.get('COMPLETOTRIPLO').Valor_Maximo__c) {
        //             classificacao.add(mapProdutos.get('COMPLETOTRIPLO').Name);
        //             continue;
        //         }
                
        //         else if(valorMinimoDiario >= mapProdutos.get('IDEALDUPLO').Valor_Minimo__c && valorMinimoDiario <= mapProdutos.get('IDEALDUPLO').Valor_Maximo__c) {
        //             classificacao.add(mapProdutos.get('IDEALDUPLO').Name);
        //             continue;
        //         }

        //         else if(valorMinimoDiario >= mapProdutos.get('IDEALTRIPLO').Valor_Minimo__c && valorMinimoDiario <= mapProdutos.get('IDEALTRIPLO').Valor_Maximo__c) {
        //             classificacao.add(mapProdutos.get('IDEALTRIPLO').Name);
        //             continue;
        //         }
                
        //         else if(valorMinimoDiario >= mapProdutos.get('EXCLUSIVODUPLO').Valor_Minimo__c && valorMinimoDiario <= mapProdutos.get('EXCLUSIVODUPLO').Valor_Maximo__c) {
        //             classificacao.add(mapProdutos.get('EXCLUSIVODUPLO').Name);
        //             continue;
        //         }
                
        //         else if(valorMinimoDiario >= mapProdutos.get('EXCLUSIVOTRIPLO').Valor_Minimo__c && valorMinimoDiario <= mapProdutos.get('EXCLUSIVOTRIPLO').Valor_Maximo__c) {
        //             classificacao.add(mapProdutos.get('EXCLUSIVOTRIPLO').Name);
        //             continue;
        //         }
                
        //         else if(valorMinimoDiario >= mapProdutos.get('REQUINTEDUPLO').Valor_Minimo__c && valorMinimoDiario <= mapProdutos.get('REQUINTEDUPLO').Valor_Maximo__c) {
        //             classificacao.add(mapProdutos.get('REQUINTEDUPLO').Name);
        //             continue;
        //         }

        //         else if(valorMinimoDiario >= mapProdutos.get('REQUINTETRIPLO').Valor_Minimo__c && valorMinimoDiario <= mapProdutos.get('REQUINTETRIPLO').Valor_Maximo__c) {
        //             classificacao.add(mapProdutos.get('REQUINTETRIPLO').Name);
        //             continue;
        //         }
                
        //         else if(valorMinimoDiario >= mapProdutos.get('PLUSDUPLO').Valor_Minimo__c && valorMinimoDiario <= mapProdutos.get('PLUSDUPLO').Valor_Maximo__c) {
        //             classificacao.add(mapProdutos.get('PLUSDUPLO').Name);
        //             continue;
        //         }

        //         else if(valorMinimoDiario >= mapProdutos.get('PLUSTRIPLO').Valor_Minimo__c && valorMinimoDiario <= mapProdutos.get('PLUSTRIPLO').Valor_Maximo__c) {
        //             classificacao.add(mapProdutos.get('PLUSTRIPLO').Name);
        //             continue;
        //         }
                
        //         else if(valorMinimoDiario >= mapProdutos.get('BLACKDUPLO').Valor_Minimo__c && valorMinimoDiario <= mapProdutos.get('BLACKDUPLO').Valor_Maximo__c) {
        //             classificacao.add(mapProdutos.get('BLACKDUPLO').Name);
        //             continue;
        //         }

        //         else if(valorMinimoDiario >= mapProdutos.get('BLACKTRIPLO').Valor_Minimo__c && valorMinimoDiario <= mapProdutos.get('BLACKTRIPLO').Valor_Maximo__c) {
        //             classificacao.add(mapProdutos.get('BLACKTRIPLO').Name);
        //             continue;
        //         }
                
        //         else if(valorMinimoDiario > mapProdutos.get('BLACKTRIPLO').Valor_Maximo__c) {
        //             classificacao.add('FLEX');
        //             continue;
        //         }
        //     }
        //     System.debug('classificacao2: ' + classificacao);
        //     return classificacao;
        // }
        //Fim US 2432396 - Daniel Fehnle - 17/09/2022 
        
        private List<Decimal> calcularTaxaDiaria() {
            List<Decimal> valoresDiario = new List<Decimal>();
            List<Integer> fatorCambio = new List<Integer>();
            Decimal valorDiario;

            fatorCambio = fatorDeConversao(this.currencyCode);

            for(integer i=0; i<this.amountAfterTaxMin.size(); i++){
                valorDiario = (this.amountAfterTaxMin[i]/ this.qntDias).setScale(2)*fatorCambio[i];
                valoresDiario.add(valorDiario);        
            }

            return valoresDiario;
        }

        // US 2392210 - Benedito Reis Junior - 10/08/2022 
        // private List<Integer> calcularPontuacao() {
        //     List<Integer> valoresPontuacao = new List<Integer>();
        //     List<Decimal> fatorCambio = new List<Integer>();
        //     //Integer valorPontuacao;
        //     //fatorCambio = fatorDeConversao(this.currencyCode);
        //     //Integer fatorMontreal = 62; // parametrizado
        //     system.debug('############################# this.currencyCode: '+this.currencyCode);
        //     system.debug('############################# fatorCambio: '+fatorCambio);            
        //     fatorCambio = ConfiguracaoConversaoOmnibeesUtils.obterFatorDeConversao(this.currencyCode);

        //     for(integer i=0; i<this.amountAfterTaxMin.size(); i++){
        //         Integer valorPontuacao = Integer.valueOf((this.amountAfterTaxMin[i]).setScale(2)*fatorCambio[i]*ConfiguracaoEmpresaUtils.fatorPontuacaoMontreal()); 
        //         valoresPontuacao.add(valorPontuacao);        
        //     }
        //     return valoresPontuacao;
        // }
        // FIm - US 2392210 - Benedito Reis Junior - 10/08/2022 

        // US 2432396 - Daniel Fehnle - 17/09/2022 
        // private List<Decimal> calcularPontuacao() 
        // {
        //     List<Decimal> valoresPontuacao = new List<Decimal>();

        //     for(Decimal taxa : this.amountAfterTaxMin)
        //     {           
        //         system.debug('############################# taxa: '+taxa);
        //         system.debug('################# total >>>>: '+taxa*this.fatorCambio*ConfiguracaoEmpresaUtils.fatorPontuacaoMontreal());
        //         system.debug('################# valorNovo >>>>: '+this.mapNewAmount.get(taxa));
        //         Decimal valorNovo = this.mapNewAmount.get(taxa);

        //         Decimal valorPontuacao = valorNovo*this.fatorCambio*ConfiguracaoEmpresaUtils.fatorPontuacaoMontreal(); 
        //         valoresPontuacao.add(valorPontuacao);        
        //     }
        //     return valoresPontuacao;
        // }
        // Fim - US 2432396 - Daniel Fehnle - 17/09/2022

        private List<Integer> fatorDeConversao(List<Integer> currencyCode) {
            List<Integer> fator = new List<Integer>();

            for(Integer fatorMoedaCorrente : currencyCode){
                if(fatorMoedaCorrente == 109) {
                    fator.add(Integer.valueOf(Label.Fator_de_conversao_dolar));
                }
                else if(fatorMoedaCorrente == 34){
                    fator.add(Integer.valueOf(Label.Fator_de_conversao_euro));
                }
                else{
                    fator.add(1);
                }
            }

            return fator;
        }
    }
}