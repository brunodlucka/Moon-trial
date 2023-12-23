/**
 * UseCase utilizada para persistência de dados no SF referente ao processo de upgrade de plano feito pela comunidade.
 * Autor: Leonardo Barão
 * Data: 22/12/2023
 */
public class UpgradePlanoCommunityUseCase {
    UpgradePlanoCommunityParametros parametros;
    Log log;

    /* objetos auxiliares */ 
    SBQQ__Subscription__c assinaturaSelecionada;
    Opportunity oportunidadeAdesao;
    Contact contatoPrincipal;
    Account contaUpgrade;
    PricebookEntry novoPlanoUpgrade;

    /* objetos criados */ 
    Opportunity oportunidadeUpgrade;
    SBQQ__Quote__c cotacaoUpgrade;
    SBQQ__QuoteLine__c linhaCotacaoUpgrade;
    Protocolo__c protocoloUpgrade;
    Case casoUpgrade;
    
    SubscriptionRepository subRepo;
    OpportunityRepository oppRepo;
    ContactRepository contatoRepo;
    AccountRepository accountRepo;
    QuoteRepository quoteRepo;
    QuoteLineRepository quoteLineRepo;
    ProtocoloRepository protocoloRepo;
    AdministracaodeAssuntosRepository admRepo;
    CaseRepository caseRepo;
    PricebookEntryRepository pbEntryRepo;

    UpgradePlanoCommunityCallout upgradePlanoCallout;

    public UpgradePlanoCommunityUseCase(UpgradePlanoCommunityParametros parametros) {
        this.parametros = parametros;
        this.log = new Log();

        this.upgradePlanoCallout = new UpgradePlanoCommunityCallout(this.log);
        this.subRepo = new SubscriptionRepository();
        this.oppRepo = new OpportunityRepository();
        this.contatoRepo = new ContactRepository();
        this.accountRepo = new AccountRepository();
        this.quoteRepo = new QuoteRepository();
        this.quoteLineRepo = new QuoteLineRepository();
        this.protocoloRepo = new ProtocoloRepository();
        this.admRepo = new AdministracaodeAssuntosRepository();
        this.caseRepo = new CaseRepository();
        this.pbEntryRepo = new PricebookEntryRepository();
    }

    public void executar() {
        Savepoint sp = Database.setSavepoint();
        try {
            realizarOperacoesSalesforce();
        } catch (Exception ex) {
            Database.rollback(sp);
            throw ex;
        }
    }

    public void iniciarProcessosPorIntegracao() {
        this.upgradePlanoCallout.upgrade(this.parametros);
    }

    private void realizarOperacoesSalesforce() {
        atualizarObjetosAuxiliares();

        criarProtocolo();
        criarCaso();
        criarOportunidade();
        criarCotacao();
        criarLinhaDeCotacao();
    }

    private void atualizarObjetosAuxiliares() {
        SBQQ__Subscription__c assinatura = this.subRepo.obterPorId(this.parametros.assinaturaId);
        this.assinaturaSelecionada = assinatura != null ? assinatura : new SBQQ__Subscription__c();

        List<Opportunity> oportunidades = this.oppRepo.obterPorTipo(this.parametros.contaId, new List<String> { OpportunityPickListsValues.ADESAO });
        this.oportunidadeAdesao = oportunidades.size() > 0 ? oportunidades[0] : new Opportunity();
        
        Account acc = this.accountRepo.obterPorId(this.parametros.contaId);
        this.contaUpgrade = acc != null ? acc : new Account();

        Contact contato = this.contatoRepo.obterContatoPrincipalDa(this.parametros.contaId);
        this.contatoPrincipal = contato != null ? contato : new Contact();

        PricebookEntry pb = this.pbEntryRepo.obterPor(this.parametros.novoPlanoId);
        this.novoPlanoUpgrade = pb != null ? pb : new PricebookEntry();
    }

