/**
 * UseCase responsável por gerar as cartas de crédito no SAP baseado em um item de manutenção. 
 * Autor: Leonardo Barão
 * Data: 27/06/2023
 */
public class ItemDeManutencaoGerarCCSAPUseCase {
    Log log;
    ItemDeManutencaoRepository itemDeManutRepo;

    public ItemDeManutencaoGerarCCSAPUseCase(Log log) {
        this.log = log;
        this.itemDeManutRepo = new ItemDeManutencaoRepository();
    }

    public void executar(List<Item_de_manutencao__c> itensDeManutencao) {
        for (Item_de_manutencao__c item : itensDeManutencao) {
            if (tipoDeRegistroValoresPagos(item)) {
                Item_de_manutencao__c itemValoresPagos = this.itemDeManutRepo.obterPorId(item.Id);
                Item_de_manutencao__c itemMulta = obterItensDeManutencaoDoTipoMulta(item)[0];
                Item_de_manutencao__c itemDiariasUtilizadas = obterItensDeManutencaoDoTipoDiariasUtilizadas(item)[0];

                ItemDeManutencaoWrapper wrapper = new ItemDeManutencaoWrapper(itemValoresPagos, itemMulta, itemDiariasUtilizadas);

                ItemDeManutencaoGerarCCSAPUseCaseQueueable jobAsync = new ItemDeManutencaoGerarCCSAPUseCaseQueueable(wrapper, this.log);
    
                System.enqueueJob(jobAsync);                
            }
        }
    }

    private Boolean tipoDeRegistroValoresPagos(Item_de_manutencao__c item) {
        return item.RecordTypeId == ItemDeManutencaoTipoDeRegistro.VALORES_PAGOS && String.isEmpty(item.DocEntry__c);
    }

    private List<Item_de_manutencao__c> obterItensDeManutencaoDoTipoMulta(Item_de_manutencao__c item) {
        return this.itemDeManutRepo.obterItensDeManutencaoPorTipoDeRegistro(item.Conta__c, item.Assinatura__c, item.Caso__c, ItemDeManutencaoTipoDeRegistro.MULTA_NAO_COMPENSATORIA);
    }

    private List<Item_de_manutencao__c> obterItensDeManutencaoDoTipoDiariasUtilizadas(Item_de_manutencao__c item) {
        return this.itemDeManutRepo.obterItensDeManutencaoPorTipoDeRegistro(item.Conta__c, item.Assinatura__c, item.Caso__c, ItemDeManutencaoTipoDeRegistro.DIARIAS_UTILIZADAS);
    }

    public class ItemDeManutencaoGerarCCSAPUseCaseQueueable implements Queueable, Database.AllowsCallouts {
        Log log;
        ItemDeManutencaoWrapper itemDeManutencao;
        ItemDeManutencaoRepository itemDeManutRepo;
        CriarCartaDeCreditoSAPCallout criarCataDeCreditoSAPCallout;
        ReconciliacaoSAPCallOut reconciliacaoSapCallOut;

        public ItemDeManutencaoGerarCCSAPUseCaseQueueable(ItemDeManutencaoWrapper itemDeManutencao, Log log) {
            this.itemDeManutencao = itemDeManutencao;
            this.log = log;
            this.itemDeManutRepo = new ItemDeManutencaoRepository();
            this.criarCataDeCreditoSAPCallout = new CriarCartaDeCreditoSAPCallout(this.log);
            this.reconciliacaoSapCallOut = new ReconciliacaoSAPCallOut(this.log);
        }

