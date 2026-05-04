/**
 * Classe mãe utilizada para centralizar o processo de Upgrade de Plano oriundo do console e da comunidade.
 * As classes filhas dessa classe são UpgradePlanoComunidadeUseCase e UpgradePlanoConsoleUseCase.
 * Autor: Leonardo Barão
 * Data: 28/01/2025
 */
global abstract class UpgradePlanoAbstract {
    protected Log log;

    protected UpgradePlanoParametros parametros;

    protected PricebookEntry novoPlanoUpgrade;
    protected Opportunity oportunidadeUpgrade;
    protected SBQQ__Subscription__c assinaturaAtual;
    protected SBQQ__Quote__c cotacaoUpgrade;
    protected Case casoUpgrade;
    protected Contact contatoPrincipal;
    protected Contrato_Pai__c contratoPai;

    protected ContactRepository contactRepo;
    protected ProductRepository productRepo;
    protected QuoteRepository quoteRepo;
    protected QuoteLineRepository quoteLineRepo;
    protected SubscriptionRepository subRepo;
    protected CaseRepository caseRepo;
    protected CartaDeCreditoRepository cartaDeCreditoRepo;
    protected ResgateRepository resgateRepo;
    protected ResgateDeCreditoRepository resgateDeCredRepo;
    protected ItemDeManutencaoRepository itemDeManutRepo;
    protected PricebookEntryRepository pbEntryRepo;
    protected ContratoPaiRepository contratoPaiRepo;
    protected OpportunityRepository oppRepo;

    public UpgradePlanoAbstract(UpgradePlanoParametros parametros) {
        this.parametros = parametros;
        this.log = new Log();

        this.contactRepo = new ContactRepository();
        this.productRepo = new ProductRepository();
        this.quoteRepo = new QuoteRepository();
        this.quoteLineRepo = new QuoteLineRepository();
        this.subRepo = new SubscriptionRepository();
        this.caseRepo = new CaseRepository();
        this.cartaDeCreditoRepo = new CartaDeCreditoRepository();
        this.resgateRepo = new ResgateRepository();
        this.resgateDeCredRepo = new ResgateDeCreditoRepository();
        this.itemDeManutRepo = new ItemDeManutencaoRepository();
        this.pbEntryRepo = new PricebookEntryRepository();
        this.contratoPaiRepo = new ContratoPaiRepository();
        this.oppRepo = new OpportunityRepository();
    }

    global abstract void executar();

    protected void obterObjetos() {
        this.assinaturaAtual = this.subRepo.obterPorId(this.parametros.assinaturaId);

        if (String.isNotEmpty(this.parametros.casoId))
            this.casoUpgrade = this.caseRepo.obterPorId(this.parametros.casoId);

        PricebookEntry pb = this.pbEntryRepo.obterPor(this.parametros.novoPlanoId);
        this.novoPlanoUpgrade = pb != null ? pb : new PricebookEntry();

        Contact contato = this.contactRepo.obterContatoPrincipalDa(this.parametros.contaId);
        this.contatoPrincipal = contato != null ? contato : new Contact();

        this.contratoPai = this.contratoPaiRepo.obterPor(this.parametros.contaId);
    }

    protected void sinalizarAtivosEmProcessamento() {
        AssetRepository assetRepo = new AssetRepository();

        List<String> assetStatus = new List<String> { AssetPickListsValues.DISPONIVEL, AssetPickListsValues.INDISPONIVEL };
        List<Asset> assetsUpgrade =  assetRepo.obterPorManutencaoTemporaria(this.assinaturaAtual.Id, assetStatus, (Integer) this.parametros.quantidadeDiariasUpgrade);
        for (Asset assetParaUpgrade : assetsUpgrade) {
            assetParaUpgrade.Status = AssetPickListsValues.EM_PROCESSAMENTO;
        }

        assetRepo.atualizar(assetsUpgrade);
    }

    protected void criarOportunidade(Boolean comunidade) {
        Opportunity opp = new Opportunity();

        opp.AccountId = this.parametros.contaId;
        opp.Assinatura_Para_Renovacao_Escolhida__c = this.parametros.assinaturaEscolhida;
        opp.Assinatura_para_Upgrade__c = this.assinaturaAtual.Id;
        opp.Bypass_Validacao__c = true;
        opp.Carencia__c = this.contratoPai.Carencia__c;
        opp.CloseDate = Date.today();
        opp.ContactId = this.contatoPrincipal.Id;
        opp.Credito_de_Upgrade__c = this.parametros.credito;
        opp.Forma_de_Pagamento__c = this.contratoPai.Forma_Pagamento__c;
        opp.Name = '(Upgrade de plano) ' + this.contatoPrincipal.Account.Name;
        opp.StageName = OpportunityPickListsValues.OPORTUNIDADE_NOVA;
        opp.Tipo_da_Oportunidade__c = OpportunityPickListsValues.UPGRADE_PLANO;
        opp.Origem_da_Oportunidade__c = comunidade ? OpportunityPickListsValues.COMUNIDADE : OpportunityPickListsValues.CENTRAL_ATENDIMENTO_RECEPTIVO;
        opp.Caso_de_Upgrade__c = this.casoUpgrade.Id;

        this.oportunidadeUpgrade = (Opportunity) this.oppRepo.cadastrar(opp);
    }

    protected void criarCotacao() {
        SBQQ__Quote__c cot = new SBQQ__Quote__c();

        cot.Cliente_deseja_ser_fidelizado__c = true;
        cot.SBQQ__Primary__c = true;
        cot.SBQQ__Account__c = this.parametros.contaId;
        cot.SBQQ__Opportunity2__c = this.oportunidadeUpgrade.Id;
        cot.SBQQ__PriceBook__c = this.novoPlanoUpgrade.Pricebook2Id;
        cot.SBQQ__PricebookId__c = this.novoPlanoUpgrade.Pricebook2Id;
        cot.SBQQ__PrimaryContact__c = this.contatoPrincipal.Id;
        cot.SBQQ__StartDate__c = Date.today();
        cot.SBQQ__Type__c = QuotePickListsValues.UPGRADE;
        cot.SBQQ__Status__c = QuotePickListsValues.DRAFT;

        this.cotacaoUpgrade = (SBQQ__Quote__c) this.quoteRepo.cadastrar(cot);
    }

    protected void criarLinhasDeCotacao() {
        List<SBQQ__QuoteLine__c> linhasCotacao = new List<SBQQ__QuoteLine__c>();

        SBQQ__QuoteLine__c linhaProdutoNovo = new SBQQ__QuoteLine__c(
            SBQQ__DefaultSubscriptionTerm__c = this.parametros.totalCiclos - this.parametros.cicloAtual,
            SBQQ__Number__c = 1,
            SBQQ__PricebookEntryId__c = this.parametros.novoPlanoId,
            SBQQ__Product__c = this.novoPlanoUpgrade.Product2Id,
            SBQQ__Quantity__c = this.parametros.quantidadeDiariasUpgrade,
            SBQQ__Quote__c = this.cotacaoUpgrade.Id,
            IdVindiItemAssinaturaDesconto__c = this.assinaturaAtual.SBQQ__QuoteLine__r.IdVindiItemAssinaturaDesconto__c
        );
        linhasCotacao.add(linhaProdutoNovo);

        SBQQ__QuoteLine__c linhaPlanoAtual = new SBQQ__QuoteLine__c(
            SBQQ__DefaultSubscriptionTerm__c = this.assinaturaAtual.SBQQ__OriginalQuoteLine__r.CiclosDePagamento__c,
            SBQQ__Number__c = 2,
            SBQQ__Product__c = this.assinaturaAtual.SBQQ__Product__c,
            SBQQ__Quantity__c = this.parametros.diariasRestantesContratadasDoPlanoAtual,
<<<<<<< HEAD
            SBQQ__ListPrice__c = this.assinaturaAtual.SBQQ__ListPrice__c,
            SBQQ__NetPrice__c = this.assinaturaAtual.SBQQ__NetPrice__c,
=======
            SBQQ__ListPrice__c = this.assinaturaAtual.SBQQ__QuoteLine__r.SBQQ__ListPrice__c,
            SBQQ__NetPrice__c = this.assinaturaAtual.SBQQ__QuoteLine__r.SBQQ__NetPrice__c,
>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65
            SBQQ__Quote__c = this.cotacaoUpgrade.Id,
            IdVindiItemAssinatura__c = this.assinaturaAtual.SBQQ__QuoteLine__r.IdVindiItemAssinatura__c,
            DocEntry__c = this.assinaturaAtual.SBQQ__QuoteLine__r.DocEntry__c,
            DocNum__c = this.assinaturaAtual.SBQQ__QuoteLine__r.DocNum__c,
            TransNum__c = this.assinaturaAtual.SBQQ__QuoteLine__r.TransNum__c
        );
        linhasCotacao.add(linhaPlanoAtual);

        this.quoteLineRepo.cadastrar(linhasCotacao);
    }

    global class UpgradePlanoParametros {
        global String assinaturaId { get; set; }
        global String casoId { get; set; }
        global String novoPlanoId { get; set; }
        global String contaId { get; set; }
        global Decimal credito { get; set; }
        global Decimal totalCiclos { get; set; }
        global Decimal cicloAtual { get; set; }
        global Decimal mensalidadePlanoUpgrade { get; set; }
        global Integer quantidadeDiariasUpgrade { get; set; }
        global Integer diariasRestantesContratadasDoPlanoAtual { get; set; }
        global String assinaturaEscolhida { get;set; }
    }
}