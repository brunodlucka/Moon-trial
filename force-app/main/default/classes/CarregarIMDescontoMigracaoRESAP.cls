/**
 * Classe utilizada para carregar os IMs de desconto populados pela migração RESAP.
 * Autor: Leonardo Barão
 * Data: 24/04/2025
 */
public class CarregarIMDescontoMigracaoRESAP {
    List<DescontoProdutoAssinaturaVindiBO__b> descontosBO;
    Id assuntoId;

    ItemDeManutencaoRepository itemDeManutRepo;

    List<Item_de_manutencao__c> itensParaCriar = new List<Item_de_manutencao__c>();
    List<DescontoProdutoAssinaturaVindiBO__b> registrosBOExcluir = new List<DescontoProdutoAssinaturaVindiBO__b>();
    List<DescontoProdutoAssinaturaVindiBO__b> registrosBOInserir = new List<DescontoProdutoAssinaturaVindiBO__b>();

    Map<String, ProdutoAssinaturaVindiBO__b> mapProduto = new Map<String, ProdutoAssinaturaVindiBO__b>();
    Map<String, DescontoProdutoAssinaturaVindiBO__b> mapDesconto = new Map<String, DescontoProdutoAssinaturaVindiBO__b>();
    Map<String, ProdutoAssinaturaVindiBO__b> mapDescontoProduto = new Map<String, ProdutoAssinaturaVindiBO__b>();
    Map<String, String> mapDescontoProdutoIds = new Map<String, String>();

    Set<String> setDescontoAmountIds = new Set<String>();

    public CarregarIMDescontoMigracaoRESAP(List<DescontoProdutoAssinaturaVindiBO__b> descontosBO) {
        this.itemDeManutRepo = new ItemDeManutencaoRepository();
        this.descontosBO = descontosBO;

        this.assuntoId = new AdministracaodeAssuntosRepository().obterPorIdExterno(IdExternoDeAdministracaodeAssuntos.MIGRACAO_RESAP)?.Id;
    }

    public void executar() {
        try {
            for (DescontoProdutoAssinaturaVindiBO__b descontoBO : this.descontosBO) {
                this.mapDesconto.put(descontoBO.DiscountId__c, descontoBO);
                this.mapDescontoProdutoIds.put(descontoBO.DiscountId__c, descontoBO.ProductItemId__c);

                if (descontoBO.ValorMonetario__c != null && descontoBO.ValorMonetario__c > 0) {
                    this.setDescontoAmountIds.add(descontoBO.DiscountId__c);
                }
            }

            removeDescontosDeCupom();
            preencherMapDescontoProduto();

            for (String discountId : this.mapDescontoProduto.keySet()) {
                DescontoProdutoAssinaturaVindiBO__b descBO = this.mapDesconto.get(discountId);
                ProdutoAssinaturaVindiBO__b prodBO = this.mapDescontoProduto.get(discountId);

                if (descBO.AssinaturaId__c == null) {
                    continue;
                }

                if (descBO.ValorMonetario__c != null && descBO.ValorMonetario__c > 0) {
                    criarIMAbatimento(descBO, prodBO);
                } else if (descBO.ValorPercentual__c != null && descBO.ValorPercentual__c > 0) {
                    criarIMDescontoRetencao(descBO, prodBO);
                }
            }

            preencherAtualizacoesBigObject();

            if (!this.registrosBOInserir.isEmpty() && !Test.isRunningTest()) Database.insertImmediate(this.registrosBOInserir);
            if (!this.registrosBOExcluir.isEmpty() && !Test.isRunningTest()) Database.deleteImmediate(this.registrosBOExcluir);
            if (!this.itensParaCriar.isEmpty()) Database.insert(this.itensParaCriar);
        } catch (Exception ex) {
            new Log().excecao(ex);
        }
    }

    private void removeDescontosDeCupom() {
        List<SBQQ__QuoteLine__c> linhasDescontoCupom = [SELECT Id, IdVindiItemAssinaturaDesconto__c FROM SBQQ__QuoteLine__c 
                                                        WHERE IdVindiItemAssinaturaDesconto__c IN: this.setDescontoAmountIds];

        for (SBQQ__QuoteLine__c linha : linhasDescontoCupom) {
            if (this.mapDescontoProdutoIds.containsKey(linha.IdVindiItemAssinaturaDesconto__c)) {
                this.mapDescontoProdutoIds.remove(linha.IdVindiItemAssinaturaDesconto__c);
            }
        }
    }

    private void preencherMapDescontoProduto() {
        List<ProdutoAssinaturaVindiBO__b> listaProdutos;
        List<ProdutoAssinaturaVindiBO__b> produtosFiltrados = new List<ProdutoAssinaturaVindiBO__b>();

        if (Test.isRunningTest()) {
            produtosFiltrados = new List<ProdutoAssinaturaVindiBO__b> { obterProductItemMock() };
        } else {
            listaProdutos = [SELECT ProcessadoNoSF__c, ProductItemId__c, ItemDeManutencao__c, AssinaturaId__c, ValorUnitario__c, Quantidade__c 
                                FROM ProdutoAssinaturaVindiBO__b WHERE ProcessadoNoSF__c = 'DESC'];
            
            List<String> productItemIds = mapDescontoProdutoIds.values();

            for (ProdutoAssinaturaVindiBO__b produto : listaProdutos) {
                if (productItemIds.contains(produto.ProductItemId__c)) {
                    produtosFiltrados.add(produto);
                }
            }
        }

        for (ProdutoAssinaturaVindiBO__b prod : produtosFiltrados) {
            this.mapProduto.put(prod.ProductItemId__c, prod);
        }

        for (String discountId : this.mapDescontoProdutoIds.keySet()) {
            String productItemId = this.mapDescontoProdutoIds.get(discountId);

            if (this.mapProduto.containsKey(productItemId)) {
                this.mapDescontoProduto.put(discountId, this.mapProduto.get(productItemId));
            }
        }
    }

