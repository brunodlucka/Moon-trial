/**
 * @Author: Bruno Pereira
 * @Descrição: Classe de criação/execução de evento de contrato, para que assim dispare suas respectivas ações.
 * @Data: 04/01/2022
 */
public class EfetuarProcessosContratoCriadoUseCase {
    List<Contract> contratos;

    public EfetuarProcessosContratoCriadoUseCase(List<Contract> contratosTrigger) {
        System.debug('ANDREPEREIRA EfetuarProcessosContratoCriadoUseCase new');
        this.contratos = contratosTrigger;
    }

    public void executar() {
        try{
            System.debug('ANDREPEREIRA EfetuarProcessosContratoCriadoUseCase executar');
            List<Subscription_Integration_Event__e> events = new List<Subscription_Integration_Event__e>();
             for(Contract contrato : contratos) {
                events.add(new Subscription_Integration_Event__e(ContractId__c = contrato.Id));
            }
            
            System.debug('Publicando evento');
            List<Database.SaveResult> srs = EventBus.publish(events);
            System.debug('Save Result:' + srs);
        }catch(Exception ex) {
            new Log().excecao(ex);
        }
    }

    @future(callout=true)
    public static void iniciar(String contractId) {
        try{
            System.debug('----------------------------------------ANDREPEREIRA:EfetuarProcessosContratoCriadoUseCase:iniciar ');
             Contract contrato = new ContractRepository().obterPor(contractId); 
            if(adesaoOuReativacao(contrato)) {
                new EfetuarProcessosAssinatura(contrato).iniciar();
            }else if(adicaoDiariasOuRenovacaoOuAntecipacaoDeRenovacao(contrato)) {
                new EfetuarProcessosAlteracaoAssinatura(contrato).iniciar();
            }
        }catch(Exception e){
            new Log().excecao(e);
        }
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
                System.debug('----------------------------------------ANDREPEREIRA:EfetuarProcessosAssinatura:iniciar ');
                Account conta = this.accountRepository.obterPorId(contrato.AccountId);
                SBQQ__Quote__c cotacao = this.quoteRepository.obterPorId(contrato.SBQQ__Quote__c);
                List<SBQQ__QuoteLine__c> linhasCotacao = this.quoteLineRepository.obterPorCotacao(new List<String>{cotacao.Id});
                CriarAssinaturaVindiUseCase assinaturaVindiUseCase = new CriarAssinaturaVindiUseCase(log, conta, cotacao, linhasCotacao);

                AssinaturaVindiCallout.SubscriptionResponse subscriptionRespose = assinaturaVindiUseCase.iniciar();

                if(subscriptionRespose.criouAssinaturaComSucesso()) {
                    System.debug('log: '+ log + ' - - - ' + 'token: '+ token + 'conta: '+conta + 'cotacao: ' + cotacao);
                    new CriarClienteSAPUseCase(log, token, conta, cotacao).iniciar();
                
                    if(clienteCriadoNoSAP(conta)) {
                        new CriarAssinaturaSAPUseCase(log, token, contrato, conta, cotacao).iniciar();    
                    }
                    assinaturaVindiUseCase.vincularAssinaturaVindiAConta();
                    
                    if(assinaturaCriadaNoSAP(contrato)) {
                    	System.debug('conta: '+ conta.Id_Assinatura_Vindi__c);
                        new GerarParcelaSAPUseCase(conta, linhasCotacao, contrato, log, token).iniciar();
                        new GerarTaxaDeVerificacaoSAPUseCase(conta, linhasCotacao, contrato, log, token).iniciar();    
                    }

                    assinaturaVindiUseCase.vincularItemAssinaturaVindiALinhaCotacao();
                    assinaturaVindiUseCase.setDataVencimentoDebito();

                    this.accountRepository.atualizar(conta);
                    this.contractRepository.atualizar(contrato);
                    this.quoteLineRepository.atualizar(linhasCotacao);
                }

                this.log.setCotacao(cotacao.Id);
            }catch(Exception ex) {
                System.debug(ex);
                this.log.excecaoSemSalvar(ex);
            } finally {
                this.log.setContaId(contrato.AccountId);
                this.log.salvar();
            }
        }

        private Boolean clienteCriadoNoSAP(Account conta) {
            return conta.Cliente_Inserido_no_SAP__c;
        }
        
        private Boolean assinaturaCriadaNoSAP(Contract contrato) {
            System.debug('contrato.Id_Assinatura_SAP__c' + contrato.Id_Assinatura_SAP__c);
            return contrato.Id_Assinatura_SAP__c != null;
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

                atualizarProdutosNaVindi(quoteLines, conta);

                criarAssinaturaSAP(log, contrato, conta, cotacao, quoteLines);

                if(assinaturaCriadaNoSAP(contrato)) {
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
                this.contractRepository.atualizar(this.contratosAAtualizar);

                if(assinaturaAAtualizar != null) {
                    atualizarAssinaturaAntecipada(assinaturaAAtualizar);
                }

                this.log.setCotacao(cotacao.Id);
                this.log.salvar();

            } catch(Exception e){
                new Log().excecao(e);
            }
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
            desconto.cycles = 12;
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