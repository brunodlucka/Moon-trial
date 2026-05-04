public class EfetuarReducaoAssinaturaUseCase {
    public static final String CREDITO = 'Crédito';
    public static final String REDUCAO = 'Redução';
    public static final String REDUCAO_TEMPORARIA = 'Temporária';

    SubscriptionRepository subscriptionRepo;
    AccountRepository accRepo;
    AssetRepository assetRepo;
    QuoteRepository quoteRepo;
    CaseRepository caseRepo;
    QuoteLineRepository quoteLineRepo;
    ProductRepository productRepo;
    PricebookRepository pricebookRepo;
    ContractRepository contractRepo;
    ItemDeManutencaoRepository itemDeManutRepo;
    CartaDeCreditoRepository cartaDeCreditoRepo;
    ResgateRepository resgateRepo;
    ResgateDeCreditoRepository resgateDeCredRepo;
    ParametroProcesso parametros;
    Log log;

    Decimal valorPagoTotal;
    Decimal creditoInicial;

    ItemDeManutencaoFactory factoryItemDeManutencao;

    Id quoteLineAtualId;
    Item_de_manutencao__c itemDeManutencaoMulta;
    Item_de_manutencao__c itemDeManutencaoValoresPagos;
    Item_de_manutencao__c itemDeManutencaoAbatimentoMensalidade;
    Item_de_manutencao__c itemDeManutencaoAbatimentoMulta;
    Item_de_manutencao__c itemDeManutencaoDiariasReduzidas;

    Id linhaFuturaId;
    Id linhaAtualId;
    

    public EfetuarReducaoAssinaturaUseCase(ParametroProcesso parametros) {
        this.log = new Log();
        this.parametros = parametros;
        this.valorPagoTotal = parametros.valorPago;
        this.subscriptionRepo = new SubscriptionRepository();
        this.accRepo = new AccountRepository();
        this.assetRepo = new AssetRepository();
        this.quoteRepo = new QuoteRepository();
        this.quoteLineRepo = new QuoteLineRepository();
        this.productRepo = new ProductRepository();
        this.pricebookRepo = new PricebookRepository();
        this.contractRepo = new ContractRepository();
        this.itemDeManutRepo = new ItemDeManutencaoRepository();
        this.cartaDeCreditoRepo = new CartaDeCreditoRepository();
        this.caseRepo = new CaseRepository();
        this.resgateRepo = new ResgateRepository();
        this.resgateDeCredRepo = new ResgateDeCreditoRepository();
    }

    public void iniciar() {
        Savepoint sp = Database.setSavepoint();

        try {
            List<String> contratosIds = new List<String>();
            SBQQ__Subscription__c assinatura = this.subscriptionRepo.obterPorId(this.parametros.assinaturaId);
            SBQQ__Subscription__c assinaturaFutura;
            if(assinatura.AssinaturaFutura__c != null){
                assinaturaFutura = this.subscriptionRepo.obterPorId(assinatura.AssinaturaFutura__c);
                contratosIds.add(assinaturaFutura.SBQQ__Contract__c);
            }
            contratosIds.add(assinatura.SBQQ__Contract__c);
            
            this.quoteLineAtualId = assinatura.SBQQ__QuoteLine__c;
            List<Contract> contratos = contractRepo.obterPor(contratosIds);
            Case casoReduc = this.caseRepo.obterPorId(this.parametros.casoId);

            realizarOperacoesSalesforce(assinatura, assinaturaFutura, contratos, casoReduc);
        } catch (Exception ex) {
            System.debug('Exception EfetuarReducaoAssinaturaUseCase >>>>>>');
            System.debug(ex.getMessage());
            System.debug(ex.getStackTraceString());
            Database.rollback(sp);
            throw ex;
        }
    }

    private void criarCreditosEDebitos(SBQQ__Subscription__c assinatura, Case caso) {
        List<Item_de_manutencao__c> itensDeManutencao = new List<Item_de_manutencao__c>();

        this.factoryItemDeManutencao = new ItemDeManutencaoFactory(assinatura, caso);

        if (temValorDeMulta()) {
            this.itemDeManutencaoMulta = this.factoryItemDeManutencao.definirItemDeMulta(this.parametros.ciclosRestantes(), this.parametros.multa(), assinatura.DiariasNaoUtilizadas__c.intValue());
            this.itemDeManutencaoMulta.QuoteLine__c = this.quoteLineAtualId;
            itensDeManutencao.add(this.itemDeManutencaoMulta);
        }

        this.creditoInicial = this.parametros.credito.setScale(2, RoundingMode.DOWN);

        if (this.creditoInicial > 0) {
            // cria a carta de crédito com valor inicial
            CartaDeCreditoFactory.Parametros parametrosCarta = new CartaDeCreditoFactory.Parametros();
            parametrosCarta.caso = caso;
            parametrosCarta.credito = this.creditoInicial;
            Carta_de_Credito__c cartaCreditoReducao = new CartaDeCreditoFactory(parametrosCarta).criarCartaDeCreditoParaReducao();
            this.cartaDeCreditoRepo.cadastrar(cartaCreditoReducao);

            if (cartaCreditoReducao.Id != null) {
                Decimal valorMultaRecalc = this.itemDeManutencaoMulta != null ? this.itemDeManutencaoMulta.ValorTotal__c : 0;

                Decimal creditoParaAbater = this.creditoInicial;
                SBQQ__QuoteLine__c linhaProdutoAtual = assinatura.SBQQ__QuoteLine__r;
                CalcularAbatimentoAssinaturaUseCase calculadora = new CalcularAbatimentoAssinaturaUseCase(linhaProdutoAtual, null, caso, creditoParaAbater, this.parametros.ciclosRestantes(), valorMultaRecalc, this.parametros.novaQuantidadeDiarias(), null);
                calculadora.executar();

                // cria o resgate de consumo de credito para vincular aos resgates de credito
                Resgate__c resgateReducao = new ResgateFactory().criarResgate(cartaCreditoReducao, ResgateTipoDeRegistro.CONSUMO_CREDITO);
                this.resgateRepo.cadastrar(resgateReducao);

                if (resgateReducao.Id != null) {
                    List<Resgate_de_Credito__c> resgatesDeCredito = new List<Resgate_de_Credito__c>();

                    if (calculadora.itemDeManutencaoAbatimentoMensalidadeProdutoAtual != null) {
                        this.itemDeManutencaoAbatimentoMensalidade = calculadora.itemDeManutencaoAbatimentoMensalidadeProdutoAtual;
                        this.itemDeManutencaoAbatimentoMensalidade.CartaDeCredito__c = cartaCreditoReducao.Id;
                        itensDeManutencao.add(this.itemDeManutencaoAbatimentoMensalidade);
                        resgatesDeCredito.add(gerarResgateCredito(ResgateDeCreditoTipoDeRegistro.ABATIMENTO_MENSALIDADE, cartaCreditoReducao.Id, resgateReducao.Id, cartaCreditoReducao.Conta__c, this.itemDeManutencaoAbatimentoMensalidade.ValorTotal__c));
                    }

                    if (calculadora.itemDeManutencaoAbatimentoMulta != null) {
                        this.itemDeManutencaoAbatimentoMulta = calculadora.itemDeManutencaoAbatimentoMulta;
                        itensDeManutencao.add(this.itemDeManutencaoAbatimentoMulta);
                        resgatesDeCredito.add(gerarResgateCredito(ResgateDeCreditoTipoDeRegistro.ABATIMENTO_MULTA, cartaCreditoReducao.Id, resgateReducao.Id, cartaCreditoReducao.Conta__c, this.itemDeManutencaoAbatimentoMulta.ValorTotal__c));
                    }

                    if (!resgatesDeCredito.isEmpty()) this.resgateDeCredRepo.cadastrar(resgatesDeCredito);
                }

                this.itemDeManutencaoValoresPagos = this.factoryItemDeManutencao.definirItemValoresPagos(this.valorPagoTotal, this.parametros.ciclosPagos, assinatura.SBQQ__Quantity__c.intValue(), this.creditoInicial);
                this.itemDeManutencaoValoresPagos.CartaDeCredito__c = cartaCreditoReducao.Id;
                itensDeManutencao.add(this.itemDeManutencaoValoresPagos);
            }
        }

        this.itemDeManutencaoDiariasReduzidas = this.factoryItemDeManutencao.definirItemDiariasReduzidas(assinatura.SBQQ__NetPrice__c, this.parametros.diariasAlteradas, this.parametros.cicloAtual, this.parametros.totalCiclos);
        itensDeManutencao.add(this.itemDeManutencaoDiariasReduzidas);

        if (!itensDeManutencao.isEmpty()) this.itemDeManutRepo.cadastrar(itensDeManutencao);
    }

    private void realizarOperacoesSalesforce(SBQQ__Subscription__c assinatura,SBQQ__Subscription__c assinaturaFutura, List<Contract> contratos, Case casoReducao) {
        criarCreditosEDebitos(assinatura, casoReducao);
        criarCotacao(assinatura, assinaturaFutura);
        permitirAlterarEstruturaDePacote(contratos);
        cancelarAssets(assinaturaFutura);
        atualizarAssinatura(assinatura, assinaturaFutura);
        atualizarDescontosRetencao(assinatura);
        atualizarCasoReducao();
    }

    private void atualizarCasoReducao() {
        Case casoReducao = new Case();
        casoReducao.Id = this.parametros.casoId;
        casoReducao.Status = CasePickListsValues.FINALIZADO;
        casoReducao.Assinatura__c = this.parametros.assinaturaId;
        casoReducao.Credito__c = this.creditoInicial;
        casoReducao.Multa_nao_compensatoria__c = this.parametros.multaNaoCompensatoria > 0 ? this.parametros.multaNaoCompensatoria : this.parametros.multaNaoCompensatoriaIsentada;
        casoReducao.Multa_por_permanencia_minima__c = this.parametros.multaPermanenciaMinima;
        casoReducao.Saldo_Final__c = this.parametros.novoValorTotal;
        casoReducao.DiariasAlteradas__c = this.parametros.diariasAlteradas;
        casoReducao.TipoDeManutencao__c = this.parametros.tipoReducao;
        update casoReducao;
    }

    // *Alteramos o valor do campo SBQQ__PreserveBundleStructureUponRenewals__c para permitir realizar a atualização da Assinatura
    private void permitirAlterarEstruturaDePacote(List<Contract> contratos) {

        for (Contract contrato : contratos) {
            contrato.SBQQ__PreserveBundleStructureUponRenewals__c = false;
        }
        
        contractRepo.atualizar(contratos);
    }

    private Boolean temValorDeMulta() {
        return this.parametros.multa() > 0;
    }

    private void atualizarDescontosRetencao(SBQQ__Subscription__c assinatura) {
        List<Item_de_manutencao__c> descontosRetencao = this.itemDeManutRepo.obterDescontosDeRetencaoDaAssinatura(assinatura.Id);
        List<Item_de_manutencao__c> descontosRetencaoParaAtualizar = new List<Item_de_manutencao__c>();

        for (Item_de_manutencao__c desconto : descontosRetencao) {
            Decimal valorUtilizado = desconto.ValorUtilizado__c ?? 0;
            Decimal novoValorTotal = obterValorMensalVindi(assinatura) * (desconto.ValorPercentual__c / 100) * desconto.CiclosRestantes__c;
            desconto.ValorTotal__c = novoValorTotal + valorUtilizado;
            desconto.Valor__c = desconto.ValorTotal__c / desconto.CiclosTotais__c;
            descontosRetencaoParaAtualizar.add(desconto);
        }

        if (!descontosRetencaoParaAtualizar.isEmpty()) this.itemDeManutRepo.atualizar(descontosRetencaoParaAtualizar);
    }

    private Decimal obterValorMensalVindi(SBQQ__Subscription__c assinatura) {
        return (assinatura.SBQQ__NetPrice__c / assinatura.SBQQ__OriginalQuoteLine__r.CiclosDePagamento__c).setScale(2, RoundingMode.DOWN) * this.parametros.novaQuantidadeDiarias();
    }

    private void atualizarAssinatura(SBQQ__Subscription__c assinatura, SBQQ__Subscription__c assinaturaFutura){

<<<<<<< HEAD
        Decimal preco = new PricebookEntryRepository().obterPor(assinatura.SBQQ__QuoteLine__r.SBQQ__PricebookEntryId__c).UnitPrice;
=======
>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65
        List<SBQQ__Subscription__c> assinaturasAtualizar = new List<SBQQ__Subscription__c>();

        if (this.parametros.tipoReducao != REDUCAO_TEMPORARIA) {
            assinatura.SBQQ__RenewalQuantity__c = this.parametros.novaQuantidadeDiarias();
        }

        List<SBQQ__Subscription__c> assinaturas = new List<SBQQ__Subscription__c>{assinatura};
        if (this.parametros.tipoReducao != REDUCAO_TEMPORARIA && assinaturaFutura != null) assinaturas.add(assinaturaFutura);

        for (SBQQ__Subscription__c sub : assinaturas) {
            sub.SBQQ__Quantity__c = this.parametros.novaQuantidadeDiarias();
<<<<<<< HEAD
            sub.SBQQ__ListPrice__c = preco;
            sub.SBQQ__SpecialPrice__c = preco;
            sub.SBQQ__RegularPrice__c = preco;
=======
>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65
            sub.SBQQ__CustomerPrice__c = sub.SBQQ__NetPrice__c;
            sub.QuoteLineAnterior__c = sub.Id == assinatura.Id ? this.quoteLineAtualId : sub.SBQQ__QuoteLine__c;
            sub.SBQQ__QuoteLine__c = sub.Id == assinatura.Id ? this.linhaAtualId : this.linhaFuturaId;
            sub.DiariasNaoUtilizadas__c = diariasNaoUtilizadas();
            assinaturasAtualizar.add(sub);
        }       
        
        subscriptionRepo.atualizar(assinaturasAtualizar);
    }

    private Integer diariasNaoUtilizadas() {
        List<String> assetStatus = new List<String> { AssetPickListsValues.DISPONIVEL, AssetPickListsValues.INDISPONIVEL };
        List<Asset> assets = this.assetRepo.obterPor(this.parametros.assinaturaId, assetStatus, parametros.diariasContratadas);
        return assets.size();
    }

    private void cancelarAssets(SBQQ__Subscription__c assinaturaFutura) {
        List<String> assetStatus = new List<String>();
        
        // se for uma redução vinda da aprovação, atualiza os ativos com status EM PROCESSAMENTO, se não atualiza os status DISPONIVEL e INDISPONIVEL.
        if (this.parametros.processoAprovacao) { assetStatus = new List<String> { AssetPickListsValues.EM_PROCESSAMENTO }; }
        else { assetStatus = new List<String> { AssetPickListsValues.DISPONIVEL, AssetPickListsValues.INDISPONIVEL }; }

        List<Asset> assets = this.assetRepo.obterPorManutencaoTemporaria(this.parametros.assinaturaId, assetStatus, this.parametros.diariasAlteradas);

        if (this.parametros.tipoReducao != REDUCAO_TEMPORARIA && assinaturaFutura != null) assets.addAll(this.assetRepo.obterPorManutencaoTemporaria(assinaturaFutura.Id, assetStatus, this.parametros.diariasAlteradas));

        List<Asset> ativosParaAtualizar = new List<Asset>();

        for (Asset asset : assets) {
            Asset ativo = new Asset();
            ativo.Id = asset.Id;
            ativo.Status = AssetPickListsValues.CANCELADO_POR_REDUCAO;
            if (this.parametros.tipoReducao == REDUCAO_TEMPORARIA) { ativo.Manutencao_temporaria__c = true; }
            ativosParaAtualizar.add(ativo);
        }

        this.assetRepo.atualizar(ativosParaAtualizar);
    }

    private void criarCotacao(SBQQ__Subscription__c assinatura, SBQQ__Subscription__c assinaturaFutura) {

        List<SBQQ__Subscription__c> assinaturas = new List<SBQQ__Subscription__c>{assinatura};
        if (this.parametros.tipoReducao != REDUCAO_TEMPORARIA && assinaturaFutura != null) assinaturas.add(assinaturaFutura);

        List<SBQQ__Quote__c> cotacoes = new List<SBQQ__Quote__c>();
        List<SBQQ__QuoteLine__c> linhasDeCotacao = new List<SBQQ__QuoteLine__c>();
        Id pricebookPadraoId = this.pricebookRepo.obterPricebookPadrao().Id;

        Id contaId;

        for (SBQQ__Subscription__c sub : assinaturas) {

            contaId = sub.SBQQ__Account__c;

            SBQQ__Quote__c cotacao = new SBQQ__Quote__c();
            cotacao.SBQQ__PricebookId__c = pricebookPadraoId;
            cotacao.SBQQ__Account__c = sub.SBQQ__Account__c;
            cotacao.SBQQ__StartDate__c = Date.today();
            cotacao.SBQQ__SubscriptionTerm__c = this.parametros.totalCiclos;
            cotacao.SBQQ__Type__c = REDUCAO;
            cotacao.CasoManutencao__c = this.parametros.casoId;
            cotacao.SBQQ__Status__c = QuotePickListsValues.DRAFT;
            cotacao.CotacaoFutura__c = sub.Id != assinatura.Id ? true : false; 
            this.quoteRepo.cadastrar(cotacao);
        }

        List<SBQQ__Quote__c> cotacoesCriadas = this.quoteRepo.obterCotacoesPorCasoDeManutencao(this.parametros.casoId, contaId);
        SBQQ__Quote__c cotacao = new SBQQ__Quote__c();
        SBQQ__Quote__c cotacaoFutura = new SBQQ__Quote__c();
        List<String> cotacoesIds = new List<String>();

        for (SBQQ__Quote__c cotacaoLoop : cotacoesCriadas) {

            cotacoesIds.add(cotacaoLoop.Id);

            if(cotacaoLoop.CotacaoFutura__c){
                cotacaoFutura = cotacaoLoop;
            }else {
                cotacao = cotacaoLoop;
            }
        }

        for (SBQQ__Subscription__c sub : assinaturas){            

            SBQQ__QuoteLine__c linha = new SBQQ__QuoteLine__c();
            linha.SBQQ__PricebookEntryId__c = sub.SBQQ__QuoteLine__r.SBQQ__PricebookEntryId__c;
            linha.SBQQ__Quote__c = sub.Id != assinatura.Id ? cotacaoFutura.Id : cotacao.Id;
            linha.SBQQ__Product__c = sub.SBQQ__ProductId__c;
            linha.SBQQ__DefaultSubscriptionTerm__c = this.parametros.totalCiclos;
            linha.IdVindiItemAssinatura__c = sub.SBQQ__QuoteLine__r.IdVindiItemAssinatura__c;
            linha.IdVindiItemAssinaturaDesconto__c = sub.SBQQ__QuoteLine__r.IdVindiItemAssinaturaDesconto__c;
            linha.DocEntry__c = sub.SBQQ__QuoteLine__r.DocEntry__c;
            linha.DocNum__c = sub.SBQQ__QuoteLine__r.DocNum__c;
            linha.TransNum__c = sub.SBQQ__QuoteLine__r.TransNum__c;
            linha.SBQQ__Number__c = 1;
            linha.SBQQ__Quantity__c = this.parametros.novaQuantidadeDiarias();
<<<<<<< HEAD
=======
            linha.SBQQ__ListPrice__c = sub.SBQQ__QuoteLine__r.SBQQ__ListPrice__c;
            linha.SBQQ__NetPrice__c = sub.SBQQ__QuoteLine__r.SBQQ__NetPrice__c;
>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65
            linhasDeCotacao.add(linha);

        }

        this.quoteLineRepo.cadastrar(linhasDeCotacao);

        List<SBQQ__QuoteLine__c> linhasCriadas = this.quoteLineRepo.obterPorCotacao(cotacoesIds);

        for (SBQQ__QuoteLine__c linha : linhasCriadas) {

            if(linha.SBQQ__Quote__r.CotacaoFutura__c){
                this.linhaFuturaId = linha.Id;
            }else {
                this.linhaAtualId = linha.Id;
            }
        }
    }

    private Resgate_de_Credito__c gerarResgateCredito(Id tipoDeRegistroId, Id cartaCreditoId, Id resgateId, Id contaId, Decimal valor) {
        return new Resgate_de_Credito__c(
            RecordTypeId = tipoDeRegistroId,
            Carta_de_credito__c = cartaCreditoId,
            Resgate__c = resgateId,
            Conta__c = contaId,
            Valor_resgatado__c = valor
        );
    }

    public class ParametroProcesso {
        public String assinaturaId {get; set;}
        public Integer diariasContratadas {get; set;}
        public Integer diariasAlteradas {get; set;}
        public Decimal multaNaoCompensatoria {get; set;}
        public Decimal multaNaoCompensatoriaIsentada {get; set;}
        public Decimal multaPermanenciaMinima {get; set;}
        public Decimal credito {get; set;}
        public Integer totalCiclos {get; set;}
        public Integer cicloAtual {get; set;}
        public Decimal novoValorTotal {get; set;}
        public Decimal novaMensalidade {get; set;}
        public String casoId {get; set;}
        public String tipoReducao {get; set;}
        public Boolean processoAprovacao {get; set;}
        public Decimal valorPago { get; set; }
        public Integer ciclosPagos { get; set; }

        public Integer novaQuantidadeDiarias(){
            return diariasContratadas - diariasAlteradas;
        }

        public Decimal multa() {
            return multaNaoCompensatoria + multaPermanenciaMinima;
        }

        public Integer ciclosRestantes(){
            return totalCiclos - cicloAtual;
        }
    }
}