        public void execute (QueueableContext context) {
            try {
                ItemDeManutencaoFactory factory = new ItemDeManutencaoFactory(this.itemDeManutencao);

                CriarCartaDeCredito cartaDeCreditoPrincipal = factory.criarPrincipal();
                CriarCartaDeCredito cartaDeCreditoSecundaria = factory.criarSecundaria();

                CriarCartaDeCreditoSAPCallout.CorpoDaRespostaInterface respostaDeCartaDeCreditoPrincipal = criarCataDeCreditoSAPCallout.criar(cartaDeCreditoPrincipal);
                CriarCartaDeCreditoSAPCallout.CorpoDaRespostaInterface respostaDeCartaDeCreditoSecundaria = criarCataDeCreditoSAPCallout.criar(cartaDeCreditoSecundaria, 22);

                Boolean integrouCartaDeCreditoPrincipalComSucesso = respostaDeCartaDeCreditoPrincipal != null;
                Boolean integrouCartaDeCreditoSecundariaComSucesso = respostaDeCartaDeCreditoSecundaria != null;

                if (integrouCartaDeCreditoPrincipalComSucesso) {
                    Boolean retornoReconciliacaoPrincipal = reconciliarCartaPrincipalSAP(
                                                                cartaDeCreditoPrincipal,
                                                                respostaDeCartaDeCreditoPrincipal.obterDocEntry(), 
                                                                respostaDeCartaDeCreditoPrincipal.obterTransNum()
                                                            );

                    this.itemDeManutencao.definirDocEntryPrimario(respostaDeCartaDeCreditoPrincipal.obterDocEntry());
                    this.itemDeManutencao.definirDocNumPrimario(respostaDeCartaDeCreditoPrincipal.obterDocNum());
                    this.itemDeManutencao.definirTransNumPrimario(respostaDeCartaDeCreditoPrincipal.obterTransNum());
                    this.itemDeManutencao.definirCreditoPrimarioReconciliado(retornoReconciliacaoPrincipal);                   
                }

                if (integrouCartaDeCreditoSecundariaComSucesso) {
                    Boolean retornoReconciliacaoSecundaria = reconciliarCartaSecundariaSAP(
                                                                cartaDeCreditoSecundaria,
                                                                respostaDeCartaDeCreditoSecundaria.obterDocEntry(), 
                                                                respostaDeCartaDeCreditoSecundaria.obterTransNum()
                                                            );

                    this.itemDeManutencao.definirDocEntrySecundario(respostaDeCartaDeCreditoSecundaria.obterDocEntry());
                    this.itemDeManutencao.definirDocNumSecundario(respostaDeCartaDeCreditoSecundaria.obterDocNum());
                    this.itemDeManutencao.definirTransNumSecundario(respostaDeCartaDeCreditoSecundaria.obterTransNum()); 
                    this.itemDeManutencao.definirCreditoSecundarioReconciliado(retornoReconciliacaoSecundaria);
                }

                this.itemDeManutRepo.atualizar(this.itemDeManutencao.obterItemDeManutencao());
            } catch (Exception ex) {
                this.log.excecaoSemSalvar(ex);
            } finally {
                this.log.setContaId(this.itemDeManutencao.obterContaId());
                this.log.setCasoId(this.itemDeManutencao.obterCasoId());
                this.log.salvar();
            }
        }

        private Boolean reconciliarCartaPrincipalSAP(CriarCartaDeCredito cartaDeCreditoPrincipal, Integer docEntry, Integer transNum) {
            ReconciliarCartaDeCredito reconciliarCartaPrincipal = cartaDeCreditoPrincipal.obterReconciliacao();

            reconciliarCartaPrincipal.setSrcObjAbsCartaCredito(docEntry);
            reconciliarCartaPrincipal.setTransId(transNum);
            return reconciliarCartaPrincipal.integrarComRetorno(this.reconciliacaoSapCallOut);
        }

        private Boolean reconciliarCartaSecundariaSAP(CriarCartaDeCredito cartaDeCreditoSecundaria, Integer docEntry, Integer transNum) {
            ReconciliarCartaDeCredito reconciliarCartaSecundaria = cartaDeCreditoSecundaria.obterReconciliacao();

            reconciliarCartaSecundaria.setSrcObjAbsCartaCredito(docEntry);
            reconciliarCartaSecundaria.setTransId(transNum);
            reconciliarCartaSecundaria.setReconcileAmount(cartaDeCreditoSecundaria.obterPrecoUnitario());
            return reconciliarCartaSecundaria.integrarComRetorno(this.reconciliacaoSapCallOut);
        }
    }

    public class ItemDeManutencaoFactory {
        private ItemDeManutencaoWrapper itemDeManutencao;

