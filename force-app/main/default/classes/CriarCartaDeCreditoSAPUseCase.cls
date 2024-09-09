public class CriarCartaDeCreditoSAPUseCase {
    private CartaDeCreditoRepository repositorioDeCartaDeCredito;
    private CriarCartaDeCreditoSAPCallout.CalloutInterface criarCataDeCreditoSAPCallout;
    private ReconciliacaoSAPCallOut.CalloutInterface reconciliacaoSapCallOut;
    Log log;

    public CriarCartaDeCreditoSAPUseCase (
        CartaDeCreditoRepository repositorioDeCartaDeCredito,
        CriarCartaDeCreditoSAPCallout.CalloutInterface criarCataDeCreditoSAPCallout,
        ReconciliacaoSAPCallOut.CalloutInterface reconciliacaoSapCallOut,
        Log log
    ) {
        this.criarCataDeCreditoSAPCallout = criarCataDeCreditoSAPCallout;
        this.repositorioDeCartaDeCredito = repositorioDeCartaDeCredito;
        this.reconciliacaoSapCallOut = reconciliacaoSapCallOut;
        this.log = log;
    }

    public static List<Carta_de_Credito__c> filtrarCartasDeCredito (List<Carta_de_Credito__c> cartasDeCredito) {
        List<String> origens = new List<String> {
            CartaDeCreditoPickListsValues.REDUCAO_DIARIAS,
            CartaDeCreditoPickListsValues.DOWNGRADE_PLANO,
            CartaDeCreditoPickListsValues.UPGRADE_PLANO,
            CartaDeCreditoPickListsValues.CANCELAMENTO,
            CartaDeCreditoPickListsValues.COMPLEMENTO_RESERVA
        };

        List<Carta_de_Credito__c> cartasDeCreditoFiltradas = new List<Carta_de_Credito__c>();

        for (Carta_de_Credito__c cartaDeCredito : cartasDeCredito) {
            if (origens.contains(cartaDeCredito.Origem__c)) {
                cartasDeCreditoFiltradas.add(cartaDeCredito);
            }
        }

        return cartasDeCreditoFiltradas;
    }

    public List<Carta_de_Credito__c> enriquecerCartasDeCredito (List<Carta_de_Credito__c> cartasDeCredito) {
        List<Id> idsDasCartasDeCredito = new List<Id>();

        for (Carta_de_Credito__c cartaDeCredito : cartasDeCredito) {
            idsDasCartasDeCredito.add(cartaDeCredito.Id);
        }

        return repositorioDeCartaDeCredito.obterPorIds(idsDasCartasDeCredito);
    }

    public void executar (List<Carta_de_Credito__c> cartasDeCredito) {
        List<Carta_de_Credito__c> cartasDeCreditoFiltradas = filtrarCartasDeCredito(cartasDeCredito);

        List<Carta_de_Credito__c> cartasDeCreditoEnriquecidas = enriquecerCartasDeCredito(cartasDeCreditoFiltradas);

        for (Carta_de_Credito__c cartaDeCreditoEnriquecida : cartasDeCreditoEnriquecidas) {
            CartaDeCreditoWrapper cartaDeCredito = new CartaDeCreditoWrapper(cartaDeCreditoEnriquecida);

            CriarCartaDeCreditoSAPUseCaseQueueable trabalho = new CriarCartaDeCreditoSAPUseCaseQueueable(
                cartaDeCredito,
                repositorioDeCartaDeCredito,
                criarCataDeCreditoSAPCallout,
                reconciliacaoSapCallOut,
                log
            );

            System.enqueueJob(trabalho);
        }
    }

    public class CriarCartaDeCreditoSAPUseCaseQueueable implements Queueable, Database.AllowsCallouts {
        private Log log;
        private CartaDeCreditoWrapper cartaDeCredito;
        private CartaDeCreditoRepository repositorioDeCartaDeCredito;
        private CriarCartaDeCreditoSAPCallout.CalloutInterface criarCataDeCreditoSAPCallout;
        private ReconciliacaoSAPCallOut.CalloutInterface reconciliacaoSapCallOut;

        public CriarCartaDeCreditoSAPUseCaseQueueable (
            CartaDeCreditoWrapper cartaDeCredito,
            CartaDeCreditoRepository repositorioDeCartaDeCredito,
            CriarCartaDeCreditoSAPCallout.CalloutInterface criarCataDeCreditoSAPCallout,
            ReconciliacaoSAPCallOut.CalloutInterface reconciliacaoSapCallOut,
            Log log
        ) {
            this.cartaDeCredito = cartaDeCredito;
            this.repositorioDeCartaDeCredito = repositorioDeCartaDeCredito;
            this.criarCataDeCreditoSAPCallout = criarCataDeCreditoSAPCallout;
            this.reconciliacaoSapCallOut = reconciliacaoSapCallOut;
            this.log = log;
        }

        public void execute (QueueableContext context) {
            try {

                CartaDeCreditoFactory cartaDeCreditoFactory = new CartaDeCreditoFactory(this.cartaDeCredito);

                CriarCartaDeCredito cartaDeCreditoPrincipal = cartaDeCreditoFactory.criarPrincipal();
                CriarCartaDeCredito cartaDeCreditoSecundaria = cartaDeCreditoFactory.criarSecundaria();

                if (cartaDeCreditoPrincipal != null) {
                    CriarCartaDeCreditoSAPCallout.CorpoDaRespostaInterface respostaDeCartaDeCreditoPrincipal = criarCataDeCreditoSAPCallout.criar(cartaDeCreditoPrincipal);
                    Boolean integrouCartaDeCreditoPrincipalComSucesso = respostaDeCartaDeCreditoPrincipal != null;

                    if (integrouCartaDeCreditoPrincipalComSucesso) {
                        reconciliarCartaPrincipalSAP(
                            cartaDeCreditoPrincipal,
                            respostaDeCartaDeCreditoPrincipal.obterDocEntry(), 
                            respostaDeCartaDeCreditoPrincipal.obterTransNum()
                        );
    
                        cartaDeCredito.definirDocEntrySAP(respostaDeCartaDeCreditoPrincipal.obterDocEntry());
                        cartaDeCredito.definirTransNumSAP(respostaDeCartaDeCreditoPrincipal.obterTransNum());
                        cartaDeCredito.definirCriadoNoSAP(true);
                    }
                }

                if (cartaDeCreditoSecundaria != null) {
                    CriarCartaDeCreditoSAPCallout.CorpoDaRespostaInterface respostaDeCartaDeCreditoSecundaria = criarCataDeCreditoSAPCallout.criar(cartaDeCreditoSecundaria, 22);
                    Boolean integrouCartaDeCreditoSecundariaComSucesso = respostaDeCartaDeCreditoSecundaria != null;

                    if (integrouCartaDeCreditoSecundariaComSucesso) {
                        reconciliarCartaSecundariaSAP(
                            cartaDeCreditoSecundaria,
                            respostaDeCartaDeCreditoSecundaria.obterDocEntry(), 
                            respostaDeCartaDeCreditoSecundaria.obterTransNum()
                        );
                    }
                }
                
                repositorioDeCartaDeCredito.atualizar(cartaDeCredito.obterCartaDeCredito());

                log.setCasoId(cartaDeCredito.obterIdDoCaso());

                log.salvar();
            } catch (Exception ex) {
                log.setCasoId(cartaDeCredito.obterIdDoCaso());

                log.excecao(ex);
            }
        }

        private void reconciliarCartaPrincipalSAP(CriarCartaDeCredito cartaDeCreditoPrincipal, Integer docEntry, Integer transNum) {
            ReconciliarCartaDeCredito reconciliarCartaPrincipal = cartaDeCreditoPrincipal.obterReconciliacao();

            reconciliarCartaPrincipal.setSrcObjAbsCartaCredito(docEntry);
            reconciliarCartaPrincipal.setTransId(transNum);
            reconciliarCartaPrincipal.integrar(this.reconciliacaoSapCallOut);
            //this.reconciliacaoSapCallOut.criar(reconciliarCartaPrincipal);
        }

        private void reconciliarCartaSecundariaSAP(CriarCartaDeCredito cartaDeCreditoSecundaria, Integer docEntry, Integer transNum) {
            ReconciliarCartaDeCredito reconciliarCartaSecundaria = cartaDeCreditoSecundaria.obterReconciliacao();

            reconciliarCartaSecundaria.setSrcObjAbsCartaCredito(docEntry);
            reconciliarCartaSecundaria.setTransId(transNum);
            reconciliarCartaSecundaria.setReconcileAmount(cartaDeCreditoSecundaria.obterPrecoUnitario());

            //this.reconciliacaoSapCallOut.criar(reconciliarCartaSecundaria);
            reconciliarCartaSecundaria.integrar(this.reconciliacaoSapCallOut);
        }
    }

    private class CartaDeCreditoFactory {
        private CartaDeCreditoWrapper cartaDeCredito;

        private CartaDeCreditoFactory(CartaDeCreditoWrapper cartaDeCredito) {
            this.cartaDeCredito = cartaDeCredito;
        }

        private Boolean isReducao() {
            return this.cartaDeCredito.obterOrigem() == CartaDeCreditoPickListsValues.REDUCAO_DIARIAS;
        }

        private Boolean isUpgradeDowngrade() {
            String origem = this.cartaDeCredito.obterOrigem();
            return origem == CartaDeCreditoPickListsValues.DOWNGRADE_PLANO || origem == CartaDeCreditoPickListsValues.UPGRADE_PLANO;
        }

        private Boolean isCancelamento(){
            return this.cartaDeCredito.obterOrigem() == CartaDeCreditoPickListsValues.CANCELAMENTO;
        }

        private Boolean isComplementoReserva() {
            return this.cartaDeCredito.obterOrigem() == CartaDeCreditoPickListsValues.COMPLEMENTO_RESERVA;
        }

        public CriarCartaDeCredito criarPrincipal() {
            CriarCartaDeCredito criarCartaDeCreditoReturn;

            if(isReducao()) {
                criarCartaDeCreditoReturn = new CriarCartaDeCreditoReducaoDeDiariasPrincipal(this.cartaDeCredito);
            }
            else if (isUpgradeDowngrade()) {
                criarCartaDeCreditoReturn = new CriarCartaDeCreditoUpgradeDowngradePrincipal(this.cartaDeCredito);
            }
            else if (isCancelamento()) {
                criarCartaDeCreditoReturn = new CriarCartaDeCreditoCancelamentoPrincipal(this.cartaDeCredito);
            }
            else if (isComplementoReserva()) {
                criarCartaDeCreditoReturn = new CriarCartaDeCreditoComplementoPrincipal(this.cartaDeCredito);
            }

            return criarCartaDeCreditoReturn;
        }

        public CriarCartaDeCredito criarSecundaria() {
            CriarCartaDeCredito criarCartaDeCreditoReturn;

            if(isReducao()) {
                criarCartaDeCreditoReturn = new CriarCartaDeCreditoReducaoDeDiariasSecundaria(this.cartaDeCredito);
            }
            else if (isUpgradeDowngrade()) {
                criarCartaDeCreditoReturn = new CriarCartaDeCreditoUpgradeDowngradeSecundaria(this.cartaDeCredito);
            }
            else if (isCancelamento()) {
                criarCartaDeCreditoReturn = new  CriarCartaDeCreditoCancelamentoSecundaria(this.cartaDeCredito);
            }

            return criarCartaDeCreditoReturn;
        }
    }

    public class CartaDeCreditoWrapper {
        private Carta_de_Credito__c cartaDeCredito;
        private ComplementoSAP__b parcelaComplementoReserva;

        public CartaDeCreditoWrapper (Carta_de_Credito__c cartaDeCredito) {
            this.cartaDeCredito = cartaDeCredito;

            // recupera a parcela relacionada ao complemento da reserva
            if (this.cartaDeCredito.Origem__c == CartaDeCreditoPickListsValues.COMPLEMENTO_RESERVA) {
                Resgate__c resgateRelacionado = [SELECT Id FROM Resgate__c WHERE CartaDeCredito__c =: this.cartaDeCredito.Id LIMIT 1];
                List<ComplementoSAP__b> resultComplementoDocs = [SELECT Id, DocEntry__c, DocNum__c, TransNum__c FROM ComplementoSAP__b WHERE Resgate__c =: resgateRelacionado.Id 
                                                                AND TipoDocumento__c =: TipoDocumentoSAPPickListValues.PARCELA];
                if (!resultComplementoDocs.isEmpty()) this.parcelaComplementoReserva = resultComplementoDocs[0];
            }
        }

        public void definirDocEntrySAP (Integer docEntrySAP) {
            cartaDeCredito.DocEntry_SAP__c = String.valueOf(docEntrySAP);
        }
        
        public void definirTransNumSAP (Integer transNum) {
            cartaDeCredito.TransNum_SAP__c = String.valueOf(transNum);
        }

        public void definirCriadoNoSAP (Boolean criadoNOSAP) {
            cartaDeCredito.Criado_No_SAP__c = criadoNOSAP;
        }

        public ComplementoSAP__b obterParcelaComplemento() {
            return this.parcelaComplementoReserva;
        }

        public String obterIdDoSAP () {
            return cartaDeCredito.Conta__r.Id_SAP__c;
        }

        public Date obterDataDeEmissao () {
            return cartaDeCredito.Data_de_emissao__c;
        }

        public Date obterDataDeValidade () {
            return cartaDeCredito.Data_de_validade__c;
        }

        public Decimal obterValorInicial () {
            return cartaDeCredito.Valor_inicial__c;
        }

        public Decimal obterValorPago () {
            return cartaDeCredito.Valor_pago__c;
        }

        public Decimal obterPrecoAbatidoDaAssinatura () {
            return cartaDeCredito.Caso__r.Assinatura__r.UnitPrice_SAP__c;
        }

        public Decimal obterPrecoAbatidoDaAssinaturaCancelada () {
            return cartaDeCredito.AssinaturaCancelada__r.Valor_Total_Liquido_da_Assinatura__c - cartaDeCredito.Valor_pago__c;
        }

        public Decimal obterReconcileAmountSAP () {
            return cartaDeCredito.ReconcileAmount_SAP__c;
        }

        public Decimal obterValorParcelaUnicaDasDiariasUtilizadas(){
            return cartaDeCredito.Valor_diarias_utilizadas__c;
        }

        public Integer obterDocEntryDaLinhaDeCotacao () {
            return Integer.valueOf(cartaDeCredito.Caso__r.Assinatura__r.SBQQ__OriginalQuoteLine__r.DocEntry__c);
        }

        public Integer obterDocEntryDaLinhaDeCotacaoDaNovaAssinatura () {
            return Integer.valueOf(cartaDeCredito.Caso__r.Assinatura_Gerada__r.SBQQ__OriginalQuoteLine__r.DocEntry__c);
        }

        public Integer obterTransNumDaLinhaDeCotacao () {
            return Integer.valueOf(cartaDeCredito.Caso__r.Assinatura__r.SBQQ__OriginalQuoteLine__r.TransNum__c);
        }

        public Integer obterTransNumDaLinhaDeCotacaoDaNovaAssinatura () {
            return Integer.valueOf(cartaDeCredito.Caso__r.Assinatura_Gerada__r.SBQQ__OriginalQuoteLine__r.TransNum__c);
        }

        public Integer obterDocEntryDaParcelaUnicaDasDiariasUtilizadas () {
            return Integer.valueOf(cartaDeCredito.DocEntry_para_diarias_utilzadas__c);
        }

        public Integer obterTransNumDaParcelaUnicaDasDiariasUtilizadas () {
            return Integer.valueOf(cartaDeCredito.TransNum_para_diarias_utilzadas__c);
        }

        public String obterOrigem () {
            return cartaDeCredito.Origem__c;
        }

        public Id obterIdDoCaso () {
            return cartaDeCredito.Caso__c;
        }

        public Id obterIdDaCarta () {
            return cartaDeCredito.Id;
        }

        public Decimal obterValorDaParcelaUnicaDaMulta () {
            
            return cartaDeCredito.Valor_total_multas__c;
        }

        public Carta_de_Credito__c obterCartaDeCredito () {
            return cartaDeCredito;
        }

        public Boolean temDiariasUtilizadas() {
            return cartaDeCredito.Valor_diarias_utilizadas__c != null && cartaDeCredito.Valor_diarias_utilizadas__c > 0;
        }

        public Boolean possuiMultas() {
            return cartaDeCredito.Valor_total_multas__c != null && cartaDeCredito.Valor_total_multas__c > 0;
        }
        
        public Boolean possuiCredito (){
            return (cartaDeCredito.Valor_pago__c - cartaDeCredito.Valor_diarias_utilizadas__c) > 0;
        }

        public Decimal obterCreditoRestante (){
            return cartaDeCredito.Valor_pago__c - cartaDeCredito.Valor_diarias_utilizadas__c;
        }

        public String obterTransNumDaParcelaUnicaDaMulta() {
            return cartaDeCredito.TransNum_para_multa__c;
        } 

        public String obterDocEntryDaParcelaUnicaDaMulta() {
            return cartaDeCredito.DocEntry_para_multa__c;
        } 

        public string obterDocEntryDaAssinaturaCancelada() {
            return cartaDeCredito.AssinaturaCancelada__r.SBQQ__OriginalQuoteLine__r.DocEntry__c;
        } 

        public String obterTransNumDaAssinaturaCancelada(){
            return cartaDeCredito.AssinaturaCancelada__r.SBQQ__OriginalQuoteLine__r.TransNum__c;
        } 
    }

    public abstract class CriarCartaDeCredito implements CriarCartaDeCreditoSAPCallout.ComandoInterface {
        protected CartaDeCreditoWrapper cartaDeCredito;

        public String obterCardCode () {
            return cartaDeCredito.obterIdDoSAP();
        }

        public Date obterDataDeEmissao () {
            return cartaDeCredito.obterDataDeEmissao();
        }

        public Date obterDataDeValidade () {
            return cartaDeCredito.obterDataDeValidade();
        }

        public String obterTextoLivre () {
            String modeloDoTextoLivre = obterModeloDeTextoLivre();

            return String.format(modeloDoTextoLivre, new String[] {
                cartaDeCredito.obterIdDoSAP()
            });
        }

        public abstract Decimal obterPrecoUnitario();
        protected abstract String obterModeloDeTextoLivre();
        public abstract ReconciliarCartaDeCredito obterReconciliacao();
    }

    public class CriarCartaDeCreditoReducaoDeDiariasPrincipal extends CriarCartaDeCredito {

        public CriarCartaDeCreditoReducaoDeDiariasPrincipal (CartaDeCreditoWrapper cartaDeCredito) {
            this.cartaDeCredito = cartaDeCredito;
        }

        protected override String obterModeloDeTextoLivre () {
            return 'Carta de crédito do cliente {0}.';
        }

        public override Decimal obterPrecoUnitario () {
            return cartaDeCredito.obterValorInicial();
        }

        public override ReconciliarCartaDeCredito obterReconciliacao() {
            return new ReconciliarCartaDeCreditoReducaoDeDiariasPrincipal(this.cartaDeCredito);
        }
    }

    public class CriarCartaDeCreditoUpgradeDowngradePrincipal extends CriarCartaDeCredito {

        public CriarCartaDeCreditoUpgradeDowngradePrincipal (CartaDeCreditoWrapper cartaDeCredito) {
            this.cartaDeCredito = cartaDeCredito;
        }

        protected override String obterModeloDeTextoLivre () {
            return 'Carta de crédito do cliente {0}.';
        }

        public override Decimal obterPrecoUnitario () {
            return cartaDeCredito.obterValorInicial();
        }

        public override ReconciliarCartaDeCredito obterReconciliacao() {
            return new ReconciliarCartaDeCreditoUpgradeDowngradePrincipal(this.cartaDeCredito);
        }
    }

    public class CriarCartaDeCreditoReducaoDeDiariasSecundaria extends CriarCartaDeCredito {

        public CriarCartaDeCreditoReducaoDeDiariasSecundaria (CartaDeCreditoWrapper cartaDeCredito) {
            this.cartaDeCredito = cartaDeCredito;
        }

        protected override String obterModeloDeTextoLivre () {
            return 'Abatimento por redução de diárias do cliente {0}.';
        }

        public override Decimal obterPrecoUnitario () {
            return cartaDeCredito.obterPrecoAbatidoDaAssinatura();
        }

        public override ReconciliarCartaDeCredito obterReconciliacao() {
            return new ReconciliarCartaDeCreditoReducaoDeDiariasSecundaria(this.cartaDeCredito);
        }
    }

    public class CriarCartaDeCreditoUpgradeDowngradeSecundaria extends CriarCartaDeCredito {

        public CriarCartaDeCreditoUpgradeDowngradeSecundaria (CartaDeCreditoWrapper cartaDeCredito) {
            this.cartaDeCredito = cartaDeCredito;
        }

        protected override String obterModeloDeTextoLivre () {
            return 'Abatimento por mudança de categoria do cliente {0}.';
        }

        public override Decimal obterPrecoUnitario () {
            return cartaDeCredito.obterPrecoAbatidoDaAssinatura();
        }

        public override ReconciliarCartaDeCredito obterReconciliacao() {
            return new ReconciliarCartaDeCreditoUpgradeDowngradeSecundaria(this.cartaDeCredito);
        }
    }

    public class CriarCartaDeCreditoCancelamentoPrincipal extends CriarCartaDeCredito {

        public CriarCartaDeCreditoCancelamentoPrincipal (CartaDeCreditoWrapper cartaDeCredito) {
            this.cartaDeCredito = cartaDeCredito;
        }

        protected override String obterModeloDeTextoLivre () {
            return 'Carta de crédito do cliente {0}.';
        }

        public override Decimal obterPrecoUnitario () {
            return cartaDeCredito.obterValorPago();
        }

        public override ReconciliarCartaDeCredito obterReconciliacao() {
            return new ReconciliarCartaDeCreditoCancelamentoPrincipal(this.cartaDeCredito, new ReconciliarCartaDeCreditoCancelamentoPrincipalMulta(this.cartaDeCredito));
        }
    }

    public class CriarCartaDeCreditoCancelamentoSecundaria extends CriarCartaDeCredito {

        public CriarCartaDeCreditoCancelamentoSecundaria (CartaDeCreditoWrapper cartaDeCredito) {
            this.cartaDeCredito = cartaDeCredito;
        }

        protected override String obterModeloDeTextoLivre () {
            return 'Abatimento por cancelamento de assinatura do cliente {0}.';
        }

        public override Decimal obterPrecoUnitario () {
            return cartaDeCredito.obterPrecoAbatidoDaAssinaturaCancelada();
        }

        public override ReconciliarCartaDeCredito obterReconciliacao() {
            return new ReconciliarCartaDeCreditoCancelamentoSecundaria(this.cartaDeCredito);
        }
    }

    public class CriarCartaDeCreditoComplementoPrincipal extends CriarCartaDeCredito {

        public CriarCartaDeCreditoComplementoPrincipal (CartaDeCreditoWrapper cartaDeCredito) {
            this.cartaDeCredito = cartaDeCredito;
        }

        protected override String obterModeloDeTextoLivre () {
            return 'Carta de crédito do cliente - Complemento de reserva {0}.';
        }

        public override Decimal obterPrecoUnitario () {
            return cartaDeCredito.obterValorInicial();
        }

        public override ReconciliarCartaDeCredito obterReconciliacao() {
            return new ReconciliarCartaDeCreditoComplementoReserva(this.cartaDeCredito);
        }
    }


    //Classes de Reconciliação

    public abstract class ReconciliarCartaDeCredito implements ReconciliacaoSAPCallOut.ComandoInterface {
        protected CartaDeCreditoWrapper cartaDeCredito;
        protected Integer srcObjAbsCartaDeCredito;
        protected Integer transId;
        protected Decimal reconcileAmount;

        public void setSrcObjAbsCartaCredito(Integer srcObjAbsCartaDeCredito) {
            this.srcObjAbsCartaDeCredito = srcObjAbsCartaDeCredito;
        }

        public void setTransId(Integer transId) {
            this.transId = transId;
        }

        public void setReconcileAmount(Decimal reconcileAmount) {
            this.reconcileAmount = reconcileAmount;
        }

        public String getShortName() {
            return this.cartaDeCredito.obterIdDoSAP();
        }

        public virtual Integer getSrcObjAbsParcelaUnica() {
            return this.cartaDeCredito.obterDocEntryDaLinhaDeCotacao();
        }

        public Integer getSrcObjAbsCartaCredito() {
            return this.srcObjAbsCartaDeCredito;
        }

        public virtual Integer getTransIdParcelaUnica() {
            return this.cartaDeCredito.obterTransNumDaLinhaDeCotacao();
        }

        public Integer getTransIdCartaCredito() {
            return this.transId;
        }

        public virtual Decimal getReconcileAmount() {
            return this.cartaDeCredito.obterReconcileAmountSAP()?.setScale(2);
        }

        public abstract void integrar(ReconciliacaoSAPCallOut.CalloutInterface callout);
    }

    public class ReconciliarCartaDeCreditoReducaoDeDiariasPrincipal extends ReconciliarCartaDeCredito {

        public ReconciliarCartaDeCreditoReducaoDeDiariasPrincipal(CartaDeCreditoWrapper cartaDeCredito) {
            this.cartaDeCredito = cartaDeCredito;
        }

        public override void integrar(ReconciliacaoSAPCallOut.CalloutInterface callout) {
            callout.criar(this);
        }
    }

    public class ReconciliarCartaDeCreditoReducaoDeDiariasSecundaria extends ReconciliarCartaDeCredito {

        public ReconciliarCartaDeCreditoReducaoDeDiariasSecundaria(CartaDeCreditoWrapper cartaDeCredito) {
            this.cartaDeCredito = cartaDeCredito;
        }

        public override Decimal getReconcileAmount() {
            return this.reconcileAmount;
        }

        public override void integrar(ReconciliacaoSAPCallOut.CalloutInterface callout) {
            callout.criar(this);
        }
    }

    public class ReconciliarCartaDeCreditoUpgradeDowngradePrincipal extends ReconciliarCartaDeCredito {

        public ReconciliarCartaDeCreditoUpgradeDowngradePrincipal(CartaDeCreditoWrapper cartaDeCredito) {
            this.cartaDeCredito = cartaDeCredito;
        }

        public override Integer getSrcObjAbsParcelaUnica() {
            return this.cartaDeCredito.obterDocEntryDaLinhaDeCotacaoDaNovaAssinatura();
        }

        public override Integer getTransIdParcelaUnica() {
            return this.cartaDeCredito.obterTransNumDaLinhaDeCotacaoDaNovaAssinatura();
        }

        public override void integrar(ReconciliacaoSAPCallOut.CalloutInterface callout) {
            callout.criar(this);
        }
    }

    public class ReconciliarCartaDeCreditoUpgradeDowngradeSecundaria extends ReconciliarCartaDeCredito {

        public ReconciliarCartaDeCreditoUpgradeDowngradeSecundaria(CartaDeCreditoWrapper cartaDeCredito) {
            this.cartaDeCredito = cartaDeCredito;
        }

        public override Decimal getReconcileAmount() {
            return this.reconcileAmount;
        }

        public override void integrar(ReconciliacaoSAPCallOut.CalloutInterface callout) {
            callout.criar(this);
        }
    }

    public class ReconciliarCartaDeCreditoCancelamentoPrincipal extends ReconciliarCartaDeCredito {
        private ReconciliarCartaDeCredito reconciliacaoMulta;

        public ReconciliarCartaDeCreditoCancelamentoPrincipal(CartaDeCreditoWrapper cartaDeCredito, ReconciliarCartaDeCredito reconciliacaoMulta) {
            this.cartaDeCredito = cartaDeCredito;
            this.reconciliacaoMulta = reconciliacaoMulta;
        }

        public override Integer getSrcObjAbsParcelaUnica() {
            return this.cartaDeCredito.obterDocEntryDaParcelaUnicaDasDiariasUtilizadas();
        }

        public override Integer getTransIdParcelaUnica() {
            return this.cartaDeCredito.obterTransNumDaParcelaUnicaDasDiariasUtilizadas();
        }

        public override Decimal getReconcileAmount() {
            if(this.cartaDeCredito.obterValorPago() >= this.cartaDeCredito.obterValorParcelaUnicaDasDiariasUtilizadas()){
                return this.cartaDeCredito.obterValorParcelaUnicaDasDiariasUtilizadas();
            }
            return this.cartaDeCredito.obterValorPago();
        }

        public override void integrar(ReconciliacaoSAPCallOut.CalloutInterface callout) {
            if(cartaDeCredito.temDiariasUtilizadas()) {
                callout.criar(this);
            }
            if(cartaDeCredito.possuiMultas() &&  cartaDeCredito.possuiCredito()) {
                reconciliacaoMulta.setSrcObjAbsCartaCredito(srcObjAbsCartaDeCredito);
                reconciliacaoMulta.setTransId(transId);
                reconciliacaoMulta.integrar(callout);
            }
        }
    }

    public class ReconciliarCartaDeCreditoCancelamentoPrincipalMulta extends ReconciliarCartaDeCredito {

        public ReconciliarCartaDeCreditoCancelamentoPrincipalMulta(CartaDeCreditoWrapper cartaDeCredito) {
            this.cartaDeCredito = cartaDeCredito;
        }

        public override Integer getSrcObjAbsParcelaUnica() {
            return Integer.valueOf(this.cartaDeCredito.obterDocEntryDaParcelaUnicaDaMulta());
        }

        public override Integer getTransIdParcelaUnica() {
            return Integer.valueOf(this.cartaDeCredito.obterTransNumDaParcelaUnicaDaMulta());
        }

        public override Decimal getReconcileAmount() {
            if(this.cartaDeCredito.obterCreditoRestante() >= this.cartaDeCredito.obterValorDaParcelaUnicaDaMulta()){
                return this.cartaDeCredito.obterValorDaParcelaUnicaDaMulta();
            }
            return this.cartaDeCredito.obterCreditoRestante();
        }

        public override void integrar(ReconciliacaoSAPCallOut.CalloutInterface callout) {
            callout.criar(this);
        }
    }

    public class ReconciliarCartaDeCreditoCancelamentoSecundaria extends ReconciliarCartaDeCredito {

        public ReconciliarCartaDeCreditoCancelamentoSecundaria(CartaDeCreditoWrapper cartaDeCredito) {
            this.cartaDeCredito = cartaDeCredito;
        }

        public override Integer getSrcObjAbsParcelaUnica() {
            return Integer.valueOf(this.cartaDeCredito.obterDocEntryDaAssinaturaCancelada());
        }

        public override Integer getTransIdParcelaUnica() {
            return Integer.valueOf(this.cartaDeCredito.obterTransNumDaAssinaturaCancelada());
        }

        public override Decimal getReconcileAmount() {
           return cartaDeCredito.obterPrecoAbatidoDaAssinaturaCancelada();
        }

        public override void integrar(ReconciliacaoSAPCallOut.CalloutInterface callout) {
            callout.criar(this);
        }
    }

    public class ReconciliarCartaDeCreditoComplementoReserva extends ReconciliarCartaDeCredito {

        public ReconciliarCartaDeCreditoComplementoReserva(CartaDeCreditoWrapper cartaDeCredito) {
            this.cartaDeCredito = cartaDeCredito;
        }

        public override Integer getSrcObjAbsParcelaUnica() {
            String docEntry = this.cartaDeCredito?.parcelaComplementoReserva?.DocEntry__c;
            return String.isNotEmpty(docEntry) ? Integer.valueOf(docEntry) : null;
        }

        public override Integer getTransIdParcelaUnica() {
            String transNum = this.cartaDeCredito?.parcelaComplementoReserva?.TransNum__c;
            return String.isNotEmpty(transNum) ? Integer.valueOf(transNum) : null;
        }

        public override Decimal getReconcileAmount() {
           return cartaDeCredito.obterValorInicial();
        }

        public override void integrar(ReconciliacaoSAPCallOut.CalloutInterface callout) {
            callout.criar(this);
        }
    }
}