/**
 * UseCase responsável por gerar as cartas de crédito no SAP baseado em um item de manutenção. 
 * Autor: Leonardo Barão
 * Data: 27/06/2023
 */
public class ItemDeManutencaoGerarCCSAPUseCase {
    Log log;

    public ItemDeManutencaoGerarCCSAPUseCase(Log log) {
        this.log = log;
    }

    public void executar(List<Item_de_manutencao__c> itensDeManutencao) {
        ItemDeManutencaoGerarCCSAPUseCaseQueueable jobAsync = new ItemDeManutencaoGerarCCSAPUseCaseQueueable(itensDeManutencao, this.log);
        System.enqueueJob(jobAsync);                
    }

    public class ItemDeManutencaoGerarCCSAPUseCaseQueueable implements Queueable, Database.AllowsCallouts {
        Log log;
        ItemDeManutencaoWrapper itemDeManutencao;
        ItemDeManutencaoRepository itemDeManutRepo;
        CriarCartaDeCreditoSAPCallout criarCataDeCreditoSAPCallout;
        ReconciliacaoSAPCallOut reconciliacaoSapCallOut;
        List<Item_de_manutencao__c> itensDeManutencao;
        List<Item_de_manutencao__c> itensDeManutencaoAtualizar;

        public ItemDeManutencaoGerarCCSAPUseCaseQueueable(List<Item_de_manutencao__c> itensDeManutencao, Log log) {
            this.itensDeManutencao = itensDeManutencao;
            this.log = log;
            this.itemDeManutRepo = new ItemDeManutencaoRepository();
            this.criarCataDeCreditoSAPCallout = new CriarCartaDeCreditoSAPCallout(this.log);
            this.reconciliacaoSapCallOut = new ReconciliacaoSAPCallOut(this.log);
            this.itensDeManutencaoAtualizar = new List<Item_de_manutencao__c>();
        }

