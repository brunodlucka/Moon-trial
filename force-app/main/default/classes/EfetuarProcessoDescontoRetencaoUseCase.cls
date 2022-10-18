public class EfetuarProcessoDescontoRetencaoUseCase {
    public static final String ATIVO = 'active';
    SubscriptionRepository subRepo;
    ContractRepository conRepo;
    CaseRepository caseRepo;
    DescontoAssinaturaVindiCallout descontoCallout;
    Log log;

    public EfetuarProcessoDescontoRetencaoUseCase() {
        this.subRepo = new SubscriptionRepository();
        this.conRepo = new ContractRepository();
        this.caseRepo = new CaseRepository();
        this.log = new Log();
        this.descontoCallout = new DescontoAssinaturaVindiCallout(log);   
    }
    
    public void executar(ParametrosProcesso parametroProcesso) {
        
        System.debug('EfetuarProcessoDescontoRetencaoUseCase: ' );
        SBQQ__Subscription__c assinatura = subRepo.obterPorId(parametroProcesso.idAssinatura);
        System.debug('assinaturaInfo: ' + assinatura);
        Case caso = caseRepo.obterPorId(parametroProcesso.idCaso);
        realizarOperacoesVindi(assinatura, parametroProcesso);
        realizarOperacoesSap(assinatura, parametroProcesso);
        realizarOperacoesSalesforce(assinatura, caso, parametroProcesso);

    }
    //Tipo de registro igual à "Retenção". Esse tipo de registro deverá ser criado.
// "Status" igual à "Aguardando aprovação". Valores de status [Novo, Aguardando aprovação, Finalizado].
// "Desconto" igual ao valor do campo "Desconto a ser aplicado". Esse campo deverá ser criado.
// "Ciclos descontados" igual ao valor do campo "Ciclos a serem descontados". Esse campo deverá ser criado.


    private void realizarOperacoesSalesforce(SBQQ__Subscription__c assinatura, Case caso, ParametrosProcesso parametroProcesso) {
        atualizarAssinatura(assinatura, parametroProcesso);
        atualizarCaso(caso, parametroProcesso);
    }

    private void atualizarAssinatura(SBQQ__Subscription__c assinatura, ParametrosProcesso parametroProcesso){
        System.debug('parametroProcesso.descontoAplicado: ' + parametroProcesso.descontoAplicado);
        System.debug('parametroProcesso.ciclosdDescontados: ' + parametroProcesso.ciclosdDescontados);
        System.debug('parametroProcesso.cycles: ' + parametroProcesso.cycles);
        System.debug('parametroProcesso.cycles: ' + parametroProcesso.descontoAplicado*(parametroProcesso.ciclosdDescontados/parametroProcesso.cycles));
        assinatura.SBQQ__Discount__c = parametroProcesso.descontoAplicado*(parametroProcesso.ciclosdDescontados/parametroProcesso.cycles);
        subRepo.atualizar(assinatura);
    }

    private void atualizarCaso(Case caso, ParametrosProcesso parametroProcesso) {
        caso.RecordTypeId = ConfiguracaoEmpresaUtils.RETENCAO_RT; // Tipo de registro igual à "Retenção". Esse tipo de registro deverá ser criado.
        caso.Status = CasePickListsValues.FINALIZADO; // Status igual à "Finalizado". Valores de status [Novo, Aguardando aprovação, Finalizado].
        caso.Desconto__c = parametroProcesso.descontoAplicado;
        caso.Ciclos_descontados__c = parametroProcesso.ciclosdDescontados;
        caseRepo.atualizar(caso);
    }

    public class ParametrosProcesso {
        public String idAssinatura;
        public Decimal descontoAplicado;
        public Decimal ciclosdDescontados;
        public Integer cycles;
        public String idCaso;
    }

    private void realizarOperacoesVindi(SBQQ__Subscription__c assinatura, ParametrosProcesso parametroProcesso) {
        DescontoAssinaturaVindiCallout.Discount desconto = new DescontoAssinaturaVindiCallout.Discount();
        desconto.product_item_id = Integer.valueOf(assinatura.SBQQ__QuoteLine__r.IdVindiItemAssinatura__c);// Campo IdVindiItemAssinatura__c na Linha de cotação relacionada à Inscrição por meio do campo SBQQ__OriginalQuoteLine__c.
        desconto.discount_type = 'percentage';
        desconto.percentage = String.valueOf(parametroProcesso.descontoAplicado); // Valor do campo "Desconto a ser aplicado".
        desconto.cycles = Integer.valueOf(parametroProcesso.ciclosdDescontados); // Valor do campo "Ciclos a serem descontados".

        DescontoAssinaturaVindiCallout.DiscountResponse descontoResponse = descontoCallout.adicionarDescontoNaAssinatura(desconto);
        System.debug('realizarOperacoesVindi: ' + descontoResponse);

    }

    private void realizarOperacoesSap(SBQQ__Subscription__c assinatura, ParametrosProcesso parametroProcesso) {
        GerarDescontoDeRetencaoSAPUseCase gerarDescontoSAP = new GerarDescontoDeRetencaoSAPUseCase(assinatura);
        gerarDescontoSAP.iniciar(parametroProcesso.descontoAplicado, parametroProcesso.ciclosdDescontados, parametroProcesso.cycles);
    }

}