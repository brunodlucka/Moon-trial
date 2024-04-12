/**
 * UseCase utilizada na aprovação da analise de crédito de uma Oportunidade de Adesão/Reativação. 
 * Essa UseCase tem a finalidade de criar previamente a assinatura na Vindi e vincular os Ids retornados na conta e nas linhas de cotação associados a Oportunidade.
 * Autor: Leonardo Barão
 * Data: 10/04/2024
 */
public class AprovarAnaliseCreditoOppUseCase {
    public Map<Id, Opportunity> oldRecordMap;
    public List<Opportunity> newRecordList;

    public AprovarAnaliseCreditoOppUseCase(Map<Id, Opportunity> oldRecordMap, List<Opportunity> newRecordList) {
        this.oldRecordMap = oldRecordMap;
        this.newRecordList = newRecordList;
    }

    public void executar() {
        for (Opportunity opt : newRecordList) {
            if (aprovouAnaliseCreditoOportunidadeAdesaoOuReativacao(opt)) {
                aprovarAnaliseCreditoOppAsync(opt.Id);
            }
        }
    }

    @future(callout=true)
    public static void aprovarAnaliseCreditoOppAsync(String oportunidadeId) {
        new AprovarAnaliseCreditoOpp(oportunidadeId).iniciar();
    }

    private Boolean aprovouAnaliseCreditoOportunidadeAdesaoOuReativacao(Opportunity opt) {
        return opt.StageName == OpportunityPickListsValues.VALIDACAO_DADOS_BANCARIOS && 
               this.oldRecordMap.get(opt.Id).StageName == OpportunityPickListsValues.ANALISE_CREDITO &&
               (opt.Tipo_da_Oportunidade__c == OpportunityPickListsValues.ADESAO || opt.Tipo_da_Oportunidade__c == OpportunityPickListsValues.REATIVACAO);
    }

    public class AprovarAnaliseCreditoOpp {
        String oportunidadeId;
        Opportunity oportunidade;
        Log log;

        AccountRepository accountRepo;
        QuoteRepository quoteRepo;
        QuoteLineRepository quoteLineRepository;

        public AprovarAnaliseCreditoOpp(String oportunidadeId) {
            this.oportunidadeId = oportunidadeId;
            this.oportunidade = new OpportunityRepository().obterPorId(oportunidadeId);
            this.log = new Log();
            this.accountRepo = new AccountRepository();
            this.quoteRepo = new QuoteRepository();
            this.quoteLineRepository = new QuoteLineRepository();
        }

        public void iniciar() {
            try {
                Account conta = this.accountRepo.obterPorId(this.oportunidade.AccountId);
                SBQQ__Quote__c cotacao = this.quoteRepo.obterPorId(this.oportunidade.SBQQ__PrimaryQuote__c);
                List<SBQQ__QuoteLine__c> linhasCotacao = this.quoteLineRepository.obterPorCotacao(new List<String> { cotacao.Id });

                CriarAssinaturaVindiUseCase assinaturaVindiUseCase = new CriarAssinaturaVindiUseCase(this.log, conta, cotacao, linhasCotacao);
                AssinaturaVindiCallout.SubscriptionResponse subscriptionRespose = assinaturaVindiUseCase.iniciar();

                if (subscriptionRespose.criouAssinaturaComSucesso()) {
                    assinaturaVindiUseCase.vincularAssinaturaVindiAConta();
                    assinaturaVindiUseCase.vincularItemAssinaturaVindiALinhaCotacao();
                    assinaturaVindiUseCase.setDataVencimentoDebito();
                }
            } catch (Exception e) {
                this.log.excecaoSemSalvar(e);
            } finally {
                this.log.setContaId(this.oportunidade?.AccountId);
                this.log.salvar();
            }
        }   
    }
}