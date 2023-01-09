public class AnteciparRenovacaoAssinaturaUseCase {

    SBQQ__Subscription__c assinatura;
    Case caso;
    String pricebookEntryId;

    ContractRepository contractRepo;
    AccountRepository accountRepo;
    SubscriptionRepository subscriptionRepo;
    CaseRepository caseRepo;
    OpportunityRepository opportunityRepo;
    QuoteRepository quoteRepo;
    QuoteLineRepository quoteLineRepo;
    PricebookRepository pricebookRepo;
    ContactRepository contactRepo;

    public AnteciparRenovacaoAssinaturaUseCase(SBQQ__Subscription__c assinatura, Case caso, String pricebookEntryId) {
        this.assinatura = assinatura;
        this.caso = caso;
        this.pricebookEntryId = pricebookEntryId;
        this.accountRepo = new AccountRepository();
        this.subscriptionRepo = new SubscriptionRepository();
        this.caseRepo = new CaseRepository();
        this.opportunityRepo = new OpportunityRepository();
        this.quoteRepo = new QuoteRepository();
        this.quoteLineRepo = new QuoteLineRepository();
        this.pricebookRepo = new PricebookRepository();
        this.contactRepo = new ContactRepository();
        this.contractRepo = new ContractRepository();
    }

    public void executar() {
        Savepoint sp = Database.setSavepoint();
        try {
            criarRegistros();
            atualizarRegistros();
        }
        catch (Exception ex) {
            Database.rollback(sp);
            throw ex;
        }
    }

    private void criarRegistros() {
        Account conta = this.accountRepo.obterPorId(this.caso.AccountId);
        Pricebook2 pricebook = this.pricebookRepo.obterPricebookDeRenovacao();

        Opportunity oportunidade = criarOportunidade(conta, pricebook);
        SBQQ__Quote__c cotacao = criarCotacao(conta, oportunidade, pricebook);
        criarLinhaDeCotacao(cotacao);
        aprovarCotacao(cotacao);
    }

    private void atualizarRegistros() {
        atualizarContratoFilho();
        atualizarAssinatura();
        atualizarCaso();        
    }

    private void atualizarContratoFilho(){
        Contract contrato = this.contractRepo.obterPor(this.assinatura.SBQQ__Contract__c);
        contrato.SBQQ__PreserveBundleStructureUponRenewals__c = false;
        this.contractRepo.atualizar(contrato);
    }
    
    private Opportunity criarOportunidade(Account conta, Pricebook2 pricebook) {
        Opportunity oportunidade = new Opportunity();

        oportunidade.AccountId = conta.Id;
        oportunidade.CPF__c = conta.Numero_do_Documento_1__c;
        oportunidade.CloseDate = Date.today();
        oportunidade.Name = '(' + OpportunityPickListsValues.ANTECIPACAO_RENOVACAO + ') ' + conta.Name;
        oportunidade.Origem_da_Oportunidade__c = OpportunityPickListsValues.CENTRAL_ATENDIMENTO_RECEPTIVO;
        oportunidade.Pricebook2Id = pricebook.Id;
        oportunidade.RecordTypeId = ConfiguracaoEmpresaUtils.PADRAO_RT;
        oportunidade.StageName = OpportunityPickListsValues.COTACAO_CRIADA;
        oportunidade.Tipo_da_Oportunidade__c = OpportunityPickListsValues.ANTECIPACAO_RENOVACAO;

        this.opportunityRepo.cadastrar(oportunidade);

        return oportunidade;
    }

    private SBQQ__Quote__c criarCotacao(Account conta, Opportunity oportunidade, Pricebook2 pricebook) {
        SBQQ__Quote__c cotacao = new SBQQ__Quote__c();

        cotacao.SBQQ__Account__c = conta.Id;
        cotacao.SBQQ__Opportunity2__c = oportunidade.Id;
        cotacao.SBQQ__PricebookId__c = pricebook.Id;
        cotacao.SBQQ__PrimaryContact__c = this.contactRepo.obterContatoPrincipalDa(conta).Id;
        cotacao.SBQQ__Primary__c = true;
        cotacao.SBQQ__StartDate__c = Date.today();
        cotacao.SBQQ__Status__c = QuotePickListsValues.DRAFT;
        cotacao.SBQQ__SubscriptionTerm__c = 12;
        cotacao.SBQQ__Type__c = OpportunityPickListsValues.ANTECIPACAO_RENOVACAO;

        this.quoteRepo.cadastrar(cotacao);

        return cotacao;
    }

    private void criarLinhaDeCotacao(SBQQ__Quote__c cotacao) {
        SBQQ__QuoteLine__c linha = new SBQQ__QuoteLine__c();

        linha.SBQQ__DefaultSubscriptionTerm__c = 12;
        linha.SBQQ__PricebookEntryId__c = this.pricebookEntryId;
        linha.SBQQ__PricingMethod__c = 'List';
        linha.SBQQ__Product__c = this.assinatura.SBQQ__Product__c;
        linha.SBQQ__Quantity__c = this.assinatura.SBQQ__RenewalQuantity__c;
        linha.SBQQ__Quote__c = cotacao.Id;
        linha.SBQQ__RenewedSubscription__c = this.assinatura.Id;
        linha.SBQQ__SubscriptionBase__c = 'List';
        linha.SBQQ__SubscriptionPricing__c = 'Fixed Price';
        linha.SBQQ__SubscriptionScope__c = 'Quote';

        this.quoteLineRepo.cadastrar(linha);
    }

    private void aprovarCotacao(SBQQ__Quote__c cotacao) {
        cotacao = this.quoteRepo.obterPorId(cotacao.Id);
        cotacao.SBQQ__Status__c = QuotePickListsValues.APROVADA;

        this.quoteRepo.atualizar(cotacao);
    }

    private void atualizarAssinatura() {
        this.assinatura.SBQQ__ProductSubscriptionType__c = SubscriptionPickListsValues.ONETIME;
        this.assinatura.SBQQ__SubscriptionType__c = SubscriptionPickListsValues.ONETIME;
        this.assinatura.SBQQ__RenewalQuantity__c = 0;
        this.assinatura.SBQQ__RenewedDate__c = Date.today();

        SBQQ.TriggerControl.disable(); //Desabilita as triggers padrao do CPQ que não temos acesso.
        try {
            this.subscriptionRepo.atualizar(this.assinatura);
        }
        catch(Exception ex) {
            SBQQ.TriggerControl.enable();
            throw ex;
        }
        SBQQ.TriggerControl.enable();
    }

    private void atualizarCaso() {
        this.caso.Assinatura__c = this.assinatura.Id;
        this.caso.Status = CasePickListsValues.FINALIZADO;

        this.caseRepo.atualizar(this.caso);
    }
}