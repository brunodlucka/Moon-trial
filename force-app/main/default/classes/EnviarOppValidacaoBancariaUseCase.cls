/**
 * UseCase utilizada na aprovação da analise de crédito E retentativa de cobrança de uma Oportunidade de Adesão/Reativação. 
 * Essa UseCase tem a finalidade de criar previamente a assinatura na Vindi e vincular os Ids retornados na conta e nas linhas de cotação associados a Oportunidade.
 * Autor: Leonardo Barão
 * Data: 22/04/2024
 */
public class EnviarOppValidacaoBancariaUseCase {
    public Map<Id, Opportunity> oldRecordMap;
    public List<Opportunity> newRecordList;

    public EnviarOppValidacaoBancariaUseCase(Map<Id, Opportunity> oldRecordMap, List<Opportunity> newRecordList) {
        this.oldRecordMap = oldRecordMap;
        this.newRecordList = newRecordList;
    }

    public void executar() {
        for (Opportunity opt : newRecordList) {
            if (atendeCriteriosDeExecucao(opt)) {
                EnviarOportunidadeParaValidacaoBancaria__e evento = new EnviarOportunidadeParaValidacaoBancaria__e();
                evento.OportunidadeId__c = opt.Id;

                EventBus.publish(evento);
            }
        }
    }

    @future(callout=true)
    public static void enviarOppParaValidacaoBancariaAsync(Id oportunidadeId) {
        new EnviarOppValidacaoBancaria(oportunidadeId).iniciar();
    }

    private Boolean atendeCriteriosDeExecucao(Opportunity opt) {
        String oldStage = this.oldRecordMap.get(opt.Id).StageName;

        return opt.StageName == OpportunityPickListsValues.VALIDACAO_DADOS_BANCARIOS && 
               (opt.Tipo_da_Oportunidade__c == OpportunityPickListsValues.ADESAO || opt.Tipo_da_Oportunidade__c == OpportunityPickListsValues.REATIVACAO) &&
               (oldStage == OpportunityPickListsValues.ANALISE_CREDITO || oldStage == OpportunityPickListsValues.PENDENTE);
    }

    public class EnviarOppValidacaoBancaria {
        String oportunidadeId;
        Opportunity oportunidade;
        Log log;

        AccountRepository accountRepo;
        QuoteRepository quoteRepo;
        QuoteLineRepository quoteLineRepository;

        public EnviarOppValidacaoBancaria(String oportunidadeId) {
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
                } else {
                    pendenciarOportunidade();
                }
            } catch (Exception e) {
                pendenciarOportunidade();
                this.log.excecaoSemSalvar(e);
            } finally {
                this.log.setContaId(this.oportunidade?.AccountId);
                this.log.salvar();
            }
        }   

        private void pendenciarOportunidade() {
            Opportunity opp = new Opportunity(
                Id = this.oportunidadeId,
                StageName = OpportunityPickListsValues.PENDENTE,
                Tipo_de_Pendencia__c = OpportunityPickListsValues.FALHA_VINDI,
                Bypass_Validacao__c = true
            );
            update opp;
        }
    }
}