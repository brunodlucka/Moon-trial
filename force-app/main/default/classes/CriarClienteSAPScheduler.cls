<<<<<<< HEAD

=======
>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65
/**
 * @author MW
 * @date 09/03/2023
 * @description Batch para retentativa de realizar a criação de Cliente no SAP
 *               para os cenários que falharam no momento da criação no Salesforce.
 */
public class CriarClienteSAPScheduler implements Schedulable, Database.Batchable<SObject>, Database.AllowsCallouts {
	Log log;
	TokenSAP token;
	QuoteRepository quoteRepo;
	AccountRepository accountRepo;

	public CriarClienteSAPScheduler() {
		this.log = new Log();
		this.token = new TokenSAP(this.log);
		this.quoteRepo = new QuoteRepository();
		this.accountRepo = new AccountRepository();
	}

	public void execute(SchedulableContext ctx) {
		Database.executeBatch(this, 1); // não alterar o BatchSize
	}

	public List<SBQQ__Quote__c> start(Database.BatchableContext bc) {
		return this.quoteRepo.obterCotacoesSemClienteSap();
	}
	
	public void execute(Database.BatchableContext bc, List<SBQQ__Quote__c> cotacoes) {
		if (cotacoes.isEmpty()) { return; }
		SBQQ__Quote__c cotacao = this.quoteRepo.obterPorId(cotacoes[0].Id);
		
		try {
			Account conta = this.accountRepo.obterPorId(cotacao.SBQQ__Account__c);
			new CriarClienteSAPUseCase(this.log, this.token, conta, cotacao).iniciar(); 
			this.accountRepo.atualizar(conta);
		}
		catch (Exception ex) {
			this.log.excecaoSemSalvar(ex);
		} finally {
			this.log.setContaId(cotacao.SBQQ__Account__c);
			this.log.salvar();
		}
	}
	
	public void finish(Database.BatchableContext bc) {
		System.debug('Finalizou batch de criar assinatura no SAP.');
	}
}