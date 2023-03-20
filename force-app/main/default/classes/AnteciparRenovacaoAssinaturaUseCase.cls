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

    public Saida executar() {
        Account conta = this.accountRepo.obterPorId(this.caso.AccountId);
        Pricebook2 pricebook = this.pricebookRepo.obterPricebookDeRenovacao();
        Contact contato = this.contactRepo.obterContatoPrincipalDa(conta);

        Savepoint sp = Database.setSavepoint();
        try {
            Opportunity oportunidade = criarOportunidade(conta, contato, pricebook);
            SBQQ__Quote__c cotacao = criarCotacao(conta, contato, oportunidade, pricebook);
            criarLinhaDeCotacao(cotacao);
            aprovarCotacao(cotacao, oportunidade.Id);

            atualizarCaso();

            return montarSaida(conta, oportunidade);
        }
        catch (Exception ex) {
            Database.rollback(sp);
            throw ex;
        }
    }

    private Saida montarSaida(Account conta, Opportunity oportunidade) {
        Saida saida = new Saida();
        System.debug('Valor líquido da assinatura >>> ' + this.assinatura.SBQQ__NetPrice__c);
        System.debug('Limite de crédito disponível na conta >>> ' + conta.Limite_Credito_Disponivel__c);
        saida.limiteCreditoSuficiente = conta.Limite_Credito_Disponivel__c >= this.assinatura.SBQQ__NetPrice__c;
        System.debug('Limite de crédito suficiente? ' + saida.limiteCreditoSuficiente);
        saida.oportunidadeId = oportunidade.Id;
        return saida;
    }

    /* private void atualizarContratoFilho(){
        Contract contrato = this.contractRepo.obterPor(this.assinatura.SBQQ__Contract__c);
        contrato.SBQQ__PreserveBundleStructureUponRenewals__c = false;
        this.contractRepo.atualizar(contrato);
    } */
    
    private Opportunity criarOportunidade(Account conta, Contact contato, Pricebook2 pricebook) {
        Opportunity oportunidade = new Opportunity();

        oportunidade.AccountId = conta.Id;
        oportunidade.ContactId = contato.Id;
        oportunidade.CPF__c = conta.Numero_do_Documento_1__c;
        oportunidade.CloseDate = Date.today();
        oportunidade.Name = '(' + OpportunityPickListsValues.ANTECIPACAO_RENOVACAO + ') ' + conta.Name;
        oportunidade.Origem_da_Oportunidade__c = OpportunityPickListsValues.CENTRAL_ATENDIMENTO_RECEPTIVO;
        oportunidade.Pricebook2Id = pricebook.Id;
        oportunidade.RecordTypeId = ConfiguracaoEmpresaUtils.PADRAO_RT;
        oportunidade.StageName = OpportunityPickListsValues.COTACAO_CRIADA;
        oportunidade.Tipo_da_Oportunidade__c = OpportunityPickListsValues.ANTECIPACAO_RENOVACAO;
        oportunidade.Bypass_Validacao__c = true;
        oportunidade.Data_de_Vencimento__c = String.valueOf(Date.today().addYears(1));
        oportunidade.Forma_de_Pagamento__c = OpportunityPickListsValues.CARTAO_CREDITO;
        oportunidade.Assinatura_para_Antecipacao_de_Renovacao__c = this.assinatura.Id;

        this.opportunityRepo.cadastrar(oportunidade);

        return oportunidade;
    }

    private SBQQ__Quote__c criarCotacao(Account conta, Contact contato, Opportunity oportunidade, Pricebook2 pricebook) {
        SBQQ__Quote__c cotacao = new SBQQ__Quote__c();

        cotacao.SBQQ__Account__c = conta.Id;
        cotacao.SBQQ__Opportunity2__c = oportunidade.Id;
        cotacao.SBQQ__PriceBook__c = pricebook.Id;
        cotacao.SBQQ__PricebookId__c = pricebook.Id;
        cotacao.SBQQ__PrimaryContact__c = contato.Id;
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

    private void aprovarCotacao(SBQQ__Quote__c cotacao, Id oportunidadeId) {
        cotacao = this.quoteRepo.obterPorId(cotacao.Id);
        cotacao.SBQQ__Status__c = QuotePickListsValues.APROVADA;
        cotacao.SBQQ__Primary__c = true;
        cotacao.SBQQ__Opportunity2__c = oportunidadeId;
        System.debug('Cotação antes de atualizar >>> ' + cotacao.SBQQ__Status__c);
        
        this.quoteRepo.atualizar(cotacao);
        cotacao = this.quoteRepo.obterPorId(cotacao.Id);
        System.debug('Cotação depois de atualizar >>> ' + cotacao.SBQQ__Status__c);
    }

   /*  private void atualizarAssinatura() {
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
    } */

    private void atualizarCaso() {
        this.caso.Assinatura__c = this.assinatura.Id;
        this.caso.Status = CasePickListsValues.FINALIZADO;

        this.caseRepo.atualizar(this.caso);
    }

    public class Saida {
        public Boolean limiteCreditoSuficiente;
        public Id oportunidadeId;
    }
}