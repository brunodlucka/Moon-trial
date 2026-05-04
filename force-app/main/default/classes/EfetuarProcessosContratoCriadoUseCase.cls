/**
 * @Author: Bruno Pereira
 * @Descrição: Classe de criação/execução de evento de contrato, para que assim dispare suas respectivas ações.
 * @Data: 04/01/2022
 */
public class EfetuarProcessosContratoCriadoUseCase {
    List<Contract> contratos;

    public EfetuarProcessosContratoCriadoUseCase(List<Contract> contratosTrigger) {
        this.contratos = contratosTrigger;
    }

    public void executar() {
        try{
            List<Subscription_Integration_Event__e> events = new List<Subscription_Integration_Event__e>();
            for (Contract contrato : contratos) {
                events.add(new Subscription_Integration_Event__e(ContractId__c = contrato.Id));
            }
            
            EventBus.publish(events);
        }catch(Exception ex) {
            new Log().excecao(ex);
        }
    }

    @future(callout=true)
    public static void iniciar(String contractId) {
        try {
<<<<<<< HEAD
            Contract contrato = new ContractRepository().obterPor(contractId);

            if(assinaturaFutura(contrato)) return;

=======
            Contract contrato = new ContractRepository().obterPor(contractId); 
>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65
            if (adesaoOuReativacao(contrato)) {
                new EfetuarProcessosAssinatura(contrato).iniciar();
            } else if (adicaoDiariasOuRenovacaoOuAntecipacaoDeRenovacao(contrato)) {
                new EfetuarProcessosAlteracaoAssinatura(contrato).iniciar();
            }
        } catch(Exception e) {
            new Log().excecao(e);
        }
<<<<<<< HEAD
    }

    private static Boolean assinaturaFutura(Contract contrato){
        return contrato.SBQQ__Quote__r.CotacaoFutura__c;
=======
>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65
    }

    public class EfetuarProcessosAssinatura {
        private Contract contrato;
        private Log log;
        private AccountRepository accountRepository;
        private ContractRepository contractRepository;
        private TokenSAP token;
        private QuoteRepository quoteRepository;
        private QuoteLineRepository quoteLineRepository;

        public EfetuarProcessosAssinatura(Contract contrato) {
            this.contrato = contrato;
            this.log = new Log();
            this.quoteRepository = new QuoteRepository();
            this.accountRepository = new AccountRepository();
            this.contractRepository = new ContractRepository();
            this.quoteLineRepository = new QuoteLineRepository();
            this.token = new TokenSAP(this.log);
        }

        public void iniciar() {
            try{
                Account conta = this.accountRepository.obterPorId(contrato.AccountId);

                if (conta?.Id_Assinatura_Vindi__c != null) {
                    SBQQ__Quote__c cotacao = this.quoteRepository.obterPorId(contrato.SBQQ__Quote__c);
                    List<SBQQ__QuoteLine__c> linhasCotacao = this.quoteLineRepository.obterPorCotacao(new List<String> { cotacao.Id });

                    new CriarClienteSAPUseCase(this.log, this.token, conta, cotacao).iniciar();
                
                    if (clienteCriadoNoSAP(conta)) {
                        new CriarAssinaturaSAPUseCase(this.log, this.token, this.contrato, conta, cotacao).iniciar();    
                    }
                    
                    if (assinaturaCriadaNoSAP() && assinaturaNaoBonificada(this.contrato)) {
                        new GerarParcelaSAPUseCase(conta, linhasCotacao, this.contrato, this.log, this.token).iniciar();
                    }

                    this.accountRepository.atualizar(conta);
                    this.contractRepository.atualizar(this.contrato);
                    this.quoteLineRepository.atualizar(linhasCotacao);
                }
            } catch(Exception ex) {
                this.log.excecaoSemSalvar(ex);
            } finally {
                this.log.setContaId(this.contrato.AccountId);
                this.log.salvar();
            }
        }

        private Boolean assinaturaNaoBonificada(Contract contrato){
            return !contrato.SBQQ__Quote__r.CotacaoBonificacao__c;
        }

        private Boolean clienteCriadoNoSAP(Account conta) {
            return conta.Cliente_Inserido_no_SAP__c;
        }
        
        private Boolean assinaturaCriadaNoSAP() {
            return this.contrato.Id_Assinatura_SAP__c != null;
        }
    }

    private class EfetuarProcessosAlteracaoAssinatura {
        private Contract contrato;
        private Log log;
        private QuoteRepository quoteRepo;
        private AccountRepository accountRepo;
        private QuoteLineRepository quoteLineRepo;
        private SubscriptionRepository subscriptionRepo;
        private ProdutoAssinaturaVindiCallout produtoAssinaturaCallout;
        private CarenciaContratualUseCase carenciaContratualUseCase;
        private DescontoAssinaturaVindiCallout descontoCallout;
        private ContractRepository contractRepository;
        private List<Contract> contratosAAtualizar;
        private TokenSAP token;

