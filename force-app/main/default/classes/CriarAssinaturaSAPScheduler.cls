/**
     * @author Gabriel Oliveira @ Deloitte
     * @date 09/03/2023
     * @description Batch para retentativa de realizar a criação de assinatura (contrato guarda-chuva) no SAP
     *               para os cenários que falharam no momento da criação do Contrato no Salesforce.
     */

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
        SubscriptionRepository subscriptionRepo;
    
        public CriarAssinaturaSAPScheduler() {
            this.log = new Log();
            this.token = new TokenSAP(this.log);
            this.accountRepo = new AccountRepository();
            this.contractRepo = new ContractRepository();
            this.quoteRepo = new QuoteRepository();
            this.quoteLineRepo = new QuoteLineRepository();
            this.subscriptionRepo = new SubscriptionRepository();
        }
    
        public List<Contract> start(Database.BatchableContext bc) {
            return new ContractRepository().obterContratosAtivosSemIdAssinaturaSap();
        }
    
        public void execute(Database.BatchableContext bc, List<Contract> contratos) {
            Contract contrato;
            try {
                if(contratos.isEmpty()) {return;}
    
                contrato = contratos.get(0);
                Account conta = this.accountRepo.obterPorId(contrato.AccountId);
    
                String cotacaoId = contrato.SBQQ__Quote__c;
    
                if(String.isBlank(cotacaoId)) {
                    throw new GenericException('O contrato ' + contrato.Id + ' não possui o campo SBQQ__Quote__c preenchido.');
                }
    
                SBQQ__Quote__c cotacao = this.quoteRepo.obterPorId(cotacaoId);
                List<SBQQ__QuoteLine__c> linhasCotacao = this.quoteLineRepo.obterPorCotacao(new List<String>{cotacao.Id});
    
                // Verifica se o id da conta na sub é igual ao id da conta na cotação, pode haver divergencia devido a algum erro de carga
                List<SBQQ__Subscription__c> assinaturas = this.subscriptionRepo.obterPorLinhasDeCotacao(obterLinhasDeCotacaoIds(linhasCotacao));
                for(SBQQ__Subscription__c assinatura : assinaturas) {
                    if (idsDeContaDivergentes(contrato, assinatura)) {
                        throw new GenericException (
                            'Foi encontrada uma divergência entre o id da conta preenchido no contrato ' 
                            + contrato.Id + ' e na cotação ' + assinatura.SBQQ__QuoteLine__r.SBQQ__Quote__c + '.'
                        );
                    }
                }
    
                if(!clienteCriadoNoSAP(conta)) {
                    throw new GenericException('A conta ' + conta.Id + ' não consta como inserida no SAP.');
                }
    
                new CriarAssinaturaSAPUseCase(this.log, this.token, contrato, conta, cotacao, linhasCotacao).iniciar(); 
    
                /*Ajustar a classe CriarAssinaturaSAPScheduler para que a criação dos Parcelões não esteja condicionada à 
                criação prévia dos Contratos Guarda-chuva, ou seja, mesmo que um Contrato Filho (Contract) já possua um 
                Contrato Guarda-chuva criado, se a Linha de Cotação vinculada a esse Contrato Filho (Contract) não possuir 
                Parcelão, um Parcelão deverá ser criado.*/
    
                new GerarParcelaSAPUseCase(conta, linhasCotacao, contrato, this.log, this.token).iniciar();
    
                this.log.setCotacao(contrato.SBQQ__Quote__c);
                this.log.setContaId(conta.Id);
    
                this.log.salvar();
    
                this.contractRepo.atualizar(contrato);
                this.quoteLineRepo.atualizar(linhasCotacao);
    
            } catch (Exception ex) {
                Log logExcecao = new Log();
                logExcecao.excecaoSemSalvar(ex);
                logExcecao.setContaId(contrato?.AccountId);
                logExcecao.salvar();
            }
        }
    
        public void finish(Database.BatchableContext bc) {
            System.debug('Finalizou batch de criar assinatura no SAP.');
        }
    
        private Boolean clienteCriadoNoSAP(Account conta) {
            return conta.Cliente_Inserido_no_SAP__c;
        }
    
        private Boolean assinaturaCriadaNoSAP(Contract contrato) {
            return contrato.Id_Assinatura_SAP__c != null;
        }
    
        private Set<Id> obterLinhasDeCotacaoIds(List<SBQQ__QuoteLine__c> linhasCotacao) {
            Set<Id> linhasIds = new Set<Id>();
            for (SBQQ__QuoteLine__c linha : linhasCotacao) {
                linhasIds.add(linha.Id);
            }
            return linhasIds;
        }
    
        private Boolean idsDeContaDivergentes(Contract contrato, SBQQ__Subscription__c assinatura) {
            return contrato.AccountId != assinatura.SBQQ__QuoteLine__r.SBQQ__Quote__r.SBQQ__Account__c;
        }
    }