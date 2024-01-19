/**
 * UseCase utilizada para persistência de dados no SF referente ao processo de upgrade de plano feito pela comunidade.
 * Autor: Leonardo Barão
 * Data: 22/12/2023
 */
public class UpgradePlanoCommunityUseCase {
    UpgradePlanoCommunityParametros parametros;
    Log log;

    StatusOportunidadeUpgradeEnum statusOpUpgrade;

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

    public String iniciarProcessosPorIntegracao() {
        String response = '';

        try {
            response = this.upgradePlanoCallout.upgrade(this.parametros);
        } catch (Exception ex) {
            response = StatusOportunidadeUpgradeEnum.ERRO.name();
            this.log = new Log();
            this.log.excecaoSemSalvar(ex);
            this.log.setContaId(this.parametros.contaId);
            this.log.salvar();
        }

        return response;
    }    

    public void executar() {
        try {
            realizarOperacoesSalesforce();
            atualizarRetornoStatusOportunidadeUpgrade();
        } catch (Exception e) {
            this.statusOpUpgrade = StatusOportunidadeUpgradeEnum.ERRO;
            throw e;
        }
    }

    private void realizarOperacoesSalesforce() {
        atualizarObjetosAuxiliares();

        if (clienteEstaEmProcessoDeMarcacaoDeReserva()) { 
            throw new GenericException('Não foi possível concluir o upgrade. Cliente está em processo de marcação de reserva.'); 
        }

        criarAtualizarObjetos();
    }

    private void atualizarRetornoStatusOportunidadeUpgrade() {
        if (obterValorLiquidoUnitarioPlanoUpgrade() <= this.contaUpgrade.Limite_Credito_Disponivel__c &&
            Date.today() <= this.contaUpgrade.Data_Ulitma_Analise_Credito__c.addYears(2)) { 
                this.statusOpUpgrade = StatusOportunidadeUpgradeEnum.FECHADO_GANHO;
        } else {
            this.statusOpUpgrade = StatusOportunidadeUpgradeEnum.ANALISE_CREDITO;
        }
    }

    private void atualizarObjetosAuxiliares() {
        SBQQ__Subscription__c assinatura = this.subRepo.obterPorId(this.parametros.assinaturaId);
        this.assinaturaSelecionada = assinatura != null ? assinatura : new SBQQ__Subscription__c();

        List<Opportunity> oportunidades = this.oppRepo.obterPorTipo(this.parametros.contaId, new List<String> { OpportunityPickListsValues.ADESAO });
        this.oportunidadeAdesao = oportunidades.size() > 0 ? oportunidades[0] : new Opportunity();

        Contact contato = this.contatoRepo.obterContatoPrincipalDa(this.parametros.contaId);
        this.contatoPrincipal = contato != null ? contato : new Contact();

        PricebookEntry pb = this.pbEntryRepo.obterPor(this.parametros.novoPlanoId);
        this.novoPlanoUpgrade = pb != null ? pb : new PricebookEntry();

        Account acc = this.accountRepo.obterPorId(this.parametros.contaId);
        this.contaUpgrade = acc != null ? acc : new Account();
    }

    private void criarAtualizarObjetos() {
        Savepoint sp = Database.setSavepoint();
        try {
            // future call
            cancelarAssinaturaAntiga(this.assinaturaSelecionada.Id, this.assinaturaSelecionada.DiariasUtilizadas__c, this.assinaturaSelecionada.DiariasNaoUtilizadas__c);            

            criarProtocolo();
            criarCaso();
            criarOportunidade();
            criarCotacao();
            criarLinhaDeCotacao();
        } catch (Exception ex) {
            Database.rollback(sp);
            throw ex;
        }
    }

