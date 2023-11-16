public class  AdicaoDiariasCommunityUseCase implements IAdicaoDiariasCommunityUseCase {
    AdicaoDiariasCommunityParametros input;
    OpportunityRepository oppRepo;
    ContactRepository contatoRepo;
    AccountRepository accountRepo;
    QuoteRepository quoteRepo;
    QuoteLineRepository quoteLineRepo;
    ProtocoloRepository protocoloRepo;
    AdministracaodeAssuntosRepository admRepo;
    CaseRepository caseRepo;
    ContratoPaiRepository contratoPaiRepo;
    CupomRepository cupomRepo;
    AdicaoDiariasCommunityCallOut adicaoDiariasCommunityCallOut;
    Log log = new Log();
    Contact contatoPrincipal;
    Cupom__c cupom;

    public AdicaoDiariasCommunityUseCase(AdicaoDiariasCommunityParametros input) {
        this.input = input;
        this.oppRepo = new OpportunityRepository();
        this.contatoRepo = new ContactRepository();
        this.accountRepo = new AccountRepository();
        this.quoteRepo = new QuoteRepository();
        this.quoteLineRepo = new QuoteLineRepository();
        this.protocoloRepo = new ProtocoloRepository();
        this.admRepo = new AdministracaodeAssuntosRepository();
        this.caseRepo = new CaseRepository();
        this.contratoPaiRepo = new ContratoPaiRepository();
        this.cupomRepo = new CupomRepository();
        this.adicaoDiariasCommunityCallOut = new AdicaoDiariasCommunityCallOut(log);
    }

    public void continuarProcessosSalesforce() {
        Savepoint sp = Database.setSavepoint();
        try {
            atualizarObjetoCupom();
            Contrato_Pai__c contratoPai = obterContratoPai();
            Opportunity oportunidadeAdicaoDiaria = criarOportunidadeDeAdicao(contratoPai);
            SBQQ__Quote__c cotacao = criarCotacao(oportunidadeAdicaoDiaria);
            criarLinhaDeCotacao(cotacao);
            criarCaso();
            aprovarCotacao(cotacao);
        }catch(Exception ex) {
            Database.rollback(sp);
            throw ex;
        }
    }

    public void iniciarProcessosPorIntegracao() {
        this.adicaoDiariasCommunityCallOut.adicionar(this.input);
        this.log.salvar();
    }

    private void aprovarCotacao(SBQQ__Quote__c cotacao) {
        cotacao.SBQQ__Status__c = QuotePickListsValues.APROVADA;
        cotacao.SBQQ__Primary__c = true;
        this.quoteRepo.atualizar(cotacao);
    }

    private void criarCaso() {
        Protocolo__c protocolo = criarProtocolo();
        Administracao_de_Assuntos__c assunto = this.admRepo.obterPorIdExterno(IdExternoDeAdministracaodeAssuntos.ADICAO_DIARIAS);

        Case caso = new CaseFactory().criarCasoDeAtendimento(this.input.contaId, protocolo.Id, assunto.Id);
        caso.Origin = CasePickListsValues.PORTAL_CLIENTE;
        this.caseRepo.cadastrar(caso);
    }

    private Protocolo__c criarProtocolo() {
        Id contaId = this.input.contaId;
        Id contatoId = obterContatoPrincipal();
        String origem = ProtocoloPicklistsValues.PORTAL_DO_CLIENTE;

       Protocolo__c protocolo = new ProtocoloFactory().criarProtocolo(contaId, contatoId, origem);
       return (Protocolo__c)this.protocoloRepo.cadastrar(protocolo);
    }

    private void criarLinhaDeCotacao(SBQQ__Quote__c cotacao) {
        SBQQ__QuoteLine__c linha = new SBQQ__QuoteLine__c();
        linha.SBQQ__Product__c = this.input.produtoId;
        linha.SBQQ__Quantity__c = Decimal.valueOf(this.input.quantidadeDiariasContratadas);
        linha.SBQQ__Quote__c = cotacao.Id;
        linha.SBQQ__Discount__c = this.cupom != null ? this.cupom.Qntde_desconto__c : 0;
        this.quoteLineRepo.cadastrar(linha);
    }

    private SBQQ__Quote__c criarCotacao(Opportunity oportunidade) {
        SBQQ__Quote__c cotacao = new SBQQ__Quote__c();
        cotacao.SBQQ__Opportunity2__c = oportunidade.Id;
        cotacao.SBQQ__PriceBook__c = this.input.pricebookId;
        cotacao.SBQQ__PricebookId__c = this.input.pricebookId;
        cotacao.SBQQ__Primary__c = true;
        cotacao.SBQQ__StartDate__c = Date.today();
        cotacao.Cupom__c = String.isNotEmpty(this.input.cupomId) ? this.input.cupomId : null;
        return (SBQQ__Quote__c)this.quoteRepo.cadastrar(cotacao);
    }

    private Opportunity criarOportunidadeDeAdicao(Contrato_Pai__c contratoPai) {
        Opportunity opp = new Opportunity();
        opp.AccountId = this.input.contaId;
        opp.ByPass_Validacao__c = true;
        opp.Carencia__c = contratoPai.Carencia__c;
        opp.CloseDate = Date.today();
        opp.ContactId = obterContatoPrincipal();
        opp.Data_de_Vencimento__c = contratoPai.Data_Vencimento__c != null ? String.valueOf(contratoPai.Data_Vencimento__c) : null;
        opp.Forma_de_Pagamento__c = contratoPai.Forma_Pagamento__c;
        Account conta = obterConta();
        opp.Name = '(Adicão de diárias) ' + conta.Name;
        opp.Origem_da_Oportunidade__c = OpportunityPickListsValues.COMUNIDADE;
        opp.Tipo_da_Oportunidade__c = OpportunityPickListsValues.ADESAO_DIARIAS;
        opp.StageName = OpportunityPickListsValues.NEGOCIACAO;
        opp.CiclosDePagamento__c = this.input.ciclosPagamento;
        return (Opportunity)this.oppRepo.cadastrar(opp);
    }

    private Contrato_Pai__c obterContratoPai(){
        return this.contratoPaiRepo.obterPor(this.input.contaId);
    }

    private Id obterContatoPrincipal() {
        if(this.contatoPrincipal != null)
            return this.contatoPrincipal.Id;

        this.contatoPrincipal = this.contatoRepo.obterContatoPrincipalDa(new Account(Id = this.input.contaId));
        return this.contatoPrincipal.Id;
    }

    private Account obterConta(){
        return this.accountRepo.obterPorId(this.input.contaId);
    }

    private void atualizarObjetoCupom() {
        if (String.isNotEmpty(this.input.cupomId)) {
            this.cupom = this.cupomRepo.obterCupomPorId(this.input.cupomId);
        }
    }
}