        public void execute (QueueableContext context) {
            try {
                for (Item_de_manutencao__c item : itensDeManutencao) {
                    if (tipoDeRegistroValoresPagos(item)) {
                        Item_de_manutencao__c itemValoresPagos = this.itemDeManutRepo.obterPorId(item.Id);
                        Item_de_manutencao__c itemMulta = obterItemDeManutencaoDoTipoMulta(itemValoresPagos);
                        Item_de_manutencao__c itemDiariasUtilizadas = obterItemDeManutencaoDoTipoDiariasUtilizadas(itemValoresPagos);
        
                        this.itemDeManutencao = new ItemDeManutencaoWrapper(itemValoresPagos, itemMulta, itemDiariasUtilizadas);

                        ItemDeManutencaoFactory factory = new ItemDeManutencaoFactory(this.itemDeManutencao);

                        CriarCartaDeCredito cartaDeCreditoPrincipal = factory.criarPrincipal();
                        CriarCartaDeCredito cartaDeCreditoSecundaria = factory.criarSecundaria();
        
                        CriarCartaDeCreditoSAPCallout.CorpoDaRespostaInterface respostaDeCartaDeCreditoPrincipal = criarCataDeCreditoSAPCallout.criar(cartaDeCreditoPrincipal);
                        CriarCartaDeCreditoSAPCallout.CorpoDaRespostaInterface respostaDeCartaDeCreditoSecundaria = criarCataDeCreditoSAPCallout.criar(cartaDeCreditoSecundaria, 22);
        
                        Boolean integrouCartaDeCreditoPrincipalComSucesso = respostaDeCartaDeCreditoPrincipal != null;
                        Boolean integrouCartaDeCreditoSecundariaComSucesso = respostaDeCartaDeCreditoSecundaria != null;
        
                        if (integrouCartaDeCreditoPrincipalComSucesso) {
                            Boolean retornoReconciliacaoPrincipalDiariasUtilizadas = reconciliarDiariasUtilizadasSAP(
                                                                                        cartaDeCreditoPrincipal,
                                                                                        respostaDeCartaDeCreditoPrincipal.obterDocEntry(), 
                                                                                        respostaDeCartaDeCreditoPrincipal.obterTransNum()
                                                                                    );
        
                            Boolean retornoReconciliacaoPrincipalMulta = reconciliarMultaNaoCompensatoriaSAP(
                                                                            respostaDeCartaDeCreditoPrincipal.obterDocEntry(), 
                                                                            respostaDeCartaDeCreditoPrincipal.obterTransNum()
                                                                        );
        
                            this.itemDeManutencao.definirDocEntryPrimario(respostaDeCartaDeCreditoPrincipal.obterDocEntry());
                            this.itemDeManutencao.definirDocNumPrimario(respostaDeCartaDeCreditoPrincipal.obterDocNum());
                            this.itemDeManutencao.definirTransNumPrimario(respostaDeCartaDeCreditoPrincipal.obterTransNum());
                            this.itemDeManutencao.definirDiariasUtilizadasReconciliadas(retornoReconciliacaoPrincipalDiariasUtilizadas);
                            this.itemDeManutencao.definirMultaNaoCompensatoriaReconciliada(retornoReconciliacaoPrincipalMulta);
                        }
        
                        if (integrouCartaDeCreditoSecundariaComSucesso) {
                            Boolean retornoReconciliacaoSecundariaAssinatura = reconciliarAssinaturaSAP(
                                                                                    cartaDeCreditoSecundaria,
                                                                                    respostaDeCartaDeCreditoSecundaria.obterDocEntry(), 
                                                                                    respostaDeCartaDeCreditoSecundaria.obterTransNum()
                                                                                );
        
                            this.itemDeManutencao.definirDocEntrySecundario(respostaDeCartaDeCreditoSecundaria.obterDocEntry());
                            this.itemDeManutencao.definirDocNumSecundario(respostaDeCartaDeCreditoSecundaria.obterDocNum());
                            this.itemDeManutencao.definirTransNumSecundario(respostaDeCartaDeCreditoSecundaria.obterTransNum()); 
                            this.itemDeManutencao.definirAssinaturaReconciliada(retornoReconciliacaoSecundariaAssinatura);
                        }

                        this.itensDeManutencaoAtualizar.add(this.itemDeManutencao.obterItemDeManutencao());
                    }
                }

                if (!this.itensDeManutencaoAtualizar.isEmpty()) {
                    this.itemDeManutRepo.atualizar(this.itensDeManutencaoAtualizar);
                }
            } catch (Exception ex) {
                this.log.excecaoSemSalvar(ex);
            } finally {
                if (this.itemDeManutencao != null) {
                    this.log.setContaId(this.itemDeManutencao.obterContaId());
                    this.log.setCasoId(this.itemDeManutencao.obterCasoId());
                }
                
                this.log.salvar();
            }
        }

        // reconciliar carta principal diarias utilizadas
        private Boolean reconciliarDiariasUtilizadasSAP(CriarCartaDeCredito cartaDeCreditoPrincipal, Integer docEntry, Integer transNum) {
            ReconciliarCartaDeCredito reconciliarCartaPrincipal = cartaDeCreditoPrincipal.obterReconciliacao();

            reconciliarCartaPrincipal.setSrcObjAbsCartaCredito(docEntry);
            reconciliarCartaPrincipal.setTransId(transNum);
            return reconciliarCartaPrincipal.integrarComRetorno(this.reconciliacaoSapCallOut);
        }

        // reconciliar carta principal multa
        private Boolean reconciliarMultaNaoCompensatoriaSAP(Integer docEntry, Integer transNum) {
            ReconciliarCartaDeCredito reconciliarCartaPrincipalMulta = new ReconciliarCartaDeCreditoCancelamentoPrincipalMulta(this.itemDeManutencao);

            reconciliarCartaPrincipalMulta.setSrcObjAbsCartaCredito(docEntry);
            reconciliarCartaPrincipalMulta.setTransId(transNum);
            return reconciliarCartaPrincipalMulta.integrarComRetorno(this.reconciliacaoSapCallOut);
        }

