public class CriarAssinaturaSAPScheduler implements Schedulable, Database.Batchable<SObject>, Database.AllowsCallouts {

    public void execute(SchedulableContext ctx) {
        Database.executeBatch(this, 1); // não alterar o BatchSize
    }

    Log log;
    TokenSAP token;
    AccountRepository accountRepo;
    ContractRepository contractRepo;
    QuoteRepository quoteRepo;
    QuoteLineRepository quoteLineRepo;

    public CriarAssinaturaSAPScheduler() {
        this.log = new Log();
        this.token = new TokenSAP(this.log);
        this.accountRepo = new AccountRepository();
        this.contractRepo = new ContractRepository();
        this.quoteRepo = new QuoteRepository();
        this.quoteLineRepo = new QuoteLineRepository();
    }

    public List<Contract> start(Database.BatchableContext bc) {
        return new ContractRepository().obterContratosAtivosSemIdAssinaturaSap();
    }

    public void execute(Database.BatchableContext bc, List<Contract> contratos) {
        try {
            if(contratos.isEmpty()) {return;}

            // List<Contract> contratosAAtualizar = new  List<Contract>();
            // List<SBQQ__QuoteLine__c> linhasDeCotacaoAAtualizar = new List<SBQQ__QuoteLine__c>();

            // List<Account> contas = this.accountRepo.obterPorIds(obterContasIds(contratos));
            // Map<Id,Account> contaPorIdMap = preencherMapaDeContaPorId(contas);
            // Set<Id> cotacoesIds = obterCotacoesIds(contratos);
            // List<SBQQ__Quote__c> cotacoes = this.quoteRepo.obterPorIds(cotacoesIds);
            // Map<Id, SBQQ__Quote__c> cotacaoPorIdMap = preencherMapaDeCotacaoPorId(cotacoes);
            // List<SBQQ__QuoteLine__c> linhasDasCotacoes = this.quoteLineRepo.obterPorCotacao(converterCotacoesIdsEmListaDeString(cotacoesIds));
            // System.debug('Todas as linhas do lote >>>> ' + JSON.serialize(linhasDasCotacoes));
            // Map<SBQQ__Quote__c, List<SBQQ__QuoteLine__c>> linhasPorCotacaoMap = preencherMapaDeLinhasPorCotacao(cotacoes, linhasDasCotacoes);

            Contract contrato = contratos.get(0);
            Account conta = new AccountRepository().obterPorId(contrato.AccountId);
            SBQQ__Quote__c cotacao = new QuoteRepository().obterPorId(contrato.SBQQ__Quote__c);
            System.debug('cotacao >>>>>> ' + cotacao);
            List<SBQQ__QuoteLine__c> linhasCotacao = quoteLineRepo.obterPorCotacao(new List<String>{cotacao.Id});

            if(!clienteCriadoNoSAP(conta)) {return;}

            new CriarAssinaturaSAPUseCase(this.log, this.token, contrato, conta, cotacao, linhasCotacao).iniciar();

            // ItensAssinaturaSAPCallout.ProductItemsResponse productItemsResponse = this.itensAssinaturaSAPCallout.consultarTodosProductItemsDoSAP();
            // if(productItemsResponse.value != null) {
            //     AssinaturaSAPCallout.Subscription subscription = new AssinaturaSAPCallout.Subscription().converterItensRecebidosPeloGetDa(linhasCotacao, conta, productItemsResponse, contrato);
            //     AssinaturaSAPCallout.SubscriptionResponse subscriptionResponse = assinaturaSapCallout.cadastrar(subscription);
            //     contrato.Id_Assinatura_SAP__c = String.valueOf(subscriptionResponse.AgreementNo);
            // }

            if(assinaturaCriadaNoSAP(contrato)) {
                System.debug('Assinatura criada no SAP');
                new GerarParcelaSAPUseCase(conta, linhasCotacao, contrato, this.log, this.token).iniciar();
            }

            this.log.setCotacao(contrato.SBQQ__Quote__c);
            this.log.setContaId(conta.Id);

            // contratosAAtualizar.add(contrato);
            // linhasDeCotacaoAAtualizar.addAll(linhasCotacao);

            this.log.salvar();

            this.contractRepo.atualizar(contrato);
            this.quoteLineRepo.atualizar(linhasCotacao);

        } catch (Exception ex) {
            new Log().excecao(ex);
        }
    }

