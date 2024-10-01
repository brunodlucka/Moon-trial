/**
 * Classe utilizada para preencher o Big Object MigracaoPlanoVindi__b com o preview das assinaturas com seus descontos na Vindi.
 * Autor: Leonardo Barão
 * Data: 11/09/2024
 */
public class PopularPreviewVindiMigracaoPlano {

    @future(callout=true)
    public static void executarAsync(Id assinaturaId, String productItemIdOriginal, String productItemIdCorrente) {
        new PreviewVindiMigracaoPlano(assinaturaId, productItemIdOriginal, productItemIdCorrente).executar();
    }

    public class PreviewVindiMigracaoPlano {
        SBQQ__Subscription__c assinatura;
        Map<String, PreviewVindi> mapPreviewVindi;
        String assinaturaVindiId;

        Log log;
        ProdutoAssinaturaVindiCallout produtoAssinaturaVindiCallout;
        FaturaVindiCallout faturaVindiCallout;

        public PreviewVindiMigracaoPlano(Id assinaturaId, String productItemIdOriginal, String productItemIdCorrente) {
            this.mapPreviewVindi = new Map<String, PreviewVindi>();
            if (String.isNotEmpty(productItemIdOriginal)) this.mapPreviewVindi.put(productItemIdOriginal, new PreviewVindi());
            if (String.isNotEmpty(productItemIdCorrente)) this.mapPreviewVindi.put(productItemIdCorrente, new PreviewVindi());

            this.log = new Log();
            this.produtoAssinaturaVindiCallout = new ProdutoAssinaturaVindiCallout(this.log);
            this.faturaVindiCallout = new FaturaVindiCallout(this.log);
            this.assinatura = new SubscriptionRepository().obterPorId(assinaturaId);
            this.assinaturaVindiId = this.assinatura?.SBQQ__Account__r?.Id_Assinatura_Vindi__c;
        }

        public void executar() {
            try {
                if (String.isNotEmpty(this.assinaturaVindiId) && !this.mapPreviewVindi.isEmpty()) {
                    consultarProductItemNaVindi();
                    consultarFaturasPagasPorProductItem();
                    preencherPreview();
                }
            } catch (Exception ex) {
                this.log.excecaoSemSalvar(ex);
            } finally {
                this.log.setContaId(this.assinatura.SBQQ__Account__c);
                this.log.salvar();
            }
        }

        private void consultarProductItemNaVindi() {
            for (String productItemId : this.mapPreviewVindi.keySet()) {
                ProdutoAssinaturaVindiCallout.ProductItemResponse itemResp = this.produtoAssinaturaVindiCallout.obterPorItemDaAssinatura(productItemId);

                if (itemResp.integrouComSucesso()) {
                    PreviewVindi previewVindi = new PreviewVindi();
                    previewVindi.productItemId = itemResp.product_item.id;
                    previewVindi.valorProductItem = itemResp.product_item.pricing_schema.price * itemResp.product_item.quantity;
                    previewVindi.ciclosUtilizados = itemResp.product_item.uses;
                    previewVindi.ciclos = itemResp.product_item.cycles;
                    previewVindi.ciclosPagos = 0;
                    previewVindi.valorPago = 0;
                    previewVindi.mapItensDesconto = new Map<String, PreviewVindiItem>();

                    if (!itemResp.product_item.discounts.isEmpty()) {
                        for (ProdutoAssinaturaVindiCallout.Discount itemDesc : itemResp.product_item.discounts) {
                            PreviewVindiItem previewVindiItem = new PreviewVindiItem();
                            previewVindiItem.descontoItemId = itemDesc.id;
                            previewVindiItem.ciclosDesconto = itemDesc.cycles;
                            
                            if (itemDesc.percentage != null) {
                                previewVindiItem.valorDescontoTotal = itemDesc.cycles * (previewVindi.valorProductItem * (itemDesc.percentage / 100));
                            } else {
                                previewVindiItem.valorDescontoTotal = itemDesc.cycles * itemDesc.amount;
                            }
    
                            previewVindiItem.ciclosDescontoUtilizado = 0;
                            previewVindiItem.valorDescontoUtilizado = 0;
                            previewVindiItem.valorDescontoRestante = 0;
    
                            previewVindi.mapItensDesconto.put(itemDesc.id, previewVindiItem);
                        }
                    }

                    this.mapPreviewVindi.put(itemResp.product_item.id, previewVindi);
                }
            }
        }

