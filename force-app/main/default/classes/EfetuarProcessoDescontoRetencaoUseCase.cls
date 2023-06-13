public class EfetuarProcessoDescontoRetencaoUseCase {
    public static final String ATIVO = 'active';

    public void executar(ParametrosProcesso parametroProcesso) {
        System.debug('EfetuarProcessoDescontoRetencaoUseCase');
        System.enqueueJob(new GerarDesconto(parametroProcesso));
    }

    public class GerarDesconto implements Queueable, Database.AllowsCallouts {
        CaseRepository caseRepo;
        SubscriptionRepository subRepo;
        DescontoAssinaturaVindiCallout descontoCallout;
        ParametrosProcesso parametroProcesso;
        Log log;

        public GerarDesconto(ParametrosProcesso parametroProcesso) {
            this.caseRepo = new CaseRepository();
            this.subRepo = new SubscriptionRepository();
            this.log = new Log();
            this.descontoCallout = new DescontoAssinaturaVindiCallout(log);
            this.parametroProcesso = parametroProcesso;
        }

        public void execute(QueueableContext context) {
            try {
                iniciar();
            }
            catch (Exception e) {
                System.debug(e);
                new Log().excecao(e);
            }
        }

        private void iniciar() {
            SBQQ__Subscription__c assinatura = subRepo.obterPorId(this.parametroProcesso.idAssinatura);
            Case caso = caseRepo.obterPorId(this.parametroProcesso.idCaso);
            realizarOperacoesVindi(assinatura);
            realizarOperacoesSap(assinatura);
            realizarOperacoesSalesforce(assinatura, caso);

            this.log.salvar();
        }

        private void realizarOperacoesSalesforce(SBQQ__Subscription__c assinatura, Case caso) {
            Savepoint sp = Database.setSavepoint();
            try {
                atualizarRegistros(caso, assinatura);
            } catch (Exception ex) {
                Database.rollback(sp);
                throw ex;
            }
        }

        private void atualizarRegistros(Case caso, SBQQ__Subscription__c assinatura){
            atualizarAssinatura(assinatura);
            atualizarCaso(caso, assinatura);
        }

        private void atualizarAssinatura(SBQQ__Subscription__c assinatura){
            calcularDesconto(assinatura);
            subRepo.atualizar(assinatura);
        }

        private void calcularDesconto(SBQQ__Subscription__c assinatura) {
            if (assinatura.SBQQ__Discount__c == null) {
                assinatura.SBQQ__Discount__c = 0;
            }
            
            assinatura.SBQQ__Discount__c = (assinatura.SBQQ__Discount__c + this.parametroProcesso.descontoAplicado * this.parametroProcesso.ciclosDescontados / this.parametroProcesso.cycles).setScale(2);
            assinatura.SBQQ__NetPrice__c = (assinatura.SBQQ__ListPrice__c - assinatura.SBQQ__ListPrice__c * assinatura.SBQQ__Discount__c / 100).setScale(2);
        }

        private void atualizarCaso(Case caso, SBQQ__Subscription__c assinatura) {
            if(caso.Desconto_aprovado__c) { return; }

            caso.RecordTypeId = CasoTipoDeRegistro.RETENCAO;
            caso.Assinatura__c = assinatura.Id;
            caseRepo.atualizar(caso);
        }

        private void realizarOperacoesVindi(SBQQ__Subscription__c assinatura) {
            DescontoAssinaturaVindiCallout.Discount desconto = new DescontoAssinaturaVindiCallout.Discount();
            desconto.product_item_id = Integer.valueOf(assinatura.SBQQ__OriginalQuoteLine__r.IdVindiItemAssinatura__c);
            desconto.discount_type = 'percentage';
            desconto.percentage = String.valueOf(this.parametroProcesso.descontoAplicado);
            desconto.cycles = Integer.valueOf(this.parametroProcesso.ciclosDescontados);

            DescontoAssinaturaVindiCallout.DiscountResponse descontoResponse = descontoCallout.adicionarDescontoNaAssinatura(desconto);

            System.debug('realizarOperacoesVindi.descontoResponse' + descontoResponse);
        }

        private void realizarOperacoesSap(SBQQ__Subscription__c assinatura) {
            System.debug('realizarOperacoesSap');
            GerarDescontoDeRetencaoSAPUseCase gerarDescontoSAP = new GerarDescontoDeRetencaoSAPUseCase(assinatura, log, this.parametroProcesso);
            gerarDescontoSAP.iniciar();
        }
    }

    public class ParametrosProcesso {
        public String idAssinatura;
        public Decimal descontoAplicado;
        public Decimal ciclosDescontados;
        public Integer cycles;
        public String idCaso;
    }
}