public class EfetuarProcessoDescontoRetencaoUseCase {
    public static final String ATIVO = 'active';

    public EfetuarProcessoDescontoRetencaoUseCase() {

    }

    public void executar(ParametrosProcesso parametroProcesso) {
            System.debug('EfetuarProcessoDescontoRetencaoUseCase');

            System.enqueueJob(new GerarDesconto(parametroProcesso));
 
    }

    public class GerarDesconto  implements Queueable, Database.AllowsCallouts {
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
            iniciar();
        }

        private void iniciar() {
            try {
                SBQQ__Subscription__c assinatura = subRepo.obterPorId(parametroProcesso.idAssinatura);
                Case caso = caseRepo.obterPorId(parametroProcesso.idCaso);
                realizarOperacoesVindi(assinatura, parametroProcesso);
                realizarOperacoesSap(assinatura, parametroProcesso);
                realizarOperacoesSalesforce(assinatura, caso, parametroProcesso);

                this.log.salvar();
            }
            catch (Exception e) {
                System.debug(e);
                new Log().excecao(e);
            }
        }


        private void realizarOperacoesSalesforce(SBQQ__Subscription__c assinatura, Case caso, ParametrosProcesso parametroProcesso) {
            Savepoint sp = Database.setSavepoint();
            try {
                atualizarRegistros(caso, assinatura, parametroProcesso);
            } catch (Exception ex) {
                Database.rollback(sp);
                throw ex;
            }
        }

        private void atualizarRegistros(Case caso, SBQQ__Subscription__c assinatura, ParametrosProcesso parametroProcesso){
            atualizarAssinatura(assinatura, parametroProcesso);
            atualizarCaso(caso, assinatura, parametroProcesso);
        }

        private void atualizarAssinatura(SBQQ__Subscription__c assinatura, ParametrosProcesso parametroProcesso){
            assinatura.SBQQ__Discount__c = parametroProcesso.descontoAplicado*(parametroProcesso.ciclosdDescontados/parametroProcesso.cycles);
            subRepo.atualizar(assinatura);
        }

        private void atualizarCaso(Case caso, SBQQ__Subscription__c assinatura, ParametrosProcesso parametroProcesso) {

            if(caso.Status != CasePickListsValues.FINALIZADO) {
                caso.RecordTypeId = ConfiguracaoEmpresaUtils.RETENCAO_RT;
                caso.Status = CasePickListsValues.FINALIZADO;
                caso.Desconto__c = parametroProcesso.descontoAplicado;
                caso.Ciclos_descontados__c = parametroProcesso.ciclosdDescontados;
                caso.Assinatura__c = assinatura.Id;
                caso.Desconto_aprovado__c = true;
                caseRepo.atualizar(caso);
            }
        }

        private void realizarOperacoesVindi(SBQQ__Subscription__c assinatura, ParametrosProcesso parametroProcesso) {
            DescontoAssinaturaVindiCallout.Discount desconto = new DescontoAssinaturaVindiCallout.Discount();
            desconto.product_item_id = Integer.valueOf(assinatura.SBQQ__QuoteLine__r.IdVindiItemAssinatura__c);
            desconto.discount_type = 'percentage';
            desconto.percentage = String.valueOf(parametroProcesso.descontoAplicado);
            desconto.cycles = Integer.valueOf(parametroProcesso.ciclosdDescontados);
    
            DescontoAssinaturaVindiCallout.DiscountResponse descontoResponse = descontoCallout.adicionarDescontoNaAssinatura(desconto);
    
        }
    
        private void realizarOperacoesSap(SBQQ__Subscription__c assinatura, ParametrosProcesso parametroProcesso) {
            GerarDescontoDeRetencaoSAPUseCase gerarDescontoSAP = new GerarDescontoDeRetencaoSAPUseCase(assinatura, log, parametroProcesso);
            gerarDescontoSAP.iniciar();
        }
    }

    public class ParametrosProcesso {
        public String idAssinatura;
        public Decimal descontoAplicado;
        public Decimal ciclosdDescontados;
        public Integer cycles;
        public String idCaso;
    }

}