        private void consultarFaturasPagasPorProductItem() {
            String consultaUrl = String.format('status=paid+AND+subscription_id={0}', new String[] { this.assinaturaVindiId });
            FaturaVindiCallout.BillResponse billResponse = this.faturaVindiCallout.consultarFaturasVindi(consultaUrl);
            
            for (FaturaVindiCallout.Bill bill : billResponse.bills) {
                for (FaturaVindiCallout.BillItem billItem : bill.bill_items) {
                    if (this.mapPreviewVindi.containsKey(billItem.product_item.id)) {
                        PreviewVindi pv = this.mapPreviewVindi.get(billItem.product_item.id);

                        if (pv != null) {
                            if (billItem.discount != null) {
                                if (pv.mapItensDesconto.containsKey(billItem.discount.id)) {
                                    PreviewVindiItem pvItem = pv.mapItensDesconto.get(billItem.discount.id);
        
                                    pvItem.ciclosDescontoUtilizado++;
                                    pvItem.valorDescontoUtilizado += Decimal.valueOf(billItem.amount) * -1;
                                    pv.mapItensDesconto.put(billItem.discount.id, pvItem);
        
                                    this.mapPreviewVindi.put(billItem.product_item.id, pv);
                                }
                            } else {
                                pv.ciclosPagos++;
                                pv.valorPago += Decimal.valueOf(billItem.amount);
    
                                this.mapPreviewVindi.put(billItem.product_item.id, pv);
                            }
                        }
                    }
                }
            }
        }

        private void preencherPreview() {
            List<MigracaoPlanoVindi__b> listBigObject = new List<MigracaoPlanoVindi__b>();

            for (String key : this.mapPreviewVindi.keySet()) {
                PreviewVindi itemProduto = this.mapPreviewVindi.get(key);

                if (String.isEmpty(itemProduto.productItemId)) {
                    throw new GenericException(String.format('O productItem {0} da assinatura {1} não foi encontrado na Vindi.', new List<String> { key, this.assinatura.Name }));
                }

                MigracaoPlanoVindi__b instanceDefault = new MigracaoPlanoVindi__b(
                    Assinatura__c = this.assinatura.Id,
                    ProductItemId__c = itemProduto.productItemId,
                    Ciclos__c = itemProduto.ciclos,
                    CiclosUtilizados__c = itemProduto.ciclosUtilizados,
                    CiclosPagos__c = itemProduto.ciclosPagos,
                    ValorProductItem__c = itemProduto.valorProductItem,
                    ValorPago__c = itemProduto.valorPago
                );

                if (!itemProduto.mapItensDesconto.isEmpty()) {
                    for (PreviewVindiItem itemDesconto : itemProduto.mapItensDesconto.values()) {
                        MigracaoPlanoVindi__b instance = instanceDefault.clone(false, true, false, false);
                        instance.DescontoItemId__c = itemDesconto.descontoItemId;
                        instance.ValorDescontoTotal__c = itemDesconto.valorDescontoTotal;
                        instance.ValorDescontoUtilizado__c = itemDesconto.valorDescontoUtilizado;
                        instance.ValorDescontoRestante__c = itemDesconto.valorDescontoTotal - itemDesconto.valorDescontoUtilizado;
                        instance.CiclosDesconto__c = itemDesconto.ciclosDesconto;
                        instance.CiclosDescontoUtilizado__c = itemDesconto.ciclosDescontoUtilizado;
                        listBigObject.add(instance);
                    }
                } else {
                    instanceDefault.DescontoItemId__c = 'SEM DESCONTO';
                    listBigObject.add(instanceDefault);
                }
            }

            if (!listBigObject.isEmpty() && !Test.isRunningTest()) { Database.insertImmediate(listBigObject); }
        }
    }

    public class PreviewVindi {
        public String productItemId { get; set; }
        public Decimal valorProductItem { get; set; }
        public Decimal valorPago { get; set; }
        public Decimal ciclosPagos { get; set; }
        public Decimal ciclosUtilizados { get; set; }
        public Decimal ciclos { get; set; }
        public Map<String, PreviewVindiItem> mapItensDesconto { get; set; }
    }

    public class PreviewVindiItem {
        public String descontoItemId { get; set; }
        public Decimal valorDescontoTotal { get; set; }
        public Decimal ciclosDescontoUtilizado { get; set; }
        public Decimal ciclosDesconto { get; set; }
        public Decimal valorDescontoUtilizado { get; set; }
        public Decimal valorDescontoRestante { get; set; }
    }
}