        public ItemDeManutencaoFactory(ItemDeManutencaoWrapper itemDeManutencao) {
            this.itemDeManutencao = itemDeManutencao;
        }

        public CriarCartaDeCredito criarPrincipal() {
            return new CriarCartaDeCreditoCancelamentoPrincipal(this.itemDeManutencao);
        }

        public CriarCartaDeCredito criarSecundaria() {
            return new CriarCartaDeCreditoCancelamentoSecundaria(this.itemDeManutencao);
        }
    }

    public class ItemDeManutencaoWrapper {
        private Item_de_manutencao__c itemDeManutencao;
        private Item_de_manutencao__c itemDeManutencaoMulta;
        private Item_de_manutencao__c itemDeManutencaoDiariasUtilizadas;

        public ItemDeManutencaoWrapper(Item_de_manutencao__c itemDeManutencao, Item_de_manutencao__c itemDeManutencaoMulta, Item_de_manutencao__c itemDeManutencaoDiariasUtilizadas) {
            this.itemDeManutencao = itemDeManutencao;
            this.itemDeManutencaoMulta = itemDeManutencaoMulta;
            this.itemDeManutencaoDiariasUtilizadas = itemDeManutencaoDiariasUtilizadas;
        }

        public void definirDocEntryPrimario(Integer docEntrySAP) {
            itemDeManutencao.DocEntry_primario__c = String.valueOf(docEntrySAP);
        }

        public void definirDocNumPrimario(Integer docNumSAP) {
            itemDeManutencao.DocNum_primario__c = String.valueOf(docNumSAP);
        }

        public void definirTransNumPrimario(Integer transNumSAP) {
            itemDeManutencao.TransNum_primario__c = String.valueOf(transNumSAP);
        }

        public void definirDocEntrySecundario(Integer docEntrySAP) {
            itemDeManutencao.DocEntry_secundario__c = String.valueOf(docEntrySAP);
        }

        public void definirDocNumSecundario(Integer docNumSAP) {
            itemDeManutencao.DocNum_secundario__c = String.valueOf(docNumSAP);
        }

        public void definirTransNumSecundario(Integer transNumSAP) {
            itemDeManutencao.TransNum_secundario__c = String.valueOf(transNumSAP);
        }

        public void definirCreditoPrimarioReconciliado(Boolean retorno) {
            itemDeManutencao.Credito_primario_reconciliado__c = retorno;
        }

        public void definirCreditoSecundarioReconciliado(Boolean retorno) {
            itemDeManutencao.Credito_secundario_reconciliado__c = retorno;
        }

        public Date obterDataDeEmissao() {
            return Date.today();
        }

        public Date obterDataDeValidade() {
            return Date.today().addMonths(3);
        }

        public Decimal obterValorPrimario() {
            return itemDeManutencao.Valor_primario__c;
        }

        public Decimal obterValorSecundario() {
            return itemDeManutencao.Valor_secundario__c;
        }

        public Decimal obterValorMulta() {
            return itemDeManutencaoMulta.Valor__c;
        }

        public Decimal obterValorDiariasUtilizadas() {
            return itemDeManutencaoDiariasUtilizadas.Valor__c;
        }

        public String obterIdSAP() {
            return itemDeManutencao.Conta__r.Id_SAP__c;
        }

        public Id obterContaId() {
            return itemDeManutencao.Conta__c;
        }

        public Id obterCasoId() {
            return itemDeManutencao.Caso__c;
        }

        public Integer obterDocEntryDaParcelaUnicaDasDiariasUtilizadas() {
            return Integer.valueOf(itemDeManutencaoDiariasUtilizadas.DocEntry__c);
        }

        public Integer obterTransNumDaParcelaUnicaDasDiariasUtilizadas() {
            return Integer.valueOf(itemDeManutencaoDiariasUtilizadas.TransNum__c);
        }

        public Item_de_manutencao__c obterItemDeManutencao() {
            return itemDeManutencao;
        }

        public Boolean temDiariasUtilizadas() {
            return itemDeManutencaoDiariasUtilizadas.Valor__c != null && itemDeManutencaoDiariasUtilizadas.Valor__c > 0;
        }

