/**
     * @author MW
     * @date 09/03/2023
     * @description Batch para retentativa de realizar a criação de Cliente no SAP
     *               para os cenários que falharam no momento da criação no Salesforce.
     */

     public class CriarClienteSAPScheduler implements Schedulable, Database.Batchable<SObject>, Database.AllowsCallouts {


        public void execute(SchedulableContext ctx) {
            Database.executeBatch(this, 1); // não alterar o BatchSize
        }

        Log log;
        TokenSAP token;
        QuoteRepository quoterepo;
        AccountRepository accountrepo;

        public CriarClienteSAPScheduler() {
            this.log = new Log();
            this.token = new TokenSAP(this.log);
            this.quoterepo = new QuoteRepository();
            this.accountrepo = new AccountRepository();
        }

        public List<SBQQ__Quote__c> start(Database.BatchableContext bc) {
            return new QuoteRepository().obterCotacoesSemClienteSap();
        }


        public void execute(Database.BatchableContext bc, List<SBQQ__Quote__c> cotacoes) {
            SBQQ__Quote__c cotacao;
            try {
                if(cotacoes.isEmpty()) {return;}
                cotacao = cotacoes.get(0);
                Account conta = this.accountRepo.obterPorId(cotacao.SBQQ__Account__c);
                cotacao = this.quoterepo.obterPorId(cotacao.id);
                new CriarClienteSAPUseCase(this.log, this.token, conta, cotacao).iniciar(); 

                this.accountrepo.atualizar(conta);
                
                this.log.salvar();

            }
            catch (Exception ex) {
                    new log().excecao(ex);
            }
        }

        public void finish(Database.BatchableContext bc) {
            System.debug('Finalizou batch de criar assinatura no SAP.');
        }
     }