        // reconciliar carta secundaria assinatura
        private Boolean reconciliarAssinaturaSAP(CriarCartaDeCredito cartaDeCreditoSecundaria, Integer docEntry, Integer transNum) {
            ReconciliarCartaDeCredito reconciliarCartaSecundaria = cartaDeCreditoSecundaria.obterReconciliacao();

            reconciliarCartaSecundaria.setSrcObjAbsCartaCredito(docEntry);
            reconciliarCartaSecundaria.setTransId(transNum);
            reconciliarCartaSecundaria.setReconcileAmount(cartaDeCreditoSecundaria.obterPrecoUnitario());
            return reconciliarCartaSecundaria.integrarComRetorno(this.reconciliacaoSapCallOut);
        }

        private Boolean tipoDeRegistroValoresPagos(Item_de_manutencao__c item) {
            return item.RecordTypeId == ItemDeManutencaoTipoDeRegistro.VALORES_PAGOS && String.isEmpty(item.DocEntry_primario__c);
        }
    
        private Item_de_manutencao__c obterItemDeManutencaoDoTipoMulta(Item_de_manutencao__c item) {
            List<Item_de_manutencao__c> itens = this.itemDeManutRepo.obterItensDeManutencaoPorTipoDeRegistro(item.Conta__c, item.Assinatura__c, item.Caso__c, ItemDeManutencaoTipoDeRegistro.MULTA_NAO_COMPENSATORIA);
    
            if (!itens.isEmpty()) {
                return itens[0];
            }
            
            return null;
        }
    