    private void preencherAtualizacoesBigObject() {
        for (DescontoProdutoAssinaturaVindiBO__b descontoBO : this.mapDesconto.values()) {

            DescontoProdutoAssinaturaVindiBO__b descontoParaExcluir = new DescontoProdutoAssinaturaVindiBO__b();
            descontoParaExcluir.ProcessadoNoSF__c = descontoBO.ProcessadoNoSF__c;
            descontoParaExcluir.DiscountId__c = descontoBO.DiscountId__c;
            this.registrosBOExcluir.add(descontoParaExcluir);

            DescontoProdutoAssinaturaVindiBO__b descontoBOAtualizado = new DescontoProdutoAssinaturaVindiBO__b();
            descontoBOAtualizado.ProcessadoNoSF__c = 'TRUE';
            descontoBOAtualizado.DiscountId__c = descontoBO.DiscountId__c;
            descontoBOAtualizado.ProductItemId__c = descontoBO.ProductItemId__c;
            descontoBOAtualizado.DataCriacao__c = descontoBO.DataCriacao__c;
            descontoBOAtualizado.ClienteId__c = descontoBO.ClienteId__c;
            descontoBOAtualizado.AssinaturaId__c = descontoBO.AssinaturaId__c;
            descontoBOAtualizado.ValorMonetario__c = descontoBO.ValorMonetario__c;
            descontoBOAtualizado.CiclosUtilizados__c = descontoBO.CiclosUtilizados__c;
            descontoBOAtualizado.CiclosTotais__c = descontoBO.CiclosTotais__c;
            this.registrosBOInserir.add(descontoBOAtualizado);
        }
    }

    private void criarIMAbatimento(DescontoProdutoAssinaturaVindiBO__b descontoBO, ProdutoAssinaturaVindiBO__b produtoBO) {
        Item_de_manutencao__c itemAbat = inicializaItemDefault(descontoBO);

        if (String.isEmpty(produtoBO.ItemDeManutencao__c)) {
            itemAbat.RecordTypeId = ItemDeManutencaoTipoDeRegistro.ABATIMENTO_MENSALIDADE;
        } else {
            itemAbat.RecordTypeId = ItemDeManutencaoTipoDeRegistro.ABATIMENTO_MULTA;
        }

        itemAbat.Valor__c = descontoBO.ValorMonetario__c;
        itemAbat.ValorTotal__c = descontoBO.ValorMonetario__c * descontoBO.CiclosTotais__c;
        itemAbat.ValorUtilizado__c = descontoBO.ValorMonetario__c * descontoBO.CiclosUtilizados__c;
        itemAbat.CiclosTotais__c = descontoBO.CiclosTotais__c;
        itemAbat.CiclosUtilizados__c = descontoBO.CiclosUtilizados__c;
        this.itensParaCriar.add(itemAbat);
    }

    private void criarIMDescontoRetencao(DescontoProdutoAssinaturaVindiBO__b descontoBO, ProdutoAssinaturaVindiBO__b produtoBO) {
        Item_de_manutencao__c itemDesc = inicializaItemDefault(descontoBO);

        itemDesc.RecordTypeId = ItemDeManutencaoTipoDeRegistro.DESCONTO_RETENCAO;
        itemDesc.ValorPercentual__c = descontoBO.ValorPercentual__c;
        itemDesc.Valor__c = (produtoBO.ValorUnitario__c * produtoBO.Quantidade__c * descontoBO.ValorPercentual__c / 100).setScale(2);
        itemDesc.ValorTotal__c = itemDesc.Valor__c * descontoBO.CiclosTotais__c;
        itemDesc.ValorUtilizado__c = itemDesc.Valor__c * descontoBO.CiclosUtilizados__c;
        itemDesc.CiclosTotais__c = descontoBO.CiclosTotais__c;
        itemDesc.CiclosUtilizados__c = descontoBO.CiclosUtilizados__c;
        this.itensParaCriar.add(itemDesc);
    }

    private Item_de_manutencao__c inicializaItemDefault(DescontoProdutoAssinaturaVindiBO__b descontoBO) {
        Item_de_manutencao__c imDefault = new Item_de_manutencao__c();
        imDefault.Conta__c = descontoBO.ClienteId__c;
        imDefault.DataCriacaoVindi__c = descontoBO.DataCriacao__c.date();
        imDefault.IdVindi__c = descontoBO.DiscountId__c;

        if (descontoBO.AssinaturaId__c != null) {
            imDefault.Assinatura__c = descontoBO.AssinaturaId__c;
            imDefault.QuoteLine__c = descontoBO.AssinaturaId__r.SBQQ__OriginalQuoteLine__c;
        }

        if (this.assuntoId != null) {
            imDefault.Assunto__c = this.assuntoId;
        }

        return imDefault;
    }

    @TestVisible
    public ProdutoAssinaturaVindiBO__b obterProductItemMock() {
        return new ProdutoAssinaturaVindiBO__b(
            ProcessadoNoSF__c = 'FALSE',
            ProductItemId__c = '222333',
            ValorUnitario__c = 100,
            Quantidade__c = 1
        );
    }
}