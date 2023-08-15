/**
     * @author Paulo Henrique @ Montreal
     * @date 10/08/2023
     * @description Batch para retentativa de realizar a criação de nota de saida (parcela única) no SAP
     *               para os cenários que falharam no momento da criação no Salesforce.
     */

public class GerarParcelaSAPScheduler implements Schedulable, Database.Batchable<SObject>, Database.AllowsCallouts {
    
    Log log;
    TokenSAP token;
    ContractRepository contractRepo;
    QuoteLineRepository quoteLineRepo;
    QuoteRepository quoteRepo;
    AccountRepository accountRepo;

    public GerarParcelaSAPScheduler() {
        
        this.log = new Log();
        this.token = new TokenSAP(this.log);
        this.contractRepo = new ContractRepository();
        this.quoteLineRepo = new QuoteLineRepository();
        this.quoteRepo = new QuoteRepository();
        this.accountRepo = new AccountRepository();
    }

    public static void autoExecute() {

        GerarParcelaSAPScheduler schedule = new GerarParcelaSAPScheduler();

        GerarParcelaSAPScheduler.execute(null);


    }

    public void execute(SchedulableContext ctx) {
        Database.executeBatch(this, 1); // não alterar o BatchSize
    }
    
    public List<SBQQ__Subscription__c> start(Database.BatchableContext bc) {
        return new SubscriptionRepository().obterAssinaturasSemParcelasSap();
    }


    public void execute(Database.BatchableContext bc, List<SBQQ__Subscription__c> assinaturas) {
        SBQQ__Subscription__c assinatura;
        try {
            if(assinaturas.isEmpty()) {return;}

            assinatura = assinaturas.get(0);
            Account conta = this.accountRepo.obterPorId(assinatura.SBQQ__Account__c);

            if(String.isBlank(assinatura.SBQQ__Contract__c)) {
                throw new GenericException('A assinatura ' + assinatura.Id + ' não possui o campo SBQQ__Contract__c preenchido.');
            }

            Contract contrato = this.contractRepo.obterPor(assinatura.SBQQ__Contract__c);

            if(String.isBlank(assinatura.SBQQ__OriginalQuoteLine__c)) {
                throw new GenericException('A assinatura ' + assinatura.Id + ' não possui o campo SBQQ__OriginalQuoteLine__c preenchido.');
            }

            SBQQ__Quote__c cotacao = this.quoteRepo.obterPorId(assinatura.SBQQ__OriginalQuoteLine__r.SBQQ__Quote__c);

            SBQQ__QuoteLine__c linhaCotacao = this.quoteLineRepo.obterPorId(assinatura.SBQQ__OriginalQuoteLine__r.SBQQ__Quote__c);

            List<SBQQ__QuoteLine__c> linhasCotacao =  new List<SBQQ__QuoteLine__c>{linhaCotacao};

            new GerarParcelaSAPUseCase(conta, linhasCotacao, contrato, this.log, this.token).iniciar();

            this.log.setCotacao(contrato.SBQQ__Quote__c);
            this.log.setContaId(conta.Id);

            this.log.salvar();
            this.quoteLineRepo.atualizar(linhasCotacao);
           

        } catch (Exception ex) {
            Log logExcecao = new Log();
            logExcecao.excecaoSemSalvar(ex);
            logExcecao.setContaId(assinatura?.SBQQ__Account__c);
            logExcecao.salvar();
        }
    }

    
    public void finish(Database.BatchableContext bc) {
        System.debug('Finalizou batch de criar Parcelas no SAP.');
    }

}