        public EfetuarProcessosAlteracaoAssinatura(Contract contrato) {
            this.contrato = contrato;
            this.log = new Log();
            this.token = new TokenSAP(this.log);
            this.quoteRepo = new QuoteRepository();
            this.accountRepo = new AccountRepository();
            this.quoteLineRepo = new QuoteLineRepository();
            this.subscriptionRepo = new SubscriptionRepository();
            this.produtoAssinaturaCallout = new ProdutoAssinaturaVindiCallout(log);
            this.carenciaContratualUseCase = new CarenciaContratualUseCase();
            this.descontoCallout = new DescontoAssinaturaVindiCallout(log);
            this.contractRepository = new ContractRepository();
            this.contratosAAtualizar = new List<Contract>();
        }

        public void iniciar() {
            try{
                SBQQ__Quote__c cotacao = quoteRepo.obterPorId(this.contrato.SBQQ__Quote__c);
                Account conta = accountRepo.obterPorId(cotacao.SBQQ__Account__c);
                List<SBQQ__QuoteLine__c> quoteLines = quoteLineRepo.obterPorCotacao(new List<String>{cotacao.Id});

                if(assinaturaNaoBonificada(contrato)) {
                    atualizarProdutosNaVindi(quoteLines, conta);
                }

                criarAssinaturaSAP(log, contrato, conta, cotacao, quoteLines);

                if(assinaturaCriadaNoSAP(contrato) && assinaturaNaoBonificada(contrato)) {
                    new GerarParcelaSAPUseCase(conta, quoteLines, contrato, log, token).iniciar();
                }

                if(adicaoDiariasPelaComunidade(contrato)) {
                    validarPossibilidadeDeLiberacaoDeDiarias(contrato);
                }

                this.contratosAAtualizar.add(contrato);

                SBQQ__Subscription__c assinaturaAAtualizar;
                if(antecipacaoDeRenovacao()) {
                    assinaturaAAtualizar = efetuarProcessosDeAntecipacaoDeRenovacao();
                }

                quoteLineRepo.atualizar(quoteLines);
                System.debug('CONTRATOS A ATUALIZAR::: ' + this.contratosAAtualizar);
                this.contractRepository.atualizar(this.contratosAAtualizar);

                if(assinaturaAAtualizar != null) {
                    atualizarAssinaturaAntecipada(assinaturaAAtualizar);
                }

                this.log.setCotacao(cotacao.Id);
                this.log.salvar();

            } catch(Exception e){
                System.debug('e.getMessage() --> ' + e.getMessage());
                System.debug('e.getStackTraceString() --> ' + e.getStackTraceString());
                new Log().excecao(e);
            }
        }

        private Boolean assinaturaNaoBonificada(Contract contrato){
            System.debug('contrato.SBQQ__Quote__r.CotacaoBonificacao__c --> ' + contrato.SBQQ__Quote__r.CotacaoBonificacao__c);
            return !contrato.SBQQ__Quote__r.CotacaoBonificacao__c;
        }

        private Boolean antecipacaoDeRenovacao() {
            return 
            this.contrato.SBQQ__Opportunity__r.Tipo_da_Oportunidade__c == OpportunityPickListsValues.ANTECIPACAO_RENOVACAO
            &&
            this.contrato.SBQQ__Opportunity__r.Assinatura_para_Antecipacao_de_Renovacao__c != null;
        }

        private SBQQ__Subscription__c efetuarProcessosDeAntecipacaoDeRenovacao() {
            SBQQ__Subscription__c assinaturaAntecipada = this.subscriptionRepo.obterPorId(this.contrato.SBQQ__Opportunity__r.Assinatura_para_Antecipacao_de_Renovacao__c);
            Contract contratoAntigo = this.contractRepository.obterPor(assinaturaAntecipada.SBQQ__Contract__c);
            preencherCamposDoContratoFilhoAntigo(contratoAntigo);
            return preencherCamposDaAssinaturaAntecipada(assinaturaAntecipada);
        }

        private void preencherCamposDoContratoFilhoAntigo(Contract contratoAntigo) {
            contratoAntigo.SBQQ__PreserveBundleStructureUponRenewals__c = false;
            this.contratosAAtualizar.add(contratoAntigo);
        }

        private SBQQ__Subscription__c preencherCamposDaAssinaturaAntecipada(SBQQ__Subscription__c assinatura) {
            assinatura.SBQQ__ProductSubscriptionType__c = SubscriptionPickListsValues.ONETIME;
            assinatura.SBQQ__SubscriptionType__c = SubscriptionPickListsValues.ONETIME;
            assinatura.SBQQ__RenewalQuantity__c = 0;
            assinatura.SBQQ__RenewedDate__c = Date.today();

            return assinatura;
        }
        