    public void finish(Database.BatchableContext bc) {
        System.debug('Finalizou batch de criar assinatura no SAP.');
    }

    /* private List<Id> obterContasIds(List<Contract> contratos) {
        Set<Id> contasIds = new Set<Id>();
        for(Contract contrato : contratos) {
            contasIds.add(contrato.AccountId);
        }
        return new List<Id>(contasIds);
    }

    private Map<Id,Account> preencherMapaDeContaPorId(List<Account> contas) {
        Map<Id,Account> contaPorIdMap = new Map<Id,Account>();
        for(Account conta : contas) {
            contaPorIdMap.put(conta.Id, conta);
        }
        return contaPorIdMap;
    }

    private Set<Id> obterCotacoesIds(List<Contract> contratos) {
        Set<Id> cotacoesIds = new Set<Id>();
        for(Contract contrato : contratos) {
            cotacoesIds.add(contrato.SBQQ__Quote__c);
        }
        return cotacoesIds;
    }

    private Map<Id, SBQQ__Quote__c> preencherMapaDeCotacaoPorId(List<SBQQ__Quote__c> cotacoes) {
        Map<Id, SBQQ__Quote__c> cotacaoPorIdMap = new Map<Id, SBQQ__Quote__c>();
        for(SBQQ__Quote__c cotacao : cotacoes) {
            cotacaoPorIdMap.put(cotacao.Id, cotacao);
        }
        return cotacaoPorIdMap;
    }

    private Map<SBQQ__Quote__c, List<SBQQ__QuoteLine__c>> preencherMapaDeLinhasPorCotacao(List<SBQQ__Quote__c> cotacoes, List<SBQQ__QuoteLine__c> linhasCotacao) {
        Map<SBQQ__Quote__c, List<SBQQ__QuoteLine__c>> linhasPorCotacaoMap = new Map<SBQQ__Quote__c, List<SBQQ__QuoteLine__c>>();
        for(SBQQ__QuoteLine__c linha : linhasCotacao) {
            SBQQ__Quote__c cotacao = obterCotacaoDaLinha(cotacoes, linha);
            if(linhasPorCotacaoMap.containsKey(cotacao)) {
                linhasPorCotacaoMap.get(cotacao).add(linha);
            }
            else {
                linhasPorCotacaoMap.put(cotacao, new List<SBQQ__QuoteLine__c>{linha});
            }
        }
        return linhasPorCotacaoMap;
    }

    private SBQQ__Quote__c obterCotacaoDaLinha(List<SBQQ__Quote__c> cotacoes, SBQQ__QuoteLine__c linha) {
        SBQQ__Quote__c quoteReturn;
        for(SBQQ__Quote__c cotacao : cotacoes) {
            if(cotacao.Id == linha.SBQQ__Quote__c) {
                quoteReturn = cotacao;
                break;
            }
        }
        return quoteReturn;
    }

    private List<String> converterCotacoesIdsEmListaDeString(Set<Id> cotacoesIds) {
        List<String> cotacoesIdsEmString = new List<String>();
        for(Id cotacaoId : cotacoesIds) {
            cotacoesIdsEmString.add(cotacaoId);
        }
        return cotacoesIdsEmString;
    } */

    private Boolean clienteCriadoNoSAP(Account conta) {
        return conta.Cliente_Inserido_no_SAP__c;
    }

    private Boolean assinaturaCriadaNoSAP(Contract contrato) {
        System.debug('contrato.Id_Assinatura_SAP__c >>>> ' + contrato.Id_Assinatura_SAP__c);
        return contrato.Id_Assinatura_SAP__c != null;
    }
}