    private void criarOportunidade() {
        Opportunity opp = new Opportunity();

        opp.AccountId = this.parametros.contaId;
        opp.Assinatura_Para_Renovacao_Escolhida__c = OpportunityPickListsValues.ASSINATURA_RENOVACAO_ESCOLHIDA_UPGRADE;
        opp.Assinatura_para_Upgrade__c = this.assinaturaSelecionada.Id;
        opp.Bypass_Validacao__c = true;
        opp.Carencia__c = this.oportunidadeAdesao.Carencia__c;
        opp.CloseDate = Date.today();
        opp.ContactId = this.contatoPrincipal.Id;
        opp.Credito_de_Upgrade__c = this.parametros.credito;
        opp.Forma_de_Pagamento__c = this.oportunidadeAdesao.Forma_de_Pagamento__c;
        opp.Name = '(Upgrade de plano) ' + this.contaUpgrade.Name;
        opp.StageName = OpportunityPickListsValues.OPORTUNIDADE_NOVA;
        opp.Tipo_da_Oportunidade__c = OpportunityPickListsValues.UPGRADE_PLANO;
        opp.Origem_da_Oportunidade__c = OpportunityPickListsValues.COMUNIDADE;
        opp.Caso_de_Upgrade__c = this.casoUpgrade.Id;

        this.oportunidadeUpgrade = (Opportunity) this.oppRepo.cadastrar(opp);
    }

    private void criarCotacao() {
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
        cot.SBQQ__Status__c = QuotePickListsValues.APROVADA;

        this.cotacaoUpgrade = (SBQQ__Quote__c) this.quoteRepo.cadastrar(cot);
    }

    private void criarLinhaDeCotacao() {
        SBQQ__QuoteLine__c linha = new SBQQ__QuoteLine__c();

        linha.SBQQ__AdditionalDiscountAmount__c = this.parametros.credito / this.assinaturaSelecionada.DiariasNaoUtilizadas__c;
        linha.SBQQ__DefaultSubscriptionTerm__c = this.parametros.totalCiclos - this.parametros.cicloAtual;
        linha.SBQQ__ListPrice__c = this.novoPlanoUpgrade.UnitPrice;
        linha.SBQQ__NetPrice__c = obterValorLiquidoUnitarioPlanoUpgrade();
        linha.SBQQ__Number__c = 1;
        linha.SBQQ__PricebookEntryId__c = this.parametros.novoPlanoId;
        linha.SBQQ__Product__c = this.novoPlanoUpgrade.Product2Id;
        linha.SBQQ__Quantity__c = this.assinaturaSelecionada.DiariasNaoUtilizadas__c;
        linha.SBQQ__Quote__c = this.cotacaoUpgrade.Id;

        this.linhaCotacaoUpgrade = (SBQQ__QuoteLine__c) this.quoteLineRepo.cadastrar(linha);
    }

    private void criarProtocolo() {
        Protocolo__c pr = new Protocolo__c();

        pr.Origem__c = ProtocoloPicklistsValues.PORTAL_DO_CLIENTE;
        pr.Conta__c = this.parametros.contaId;
        pr.Contato__c = this.contatoPrincipal.Id;

        this.protocoloUpgrade = (Protocolo__c) this.protocoloRepo.cadastrar(pr);
    }

    private void criarCaso() {
        Case caso = new Case();

        caso.Protocolo__c = this.protocoloUpgrade.Id;
        caso.Categoria__c = CasePickListsValues.SOLICITACAO;
        caso.Tema__c = 'Plano';
        caso.Tipo_de_atendimento__c = CasePickListsValues.RECEPTIVO;
        caso.Priority = CasePickListsValues.PRIORIDADE_MEDIA;
        caso.ContactId = this.contatoPrincipal.Id;
        caso.AccountId = this.parametros.contaId;
        caso.Assinatura__c = this.assinaturaSelecionada.Id;
        caso.Credito__c = this.parametros.credito;
        caso.Saldo_Final__c = this.parametros.credito;

        this.casoUpgrade = (Case) this.caseRepo.cadastrar(caso);
    }

    private Decimal obterValorLiquidoUnitarioPlanoUpgrade() {
        Decimal totalCiclosNovoPlano = this.parametros.totalCiclos - this.parametros.cicloAtual;
        return this.parametros.mensalidadePlanoUpgrade / this.assinaturaSelecionada.DiariasNaoUtilizadas__c * totalCiclosNovoPlano;
    }
}