        private void atualizarAssinaturaAntecipada(SBQQ__Subscription__c assinatura) {
            SBQQ.TriggerControl.disable(); //Desabilita as triggers padrao do CPQ que não temos acesso.
            try {
                this.subscriptionRepo.atualizar(assinatura);
            }
            catch(Exception ex) {
                SBQQ.TriggerControl.enable();
                throw ex;
            }
            SBQQ.TriggerControl.enable();
        }

        private Boolean adicaoDiariasPelaComunidade(Contract contrato) {
            return contrato.SBQQ__Opportunity__r.Tipo_da_Oportunidade__c == OpportunityPickListsValues.ADESAO_DIARIAS &&
                contrato.SBQQ__Opportunity__r.Origem_da_Oportunidade__c == OpportunityPickListsValues.COMUNIDADE;
        } 

        private void validarPossibilidadeDeLiberacaoDeDiarias(Contract contrato) {
            try{
                this.carenciaContratualUseCase.verificarCumprimentoDaCarencia(contrato.Contrato_Pai__c);
            }catch(Exception ex) {
                System.debug('ex.getMessage() --> ' + ex.getMessage());
                System.debug('ex.getStackTraceString() --> ' + ex.getStackTraceString());
                new Log().excecao(ex);
            }
        }

        private void criarAssinaturaSAP(Log log, Contract contrato, Account conta, SBQQ__Quote__c cotacao, List<SBQQ__QuoteLine__c> quoteLines) {
            new CriarAssinaturaSAPUseCase(log, token, contrato, conta, cotacao, quoteLines).iniciar();
        }
        
        private Boolean assinaturaCriadaNoSAP(Contract contrato) {
            return contrato.Id_Assinatura_SAP__c != null;
        }

        private void atualizarProdutosNaVindi(List<SBQQ__QuoteLine__c> quoteLines, Account conta){
            for(SBQQ__QuoteLine__c line : quoteLines) {
                if(line.SBQQ__Product__r.ProductCode == ConfiguracaoEmpresaUtils.PRODUTO_TAXA_ADESAO) {
                    continue;
                }

                ProdutoAssinaturaVindiCallout.ProductItem produto = new ProdutoAssinaturaVindiCallout.ProductItem().converterDa(line, conta.Id_Assinatura_Vindi__c);
                ProdutoAssinaturaVindiCallout.ProductItemResponse produtoResponse = produtoAssinaturaCallout.adicionarProdutoNaAssinatura(produto);

                if(!produtoResponse.integrouComSucesso()) {
                    continue;
                }

                if(produtoEnviadoTemDesconto(line)) {
                    DescontoAssinaturaVindiCallout.Discount desconto = montarCorpoDesconto(line, produtoResponse);
                    DescontoAssinaturaVindiCallout.DiscountResponse descontoResponse = descontoCallout.adicionarDescontoNaAssinatura(desconto);
                    if(descontoResponse.integrouComSucesso()){
                        line.IdVindiItemAssinaturaDesconto__c = descontoResponse.discount.id;
                    }
                }
                line.IdVindiItemAssinatura__c = String.valueOf(produtoResponse.product_item.id);
            }
        }

        
        public DescontoAssinaturaVindiCallout.Discount montarCorpoDesconto(SBQQ__QuoteLine__c line, ProdutoAssinaturaVindiCallout.ProductItemResponse productItemResponse) {
            DescontoAssinaturaVindiCallout.Discount desconto = new DescontoAssinaturaVindiCallout.Discount();
            desconto.product_item_id = Integer.valueOf(productItemResponse.product_item.id);
            desconto.discount_type = 'amount';
            desconto.status = 'active';
            desconto.cycles = line.SBQQ__TotalDiscountRate__c == 100 ? Integer.valueOf(line.CiclosDePagamento__c) : 12;
            desconto.amount = (line.SBQQ__TotalDiscountAmount__c / desconto.cycles).setScale(4);
            desconto.quantity = 1;
            return desconto;
        }
        
        
        public Boolean produtoEnviadoTemDesconto(SBQQ__QuoteLine__c line) {
            return line.SBQQ__TotalDiscountAmount__c > 0;
        }

    }

    public static Boolean adesaoOuReativacao(Contract contrato) {
        return 
            contrato.SBQQ__Opportunity__r.Tipo_da_Oportunidade__c == OpportunityPickListsValues.ADESAO 
            ||
            contrato.SBQQ__Opportunity__r.Tipo_da_Oportunidade__c == OpportunityPickListsValues.REATIVACAO;
    }

    public static Boolean adicaoDiariasOuRenovacaoOuAntecipacaoDeRenovacao(Contract contrato) {
        return 
            contrato.SBQQ__Opportunity__r.Tipo_da_Oportunidade__c == OpportunityPickListsValues.ADESAO_DIARIAS 
            ||
            contrato.SBQQ__Opportunity__r.Tipo_da_Oportunidade__c == OpportunityPickListsValues.RENOVACAO
            ||
            contrato.SBQQ__Opportunity__r.Tipo_da_Oportunidade__c == OpportunityPickListsValues.ANTECIPACAO_RENOVACAO;
    }
}