        private Item_de_manutencao__c obterItemDeManutencaoDoTipoDiariasUtilizadas(Item_de_manutencao__c item) {
            List<Item_de_manutencao__c> itens = this.itemDeManutRepo.obterItensDeManutencaoPorTipoDeRegistro(item.Conta__c, item.Assinatura__c, item.Caso__c, ItemDeManutencaoTipoDeRegistro.DIARIAS_UTILIZADAS);
    
            if (!itens.isEmpty()) {
                return itens[0];
            }
            
            return null;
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

        public void definirDiariasUtilizadasReconciliadas(Boolean retorno) {
            itemDeManutencao.Diarias_utilizadas_reconciliadas__c = retorno;
        }

        public void definirMultaNaoCompensatoriaReconciliada(Boolean retorno) {
            itemDeManutencao.Multa_nao_compensatoria_reconciliada__c = retorno;
        }

        public void definirAssinaturaReconciliada(Boolean retorno) {
            itemDeManutencao.Assinatura_reconciliada__c = retorno;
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
            return itemDeManutencaoMulta?.Valor__c != null ? itemDeManutencaoMulta.Valor__c : 0;
        }

        public Decimal obterValorDiariasUtilizadas() {
            return itemDeManutencaoDiariasUtilizadas?.Valor__c != null ? itemDeManutencaoDiariasUtilizadas.Valor__c : 0;
        }

        public String obterIdSAP() {
            return itemDeManutencao.Conta__r.Id_SAP_txt__c ?? itemDeManutencao.Conta__r.Id_SAP__c;
        }

        public Id obterContaId() {
            return itemDeManutencao.Conta__c;
        }

        public Id obterCasoId() {
            return itemDeManutencao.Caso__c;
        }

        public Integer obterDocEntryDaParcelaUnicaDasDiariasUtilizadas() {
            return itemDeManutencaoDiariasUtilizadas?.DocEntry__c != null ? Integer.valueOf(itemDeManutencaoDiariasUtilizadas.DocEntry__c) : null;
        }

        public Integer obterTransNumDaParcelaUnicaDasDiariasUtilizadas() {
            return itemDeManutencaoDiariasUtilizadas?.TransNum__c != null ? Integer.valueOf(itemDeManutencaoDiariasUtilizadas.TransNum__c) : null;
        }

        public Item_de_manutencao__c obterItemDeManutencao() {
            return itemDeManutencao;
        }

        public Boolean temDiariasUtilizadas() {
            return itemDeManutencaoDiariasUtilizadas?.Valor__c != null && itemDeManutencaoDiariasUtilizadas.Valor__c > 0;
        }

        public Boolean possuiMultas() {
            return itemDeManutencaoMulta?.Valor__c != null && itemDeManutencaoMulta.Valor__c > 0;
        }
        
        public Boolean possuiCredito() {
            return (itemDeManutencao.Valor_primario__c - obterValorDiariasUtilizadas()) > 0;
        }

        public Decimal obterCreditoRestante() {
            return itemDeManutencao.Valor_primario__c - obterValorDiariasUtilizadas();
        }

        public Integer obterTransNumDaParcelaUnicaDaMulta() {
            return itemDeManutencaoMulta?.TransNum__c != null ? Integer.valueOf(itemDeManutencaoMulta.TransNum__c) : null;
        } 

        public Integer obterDocEntryDaParcelaUnicaDaMulta() {
            return itemDeManutencaoMulta?.DocEntry__c != null ? Integer.valueOf(itemDeManutencaoMulta.DocEntry__c) : null;
        } 

        public Integer obterDocEntryDaAssinaturaCancelada() {
            return itemDeManutencao?.Assinatura__r?.SBQQ__OriginalQuoteLine__r?.DocEntry__c != null ? Integer.valueOf(itemDeManutencao.Assinatura__r.SBQQ__OriginalQuoteLine__r.DocEntry__c) : null;
        } 

        public Integer obterTransNumDaAssinaturaCancelada() {
            return itemDeManutencao?.Assinatura__r?.SBQQ__OriginalQuoteLine__r?.TransNum__c != null ? Integer.valueOf(itemDeManutencao.Assinatura__r.SBQQ__OriginalQuoteLine__r.TransNum__c) : null;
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
            return new ReconciliarCartaDeCreditoCancelamentoPrincipal(this.itemDeManutencao);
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
        public ReconciliarCartaDeCreditoCancelamentoPrincipal(ItemDeManutencaoWrapper itemDeManutencao) {
            this.itemDeManutencao = itemDeManutencao;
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
            return this.itemDeManutencao.obterDocEntryDaParcelaUnicaDaMulta();
        }

        public override Integer getTransIdParcelaUnica() {
            return this.itemDeManutencao.obterTransNumDaParcelaUnicaDaMulta();
        }

        public override Decimal getReconcileAmount() {
            if(this.itemDeManutencao.obterCreditoRestante() >= this.itemDeManutencao.obterValorMulta()){
                return this.itemDeManutencao.obterValorMulta();
            }
            return this.itemDeManutencao.obterCreditoRestante();
        }

        public override Boolean integrarComRetorno(ReconciliacaoSAPCallOut callout) {
            if (this.itemDeManutencao.possuiMultas() && this.itemDeManutencao.possuiCredito()) {
                return callout.criarComRetorno(this);
            }

            return false;
        }
    }

    public class ReconciliarCartaDeCreditoCancelamentoSecundaria extends ReconciliarCartaDeCredito {

        public ReconciliarCartaDeCreditoCancelamentoSecundaria(ItemDeManutencaoWrapper itemDeManutencao) {
            this.itemDeManutencao = itemDeManutencao;
        }

        public override Integer getSrcObjAbsParcelaUnica() {
            return this.itemDeManutencao.obterDocEntryDaAssinaturaCancelada();
        }

        public override Integer getTransIdParcelaUnica() {
            return this.itemDeManutencao.obterTransNumDaAssinaturaCancelada();
        }

        public override Decimal getReconcileAmount() {
           return this.itemDeManutencao.obterValorSecundario();
        }

        public override Boolean integrarComRetorno(ReconciliacaoSAPCallOut callout) {
            return callout.criarComRetorno(this);
        }
    }
}