        public Boolean possuiMultas() {
            return itemDeManutencaoMulta.Valor__c != null && itemDeManutencaoMulta.Valor__c > 0;
        }
        
        public Boolean possuiCredito() {
            return (itemDeManutencao.Valor_primario__c - itemDeManutencaoDiariasUtilizadas.Valor__c) > 0;
        }

        public Decimal obterCreditoRestante() {
            return itemDeManutencao.Valor_primario__c - itemDeManutencaoDiariasUtilizadas.Valor__c;
        }

        public String obterTransNumDaParcelaUnicaDaMulta() {
            return itemDeManutencaoMulta.TransNum__c;
        } 

        public String obterDocEntryDaParcelaUnicaDaMulta() {
            return itemDeManutencaoMulta.DocEntry__c;
        } 

        public String obterDocEntryDaAssinaturaCancelada() {
            return itemDeManutencao.Assinatura__r.SBQQ__OriginalQuoteLine__r.DocEntry__c;
        } 

        public String obterTransNumDaAssinaturaCancelada() {
            return itemDeManutencao.Assinatura__r.SBQQ__OriginalQuoteLine__r.TransNum__c;
        } 
    }

    public abstract class CriarCartaDeCredito implements CriarCartaDeCreditoSAPCallout.ComandoInterface {
        protected ItemDeManutencaoWrapper itemDeManutencao;

        public String obterCardCode() {
            return this.itemDeManutencao.obterIdSAP();
        }

        public Date obterDataDeEmissao() {
            return this.itemDeManutencao.obterDataDeEmissao();
        }

        public Date obterDataDeValidade() {
            return this.itemDeManutencao.obterDataDeValidade();
        }

        public String obterTextoLivre() {
            String modeloDoTextoLivre = obterModeloDeTextoLivre();

            return String.format(modeloDoTextoLivre, new String[] {
                this.itemDeManutencao.obterIdSAP()
            });
        }

        public abstract Decimal obterPrecoUnitario();
        protected abstract String obterModeloDeTextoLivre();
        public abstract ReconciliarCartaDeCredito obterReconciliacao();
    }

    public abstract class ReconciliarCartaDeCredito implements ReconciliacaoSAPCallOut.ComandoInterface {
        protected ItemDeManutencaoWrapper itemDeManutencao;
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
            return this.itemDeManutencao.obterIdSAP();
        }

        public Integer getSrcObjAbsCartaCredito() {
            return this.srcObjAbsCartaDeCredito;
        }

        public Integer getTransIdCartaCredito() {
            return this.transId;
        }

        public abstract Integer getSrcObjAbsParcelaUnica();
        public abstract Integer getTransIdParcelaUnica();
        public abstract Decimal getReconcileAmount();

