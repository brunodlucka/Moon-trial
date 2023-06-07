public class EfetuarDescontoManualAssUseCase {
    static final String ASSUNTO = Label.assuntoEmailDescontoManual;
    static final String MODELO_EMAIL = 'ModeloDeEmailDescontoManual';

    private Decimal valorResgatado;
    Parametros parametros;
    DescontoAssinaturaVindiCallout descontoAssinaturaVindiCallout;
    ReconciliacaoSAPCallOut reconciliacaoSAPCallOut;

    SubscriptionRepository subRepo;
    StaticResourceRepository staticResourceRepo;
    CaseRepository caseRepo;
    CartaDeCreditoRepository cartaRepo;
    ResgateRepository resgateRepo;
    ResgateDeCreditoRepository resgateCreditoRepo;

    SBQQ__Subscription__c assinatura;
    Carta_de_Credito__c cartaCredito;
    Case caso;
    Log log = new Log();

    public EfetuarDescontoManualAssUseCase(Parametros parametros) {
        this.parametros = parametros;
        this.descontoAssinaturaVindiCallout = new DescontoAssinaturaVindiCallout(this.log);
        this.reconciliacaoSAPCallOut = new ReconciliacaoSAPCallOut(this.log);
        this.subRepo = new SubscriptionRepository();
        this.staticResourceRepo = new StaticResourceRepository();
        this.caseRepo = new CaseRepository();
        this.resgateRepo = new ResgateRepository();
        this.cartaRepo = new CartaDeCreditoRepository();
        this.resgateCreditoRepo = new ResgateDeCreditoRepository();
    }

    public void iniciar() {
        obterObjetos();
        efetuarDescontoNaVindi(montarCorpoRequisicaoVindi());
        efetuarReconciliacaoNoSAP();
        efetuarProcessosSalesforce();
        enviarEmailDeDescontoAplicado();
        this.log.salvar();
    }

    private void obterObjetos() {
        this.assinatura = this.subRepo.obterPorId(this.parametros.idAssinatura);
        this.caso = this.caseRepo.obterPorId(this.parametros.idCaso);
        this.cartaCredito = this.cartaRepo.obterPorId(this.parametros.idCartaDeCredito);
    }

    private void efetuarProcessosSalesforce() {
        Savepoint sp = Database.setSavepoint();
        try{
            persistirDescontoNaAssinatura();
            definirStatusDoCaso();
            Resgate__c resgate = criarResgate();
            criarResgateDeCredito(resgate);
        }catch(Exception ex) {
            Database.rollback(sp);
            throw ex;
        }
    }

    private void enviarEmailDeDescontoAplicado() {
        try{
            Email email = new Email(
                ASSUNTO,
                montarCorpo(),
                new String[] {this.caso.Account.Email__c},
                ConfiguracaoEmpresaUtils.obterRemetente(),
                this.caso.Account.Id
            );

            email.enviar();  
        }catch(Exception ex) {
            new Log().excecao(ex);
        }
    }

    private String montarCorpo() {
        StaticResource modelo = this.staticResourceRepo.obterPeloNome(MODELO_EMAIL);
        
        return String.format(modelo.Body.toString(), new List<String> {
            this.caso.Account.Name,
                this.caso.Protocolo__r.Name,
                obterValorResgatado().format(),
                this.parametros.ciclosDescontados.format()
                });
    }

    private void persistirDescontoNaAssinatura() {
        if (this.assinatura.SBQQ__Discount__c == null) {
            this.assinatura.SBQQ__Discount__c = 0;
        }

        this.assinatura.SBQQ__Discount__c = (this.assinatura.SBQQ__Discount__c + obterValorResgatado() / this.assinatura.Valor_Total_Bruto_da_Assinatura__c * 100).setScale(2);
        this.assinatura.SBQQ__NetPrice__c = (this.assinatura.SBQQ__ListPrice__c - this.assinatura.SBQQ__ListPrice__c * this.assinatura.SBQQ__Discount__c / 100).setScale(2);
        this.subRepo.atualizar(this.assinatura);
    }

    private void efetuarReconciliacaoNoSAP() {
        this.reconciliacaoSAPCallOut.criar(montarComando());
    }

    private ComandoReconciliacao montarComando() {
        ComandoReconciliacao comando = new ComandoReconciliacao();
        comando.shortName = this.caso.Account.Id_SAP__c;
        comando.reconcileAmount = obterValorResgatado();

        /*Parcela Única*/        
        String srcObjAbsParcelaUnica = this.assinatura.SBQQ__OriginalQuoteLine__r?.DocEntry__c;        
        comando.srcObjAbsParcelaUnica = String.isNotBlank(srcObjAbsParcelaUnica) ? Integer.valueOf(srcObjAbsParcelaUnica) : 0;

        String transIdParcelaUnica = this.assinatura.SBQQ__OriginalQuoteLine__r?.TransNum__c;
        comando.transIdParcelaUnica = String.isNotBlank(transIdParcelaUnica) ? Integer.valueOf(transIdParcelaUnica) : 0;


        /*Carta de Crédito*/
        string srcObjAbsCartaDeCredito = this.cartaCredito.DocEntry_SAP__c;
        comando.srcObjAbsCartaDeCredito = String.isNotBlank(srcObjAbsCartaDeCredito) ? Integer.valueOf(srcObjAbsCartaDeCredito) : 0;
        
        string transIdCartaDeCredito = this.cartaCredito.TransNum_SAP__c;
        comando.transIdCartaDeCredito = String.isNotBlank(transIdCartaDeCredito) ? Integer.valueOf(transIdCartaDeCredito) : 0;

        return comando;
    }

    private void definirStatusDoCaso() {
        this.caso.RecordTypeId = CasoTipoDeRegistro.GERAL;
        this.caso.Status = CasePickListsValues.FINALIZADO;
        this.caso.Assinatura__c = this.parametros.idAssinatura;
        this.caso.Ciclos_descontados__c	= this.parametros.ciclosDescontados;

        this.caseRepo.atualizar(this.caso);
    }

    private Resgate__c criarResgate() {
        ResgateFactory.CriarResgateInput input = new ResgateFactory.CriarResgateInput();
        input.definirTipoDeRegistro(ResgateTipoDeRegistro.DESCONTO_MENSALIDADE);
        input.definirStatus(ResgatePickListsValues.CONCLUIDO);
        input.definirIdDaConta(this.caso.AccountId);
        input.definirIdDoCaso(this.caso.Id);
        input.definirIdDaAssinatura(this.assinatura.Id);
        input.definirQuantidadeCiclosDescontados(this.parametros.ciclosDescontados);

        Resgate__c resgate = new ResgateFactory().criarResgate(input);
        this.resgateRepo.cadastrar(resgate);
        return resgate;
    }

    private void criarResgateDeCredito(Resgate__c resgate) {
        ResgateDeCreditoFactory.ParametrosResgateCredito param = new ResgateDeCreditoFactory.ParametrosResgateCredito();
        param.cartaCredito = this.cartaCredito;
        param.resgate = resgate;
        param.valorResgatado = obterValorResgatado();
        Resgate_de_Credito__c resgateCredito = new ResgateDeCreditoFactory().criarResgateDeCreditoParaDescontoManual(param);
        this.resgateCreditoRepo.cadastrar(resgateCredito);
    }

    private DescontoAssinaturaVindiCallout.Discount  montarCorpoRequisicaoVindi() {
        DescontoAssinaturaVindiCallout.Discount discount = new DescontoAssinaturaVindiCallout.Discount();
        String productItemId = this.assinatura.SBQQ__OriginalQuoteLine__r.IdVindiItemAssinatura__c;
        
        discount.product_item_id = Integer.valueOf(productItemId);
        discount.discount_type = 'amount';
        discount.amount = obterAmount();
        discount.cycles = this.parametros.ciclosDescontados;
        return discount;
    }

    @testVisible
    private Decimal obterAmount() {
        return obterValorResgatado() / this.parametros.ciclosDescontados;
    }

    private Decimal obterValorResgatado() {
        if(valorResgatado != null && valorResgatado > 0)
            return valorResgatado;

        Decimal descontoRateadoPorCiclo = (this.parametros.valorCartaCredito / this.parametros.ciclosDescontados).setScale(2);
        
        if(descontoRateadoPorCiclo <= this.parametros.valorProximaMensalidade){
            valorResgatado = this.parametros.valorCartaCredito;
        }
        else if (descontoRateadoPorCiclo > this.parametros.valorProximaMensalidade){
            valorResgatado = this.parametros.valorProximaMensalidade * this.parametros.ciclosDescontados;
        }
        return valorResgatado;
    }

    private void efetuarDescontoNaVindi(DescontoAssinaturaVindiCallout.Discount discount) {
        this.descontoAssinaturaVindiCallout.adicionarDescontoNaAssinatura(discount);
    }

    public class Parametros {
        public String idAssinatura;
        public String idCaso;
        public String idCartaDeCredito;
        public Decimal valorCartaCredito;
        public Decimal valorProximaMensalidade;
        public Integer ciclosDescontados;
    }

    public class ComandoReconciliacao implements ReconciliacaoSAPCallOut.ComandoInterface {
        public Integer srcObjAbsCartaDeCredito {get;set;}
        public Integer srcObjAbsParcelaUnica {get;set;}
        public Integer transIdCartaDeCredito {get;set;}
        public Integer transIdParcelaUnica {get;set;}
        public Decimal reconcileAmount {get;set;}
        public String shortName {get;set;}
        
        public String getShortName() {
            return this.shortName;
        }

        public Integer getSrcObjAbsParcelaUnica() {
            return this.srcObjAbsParcelaUnica;
        }

        public Integer getSrcObjAbsCartaCredito() {
            return this.srcObjAbsCartaDeCredito;
        }

        public Integer getTransIdParcelaUnica() {
            return this.transIdParcelaUnica;
        }

        public Integer getTransIdCartaCredito() {
            return this.transIdCartaDeCredito;
        }

        public Decimal getReconcileAmount() {
            return this.reconcileAmount;
        }
    }
}