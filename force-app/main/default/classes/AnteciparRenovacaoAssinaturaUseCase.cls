public class AnteciparRenovacaoAssinaturaUseCase {

    SBQQ__Subscription__c assinatura;
    Case caso;
    String pricebookEntryId;
    Boolean adimplente;

    ContractRepository contractRepo;
    AccountRepository accountRepo;
    SubscriptionRepository subscriptionRepo;
    CaseRepository caseRepo;
    OpportunityRepository opportunityRepo;
    QuoteRepository quoteRepo;
    QuoteLineRepository quoteLineRepo;
    PricebookRepository pricebookRepo;
    ContactRepository contactRepo;

    public AnteciparRenovacaoAssinaturaUseCase(SBQQ__Subscription__c assinatura, Case caso, String pricebookEntryId, Boolean adimplente) {
        this.assinatura = assinatura;
        this.caso = caso;
        this.pricebookEntryId = pricebookEntryId;
        this.adimplente = adimplente;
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
        Decimal limiteDeCredito = conta.Limite_de_Credito__c;

        Savepoint sp = Database.setSavepoint();
        try {
            Opportunity oportunidade = criarOportunidade(conta, contato, pricebook);
            SBQQ__Quote__c cotacao = criarCotacao(conta, contato, oportunidade, pricebook);
            criarLinhaDeCotacao(cotacao);

            if(this.adimplente && !Test.isRunningTest()) sleep(2000); // Pausa de 2 segundo para tentar obter o resultado do CPQ durante a execução do Flow.
            SBQQ__Quote__c cotacaoComAmount = this.quoteRepo.obterPorId(cotacao.Id);

            if(deveAjustarLimite(conta, cotacaoComAmount)){
                limiteDeCredito = conta.Limite_de_Credito_Utilizado__c + (cotacaoComAmount.SBQQ__NetAmount__c > 0 ? cotacaoComAmount.SBQQ__NetAmount__c : this.assinatura.SBQQ__NetPrice__c);
                conta.Limite_de_Credito__c = limiteDeCredito;
                System.debug('Novo limite --> ' + limiteDeCredito + ' | limite antigo --> ' + conta.Limite_de_Credito_Utilizado__c + ' | Net Amount Cotacao --> ' + cotacaoComAmount.SBQQ__NetAmount__c);
                update conta;
            }

            aprovarCotacao(cotacaoComAmount, oportunidade.Id);

            atualizarCaso();

            return montarSaida(limiteDeCredito, oportunidade, cotacaoComAmount);
        }
        catch (Exception ex) {
            Database.rollback(sp);
            throw ex;
        }
    }

    private Saida montarSaida(Decimal limiteDeCredito, Opportunity oportunidade, SBQQ__Quote__c cotacao) {
        Saida saida = new Saida();
        saida.limiteCreditoSuficiente = limiteDeCredito >= (cotacao.SBQQ__NetAmount__c > 0 ? cotacao.SBQQ__NetAmount__c : this.assinatura.SBQQ__NetPrice__c);
        saida.oportunidadeId = oportunidade.Id;
        return saida;
    }

    private Opportunity criarOportunidade(Account conta, Contact contato, Pricebook2 pricebook) {
        Opportunity oportunidade = new Opportunity();

        oportunidade.AccountId = conta.Id;
        oportunidade.ContactId = contato.Id;
        oportunidade.CPF__c = conta.Numero_do_Documento_1__c;
        oportunidade.CloseDate = Date.today();
        oportunidade.Name = '(' + OpportunityPickListsValues.ANTECIPACAO_RENOVACAO + ') ' + conta.Name;
        oportunidade.Origem_da_Oportunidade__c = OpportunityPickListsValues.CENTRAL_ATENDIMENTO_RECEPTIVO;
        oportunidade.Pricebook2Id = pricebook.Id;
        oportunidade.RecordTypeId = OportunidadeTipoDeRegistro.PADRAO;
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
        cotacao.SBQQ__Status__c = QuotePickListsValues.APROVADA;
        cotacao.SBQQ__Primary__c = true;
        cotacao.SBQQ__Opportunity2__c = oportunidadeId;
        System.debug('Cotação antes de atualizar >>> ' + cotacao.SBQQ__Status__c);
        
        this.quoteRepo.atualizar(cotacao);
        cotacao = this.quoteRepo.obterPorId(cotacao.Id);
        System.debug('Cotação depois de atualizar >>> ' + cotacao.SBQQ__Status__c);
    }

    private void atualizarCaso() {
        this.caso.Assinatura__c = this.assinatura.Id;
        this.caso.Status = CasePickListsValues.FINALIZADO;

        this.caseRepo.atualizar(this.caso);
    }

    private Boolean deveAjustarLimite(Account conta, SBQQ__Quote__c cotacao){
        return (conta.Limite_Credito_Disponivel__c < cotacao.SBQQ__NetAmount__c) && this.adimplente;
    }

    private static void sleep(Integer milliseconds) {
        Long startTime = System.now().getTime();
        Long endTime = startTime + milliseconds;
        while (System.now().getTime() < endTime) {
            // Apenas espera enquanto o tempo atual é menor que o tempo final
        }
    }

    public class Saida {
        public Boolean limiteCreditoSuficiente;
        public Id oportunidadeId;
    }
}