    @future(callout=false)
    private static void cancelarAssinaturaAntiga(Id assinaturaId, Decimal diariasUtilizadas, Decimal diariasContratadas) {
        AssetRepository assetRepo = new AssetRepository();

        List<String> assetStatus = new List<String> { AssetPickListsValues.DISPONIVEL, AssetPickListsValues.INDISPONIVEL };
        List<Asset> assetsUpgrade =  assetRepo.obterPorManutencaoTemporaria(assinaturaId, assetStatus, (Integer) diariasContratadas);
        for (Asset assetParaUpgrade : assetsUpgrade) {
            assetParaUpgrade.Status = AssetPickListsValues.CANCELADO_POR_UPGRADE;
        }

        assetRepo.atualizar(assetsUpgrade);

        if (diariasUtilizadas == 0) {
            SBQQ__Subscription__c sub = new SBQQ__Subscription__c(Id = assinaturaId, Status__c = SubscriptionPickListsValues.CANCELADO_POR_UPGRADE);
            update sub;
        }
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
        caso.Tipo_de_atendimento__c = CasePickListsValues.RECEPTIVO;
        caso.Priority = CasePickListsValues.PRIORIDADE_MEDIA;
        caso.ContactId = this.contatoPrincipal.Id;
        caso.AccountId = this.parametros.contaId;
        caso.Assinatura__c = this.assinaturaSelecionada.Id;
        caso.Credito__c = this.parametros.credito;
        caso.Saldo_Final__c = this.parametros.credito;
        caso.RecordTypeId = CasoTipoDeRegistro.MANUTENCAO_ASSINATURA;

        Administracao_de_Assuntos__c admAssunto = this.admRepo.obterPorIdExterno('AS-0003');
        caso.Assunto__c = admAssunto?.Id != null ? admAssunto.Id : null;

        this.casoUpgrade = (Case) this.caseRepo.cadastrar(caso);
    }

    private void criarOportunidade() {
        Opportunity opp = new Opportunity();

        opp.AccountId = this.parametros.contaId;
        opp.Assinatura_Para_Renovacao_Escolhida__c = OpportunityPickListsValues.ASSINATURA_RENOVACAO_ESCOLHIDA_UPGRADE_DOWNGRADE;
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
        cot.SBQQ__Status__c = QuotePickListsValues.DRAFT;

        this.cotacaoUpgrade = (SBQQ__Quote__c) this.quoteRepo.cadastrar(cot);
    }

    private void criarLinhaDeCotacao() {
        SBQQ__QuoteLine__c linha = new SBQQ__QuoteLine__c();

        linha.SBQQ__AdditionalDiscountAmount__c = this.parametros.credito / this.assinaturaSelecionada.DiariasNaoUtilizadas__c;
        linha.SBQQ__DefaultSubscriptionTerm__c = this.parametros.totalCiclos - this.parametros.cicloAtual;
        linha.SBQQ__ListPrice__c = this.novoPlanoUpgrade.UnitPrice;
        linha.SBQQ__Number__c = 1;
        linha.SBQQ__PricebookEntryId__c = this.parametros.novoPlanoId;
        linha.SBQQ__Product__c = this.novoPlanoUpgrade.Product2Id;
        linha.SBQQ__Quantity__c = this.assinaturaSelecionada.DiariasNaoUtilizadas__c;
        linha.SBQQ__Quote__c = this.cotacaoUpgrade.Id;

        this.linhaCotacaoUpgrade = (SBQQ__QuoteLine__c) this.quoteLineRepo.cadastrar(linha);
    }

    public String obterRetornoStatusOportunidadeUpgrade() {
        return this.statusOpUpgrade == null ? StatusOportunidadeUpgradeEnum.ERRO.name() : this.statusOpUpgrade.name();
    }

    private Decimal obterValorLiquidoUnitarioPlanoUpgrade() {
        Decimal totalCiclosNovoPlano = this.parametros.totalCiclos - this.parametros.cicloAtual;
        return this.parametros.mensalidadePlanoUpgrade * totalCiclosNovoPlano;
    }

    private Boolean clienteEstaEmProcessoDeMarcacaoDeReserva() {
        return this.contaUpgrade.Marcacao_De_Reserva_Em_Processamento__c;
    }
}