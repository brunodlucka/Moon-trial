public class EfetuarDescontoManualAssUseCase extends EfetuarDescontoAssinaturaAbstract {
    static final String ASSUNTO = Label.assuntoEmailDescontoManual;
    static final String MODELO_EMAIL = 'ModeloDeEmailDescontoManual';

    Parametros parametros;
    ReconciliacaoSAPCallOut reconciliacaoSAPCallOut;

    StaticResourceRepository staticResourceRepo;

    CartaDeCreditoRepository cartaRepo;
    ResgateRepository resgateRepo;
    ResgateDeCreditoRepository resgateCreditoRepo;

    Carta_de_Credito__c cartaCredito;
    Resgate_de_Credito__c resgateDeCredito;

    public EfetuarDescontoManualAssUseCase(Parametros parametros) {
        super(parametros.idAssinatura, parametros.idCaso, parametros.ciclosDescontados);

        this.parametros = parametros;

        this.reconciliacaoSAPCallOut = new ReconciliacaoSAPCallOut(this.log, this.token);

        this.staticResourceRepo = new StaticResourceRepository();
        this.resgateRepo = new ResgateRepository();
        this.cartaRepo = new CartaDeCreditoRepository();
        this.resgateCreditoRepo = new ResgateDeCreditoRepository();

        this.cartaCredito = this.cartaRepo.obterPorId(this.parametros.idCartaDeCredito);
        this.resgateDeCredito = new Resgate_de_Credito__c(
            RecordTypeId = ResgateDeCreditoTipoDeRegistro.ABATIMENTO_MENSALIDADE,
            Carta_de_credito__c = this.cartaCredito.Id,
            Conta__c = this.cartaCredito.Conta__c,
            Valor_resgatado__c = obterValorResgatado(),
            QuoteLine__c = this.assinatura.SBQQ__QuoteLine__c
        );
        
        this.valorMensalDesconto = obterAmount();
        this.valorTotalDesconto = obterValorResgatado();

        this.itemDeManutencao = this.factoryItemManut.definirItemDeDesconto(ItemDeManutencaoTipoDeRegistro.ABATIMENTO_MENSALIDADE, this.ciclosDescontados, obterValorResgatado(), null, obterAmount());
        this.itemDeManutencao.CartaDeCredito__c = this.cartaCredito.Id;
    }

    public void iniciar() {
        executar();
    }

    protected override void realizarOperacoesSAP() {
        ReconciliacaoSAPCallOut.ReconciliationResponse response;
        if (this.parcelinhasParaDescontar.isEmpty()) {
            response = this.reconciliacaoSAPCallOut.criarComResposta(montarComando());
        } else {
            response = this.reconciliacaoSAPCallOut.criarReconciliacaoPorParcelinha(montarComando(), this.parcelinhasParaDescontar);
        }
        
        this.itemDeManutencao.ReconNum__c = response?.ReconNum;
        this.resgateDeCredito.ReconNum__c = response?.ReconNum;
    }

    private ComandoReconciliacao montarComando() {
        String docEntryRef = this.assinatura.SBQQ__QuoteLine__r.DocEntry__c;
        String transNumRef = this.assinatura.SBQQ__QuoteLine__r.TransNum__c;
        String docEntryCC = this.cartaCredito.DocEntry_SAP__c;
        String transNumCC = this.cartaCredito.TransNum_SAP__c;        
        
        ComandoReconciliacao comando = new ComandoReconciliacao();
        comando.shortName = this.caso.Account.Id_SAP_txt__c ?? this.caso.Account.Id_SAP__c;
        comando.reconcileAmount = obterValorResgatado();

        comando.srcObjAbsParcelaUnica = String.isNotEmpty(docEntryRef) ? Integer.valueOf(docEntryRef) : 0;
        comando.transIdParcelaUnica = String.isNotEmpty(transNumRef) ? Integer.valueOf(transNumRef) : 0;

        comando.srcObjAbsCartaDeCredito = String.isNotEmpty(docEntryCC) ? Integer.valueOf(docEntryCC) : 0;
        comando.transIdCartaDeCredito = String.isNotEmpty(transNumCC) ? Integer.valueOf(transNumCC) : 0;

        return comando;
    }    

    protected override void realizarOperacoesSalesforce() {
        criarResgateDeCredito();
        super.realizarOperacoesSalesforce();
        enviarEmailDeDescontoAplicado();
    }

    private void enviarEmailDeDescontoAplicado() {
        Email email = new Email(
            ASSUNTO,
            montarCorpo(),
            new String[] {this.caso.Account.Email__c},
            ConfiguracaoEmpresaUtils.obterRemetente(),
            this.caso.Account.Id
        );

        email.enviar();  
    }

    private String montarCorpo() {
        StaticResource modelo = this.staticResourceRepo.obterPeloNome(MODELO_EMAIL);
        
        return String.format(modelo.Body.toString(), new List<String> {
                                                        this.caso.Account.Name,
                                                        this.caso.Protocolo__r.Name,
                                                        obterValorResgatado().format(),
                                                        this.ciclosDescontados.format()
                                                    });
    }    

    protected override void atualizarCaso() {
        this.caso.RecordTypeId = CasoTipoDeRegistro.GERAL;
        this.caso.Status = CasePickListsValues.FINALIZADO;
        this.caso.Assinatura__c = this.assinatura.Id;
        this.caso.Ciclos_descontados__c	= this.ciclosDescontados;
        this.caseRepo.atualizar(this.caso);
    }

    private void criarResgateDeCredito() {
        Resgate__c resgate = new ResgateFactory().criarResgate(this.cartaCredito, ResgateTipoDeRegistro.CONSUMO_CREDITO);
        resgate.Quantidade_de_ciclos_descontados__c = this.ciclosDescontados;
        this.resgateRepo.cadastrar(resgate);

        this.resgateDeCredito.Resgate__c = resgate.Id;
        this.resgateCreditoRepo.cadastrar(this.resgateDeCredito);
    }

    protected override DescontoAssinaturaVindiCallout.Discount montarPayloadDescontoVindi() {
        DescontoAssinaturaVindiCallout.Discount discount = new DescontoAssinaturaVindiCallout.Discount();        
        discount.product_item_id = Integer.valueOf(this.assinatura.SBQQ__QuoteLine__r.IdVindiItemAssinatura__c);
        discount.discount_type = 'amount';
        discount.amount = obterAmount();
        discount.cycles = this.ciclosDescontados.intValue();
        return discount;
    }

    private Decimal obterAmount() {
        return obterValorResgatado() / this.ciclosDescontados;
    }
    
    private Decimal obterValorResgatado() {
        Decimal valorResgatado = 0;

        Decimal descontoRateadoPorCiclo = (this.parametros.valorCartaCredito / this.ciclosDescontados);
        
        if (descontoRateadoPorCiclo <= this.parametros.valorProximaMensalidade) {
            valorResgatado = this.parametros.valorCartaCredito;
        } else if (descontoRateadoPorCiclo > this.parametros.valorProximaMensalidade) {
            valorResgatado = this.parametros.valorProximaMensalidade * this.ciclosDescontados;
        }

        return valorResgatado;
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