        public virtual void integrar(ReconciliacaoSAPCallOut callout) { }
        public virtual Boolean integrarComRetorno(ReconciliacaoSAPCallOut callout) { return false; }
    }

    public class CriarCartaDeCreditoCancelamentoPrincipal extends CriarCartaDeCredito {

        public CriarCartaDeCreditoCancelamentoPrincipal(ItemDeManutencaoWrapper itemDeManutencao) {
            this.itemDeManutencao = itemDeManutencao;
        }

        protected override String obterModeloDeTextoLivre() {
            return 'Carta de crédito do cliente {0}.';
        }

        public override Decimal obterPrecoUnitario() {
            return this.itemDeManutencao.obterValorPrimario();
        }

        public override ReconciliarCartaDeCredito obterReconciliacao() {
            return new ReconciliarCartaDeCreditoCancelamentoPrincipal(this.itemDeManutencao, new ReconciliarCartaDeCreditoCancelamentoPrincipalMulta(this.itemDeManutencao));
        }
    }

    public class CriarCartaDeCreditoCancelamentoSecundaria extends CriarCartaDeCredito {

        public CriarCartaDeCreditoCancelamentoSecundaria(ItemDeManutencaoWrapper itemDeManutencao) {
            this.itemDeManutencao = itemDeManutencao;
        }

        protected override String obterModeloDeTextoLivre() {
            return 'Abatimento por cancelamento de assinatura do cliente {0}.';
        }

        public override Decimal obterPrecoUnitario() {
            return this.itemDeManutencao.obterValorSecundario();
        }

        public override ReconciliarCartaDeCredito obterReconciliacao() {
            return new ReconciliarCartaDeCreditoCancelamentoSecundaria(this.itemDeManutencao);
        }
    }

    public class ReconciliarCartaDeCreditoCancelamentoPrincipal extends ReconciliarCartaDeCredito {
        private ReconciliarCartaDeCredito reconciliacaoMulta;

        public ReconciliarCartaDeCreditoCancelamentoPrincipal(ItemDeManutencaoWrapper itemDeManutencao, ReconciliarCartaDeCredito reconciliacaoMulta) {
            this.itemDeManutencao = itemDeManutencao;
            this.reconciliacaoMulta = reconciliacaoMulta;
        }

        public override Integer getSrcObjAbsParcelaUnica() {
            return this.itemDeManutencao.obterDocEntryDaParcelaUnicaDasDiariasUtilizadas();
        }

        public override Integer getTransIdParcelaUnica() {
            return this.itemDeManutencao.obterTransNumDaParcelaUnicaDasDiariasUtilizadas();
        }

        public override Decimal getReconcileAmount() {
            if (this.itemDeManutencao.obterValorPrimario() >= this.itemDeManutencao.obterValorDiariasUtilizadas()) {
                return this.itemDeManutencao.obterValorDiariasUtilizadas();
            }
            return this.itemDeManutencao.obterValorPrimario();
        }

        public override Boolean integrarComRetorno(ReconciliacaoSAPCallOut callout) {
            if (this.itemDeManutencao.possuiMultas() && this.itemDeManutencao.possuiCredito()) {
                this.reconciliacaoMulta.setSrcObjAbsCartaCredito(srcObjAbsCartaDeCredito);
                this.reconciliacaoMulta.setTransId(transId);
                this.reconciliacaoMulta.integrar(callout);
            }

            if (this.itemDeManutencao.temDiariasUtilizadas()) {
                return callout.criarComRetorno(this);
            }

            return false;
        }
    }

    public class ReconciliarCartaDeCreditoCancelamentoPrincipalMulta extends ReconciliarCartaDeCredito {

        public ReconciliarCartaDeCreditoCancelamentoPrincipalMulta(ItemDeManutencaoWrapper itemDeManutencao) {
            this.itemDeManutencao = itemDeManutencao;
        }

        public override Integer getSrcObjAbsParcelaUnica() {
            return Integer.valueOf(this.itemDeManutencao.obterDocEntryDaParcelaUnicaDaMulta());
        }

        public override Integer getTransIdParcelaUnica() {
            return Integer.valueOf(this.itemDeManutencao.obterTransNumDaParcelaUnicaDaMulta());
        }

        public override Decimal getReconcileAmount() {
            if(this.itemDeManutencao.obterCreditoRestante() >= this.itemDeManutencao.obterValorMulta()){
                return this.itemDeManutencao.obterValorMulta();
            }
            return this.itemDeManutencao.obterCreditoRestante();
        }

        public override void integrar(ReconciliacaoSAPCallOut callout) {
            callout.criar(this);
        }
    }

    public class ReconciliarCartaDeCreditoCancelamentoSecundaria extends ReconciliarCartaDeCredito {

        public ReconciliarCartaDeCreditoCancelamentoSecundaria(ItemDeManutencaoWrapper itemDeManutencao) {
            this.itemDeManutencao = itemDeManutencao;
        }

        public override Integer getSrcObjAbsParcelaUnica() {
            return Integer.valueOf(this.itemDeManutencao.obterDocEntryDaAssinaturaCancelada());
        }

        public override Integer getTransIdParcelaUnica() {
            return Integer.valueOf(this.itemDeManutencao.obterTransNumDaAssinaturaCancelada());
        }

        public override Decimal getReconcileAmount() {
           return this.itemDeManutencao.obterValorSecundario();
        }

        public override Boolean integrarComRetorno(ReconciliacaoSAPCallOut callout) {
            return callout.criarComRetorno(this);
        }
    }
}