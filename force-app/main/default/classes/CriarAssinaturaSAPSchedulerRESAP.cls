public class CriarAssinaturaSAPSchedulerRESAP implements Database.Batchable<SObject>, Database.AllowsCallouts {
    
        Log log;
        TokenSAP token;
        AccountRepository accountRepo;
        ContractRepository contractRepo;
        QuoteRepository quoteRepo;
        QuoteLineRepository quoteLineRepo;
        SubscriptionRepository subscriptionRepo;

        List<Contract> contratos = new List<Contract>();
        List<Contract> contratosParaAtualizar = new List<Contract>();
    
        public CriarAssinaturaSAPSchedulerRESAP() {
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

        public Map<Id, Account> montarMapaContratoParaConta() {

            Map<Id, Contract> accountIdParaContratoMap = new Map<Id, Contract>();
            List<Id> accountIdsList = new List<Id>();

            for (Contract contrato : this.contratos) {
                accountIdParaContratoMap.put(contrato.AccountId, contrato);
                accountIdsList.add(contrato.AccountId);
            }

            List<Account> contas = this.accountRepo.obterPorIds(accountIdsList);

            Map<Id, Account> contratoParaContaMap = new Map<Id, Account>();

            for (Account conta : contas) {
                Id contractId = accountIdParaContratoMap.get(conta.Id).Id;
                contratoParaContaMap.put(contractId, conta);
            }

            return contratoParaContaMap;
        }

        public Map<Id, SBQQ__Quote__c> montarMapaContratoParaCotacao() {

            Map<Id, Contract> cotacaoIdParaContratoMap = new Map<Id, Contract>();
            Set<Id> cotacaoIds = new Set<Id>();

            for (Contract contrato : this.contratos) {
                cotacaoIdParaContratoMap.put(contrato.SBQQ__Quote__c, contrato);
                cotacaoIds.add(contrato.SBQQ__Quote__c);
            }

            List<SBQQ__Quote__c> cotacoes = this.quoteRepo.obterPorIds(cotacaoIds);

            Map<Id, SBQQ__Quote__c> contratoParaCotacaoMap = new Map<Id, SBQQ__Quote__c>();

            for (SBQQ__Quote__c cotacao : cotacoes) {
                Id contractId = cotacaoIdParaContratoMap.get(cotacao.Id).Id;
                contratoParaCotacaoMap.put(contractId, cotacao);
            }

            return contratoParaCotacaoMap;
        }

        public Map<Id, List<SBQQ__QuoteLine__c>> montarMapaCotacaoParaLinhas() {

            List<String> cotacaoIds = new List<String>();

            for (Contract contrato : this.contratos) {
                cotacaoIds.add(contrato.SBQQ__Quote__c);
            }

            List<SBQQ__QuoteLine__c> linhas = this.quoteLineRepo.obterPorCotacao(cotacaoIds);

            Map<Id, List<SBQQ__QuoteLine__c>> cotacaoParaLinhasMap = new Map<Id, List<SBQQ__QuoteLine__c>>();
            
            for (SBQQ__QuoteLine__c linha : linhas) {
                if (!cotacaoParaLinhasMap.containsKey(linha.SBQQ__Quote__c)) {
                    cotacaoParaLinhasMap.put(linha.SBQQ__Quote__c, new List<SBQQ__QuoteLine__c>{linha});
                } else {
                    cotacaoParaLinhasMap.get(linha.SBQQ__Quote__c).add(linha);
                }
            }

            return cotacaoParaLinhasMap;
        }
    
        public void execute(Database.BatchableContext bc, List<Contract> contratos) {

            System.debug('Contratos Size::: ' + contratos.size());

            this.contratos = contratos;

            Map<Id, Account> mapaContratoParaConta = montarMapaContratoParaConta();
            Map<Id, SBQQ__Quote__c> mapaContratoParaCotacao = montarMapaContratoParaCotacao();
            Map<Id, List<SBQQ__QuoteLine__c>> mapaCotacaoParaLinhas = montarMapaCotacaoParaLinhas();            

            try {

                for (Contract contrato : contratos) {

                    Account conta = mapaContratoParaConta.get(contrato.Id);
                    SBQQ__Quote__c cotacao = mapaContratoParaCotacao.get(contrato.Id);
                    List<SBQQ__QuoteLine__c> linhasCotacao = mapaCotacaoParaLinhas.get(cotacao.Id);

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
                    this.contratosParaAtualizar.add(contrato);
        
                    this.log.setCotacao(contrato.SBQQ__Quote__c);
                    this.log.setContaId(conta.Id);
        
                                      
                }

                if (!contratosParaAtualizar.isEmpty()) {
                    this.contractRepo.atualizar(this.contratosParaAtualizar); 
                }
    
            } catch (Exception ex) {
                Log logExcecao = new Log();
                logExcecao.excecaoSemSalvar(ex);
                logExcecao.salvar();
            } finally{
                this.log.salvar();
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