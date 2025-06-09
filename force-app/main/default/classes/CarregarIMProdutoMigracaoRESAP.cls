/**
 * Classe utilizada para carregar os IMs de product items (Vindi) populados pela migração RESAP.
 * Autor: Leonardo Barão
 * Data: 24/04/2025
 */
public class CarregarIMProdutoMigracaoRESAP {
    List<ProdutoAssinaturaVindiBO__b> produtosBO;
    Id assuntoId;

    ItemDeManutencaoRepository itemDeManutRepo;

    List<Item_de_manutencao__c> itensParaCriar = new List<Item_de_manutencao__c>();
    List<ProdutoAssinaturaVindiBO__b> registrosBOExcluir = new List<ProdutoAssinaturaVindiBO__b>();
    List<ProdutoAssinaturaVindiBO__b> registrosBOInserir = new List<ProdutoAssinaturaVindiBO__b>();

    public CarregarIMProdutoMigracaoRESAP(List<ProdutoAssinaturaVindiBO__b> produtosBO) {
        this.itemDeManutRepo = new ItemDeManutencaoRepository();
        this.produtosBO = produtosBO;

        this.assuntoId = new AdministracaodeAssuntosRepository().obterPorIdExterno(IdExternoDeAdministracaodeAssuntos.MIGRACAO_RESAP)?.Id;
    }

    public void executar() {
        try {
            for (ProdutoAssinaturaVindiBO__b produtoBO : this.produtosBO) {
                if (String.isEmpty(produtoBO.ItemDeManutencao__c)) {
                    criarIMSaldos(produtoBO);
                } else {
                    criarIMProduto(produtoBO);
                }
    
                preencherAtualizacoesBigObject(produtoBO);
            }

            System.debug('Itens para criar size::: ' + itensParaCriar.size());
            System.debug('Itens para criar::: ' + itensParaCriar);

            if (!this.registrosBOInserir.isEmpty() && !Test.isRunningTest()) Database.insertImmediate(this.registrosBOInserir);
            if (!this.registrosBOExcluir.isEmpty() && !Test.isRunningTest()) Database.deleteImmediate(this.registrosBOExcluir);
            if (!this.itensParaCriar.isEmpty()) Database.insert(this.itensParaCriar);
        } catch (Exception ex) {
            new Log().excecao(ex);
        }
    }

    private Item_de_manutencao__c inicializaItemDefault(ProdutoAssinaturaVindiBO__b produtoBO) {
        Item_de_manutencao__c imDefault = new Item_de_manutencao__c();
        imDefault.Conta__c = produtoBO.ClienteId__c;
        imDefault.DataCriacaoVindi__c = produtoBO.DataCriacao__c.date();
        imDefault.IdVindi__c = produtoBO.ProductItemId__c;
        imDefault.CiclosTotais__c = produtoBO.CiclosTotais__c;
        imDefault.CiclosUtilizados__c = produtoBO.CiclosUtilizados__c;
        imDefault.Quantidade__c = produtoBO.Quantidade__c;
        imDefault.Valor__c = produtoBO.ValorUnitario__c;
        imDefault.ValorTotal__c = produtoBO.ValorUnitario__c * produtoBO.Quantidade__c * produtoBO.CiclosTotais__c;
        imDefault.ValorEmAberto__c = produtoBO.ValorEmAberto__c;
        imDefault.ValorPago__c = produtoBO.ValorPago__c;

        if (produtoBO.AssinaturaId__c != null) {
            imDefault.Assinatura__c = produtoBO.AssinaturaId__c;
            imDefault.QuoteLine__c = produtoBO.AssinaturaId__r.SBQQ__OriginalQuoteLine__c;
        }

        if (this.assuntoId != null) {
            imDefault.Assunto__c = this.assuntoId;
        }

        return imDefault;
    }

    private void criarIMSaldos(ProdutoAssinaturaVindiBO__b produtoBO) {
        System.debug('Criar IM Saldo');

        String productName = produtoBO.ProductName__c != null ? produtoBO.ProductName__c.ToLowerCase() : '';
        System.debug('Product Name::: ' + productName);
        
        if(!productName.contains('complemento')){
            System.debug('Entrei para criar o item');
            Item_de_manutencao__c imProductItem = inicializaItemDefault(produtoBO);
            imProductItem.RecordTypeId = ItemDeManutencaoTipoDeRegistro.MIGRACAO_ITEM_PRODUTO_VINDI;
            this.itensParaCriar.add(imProductItem);
        }
    }
    
    private void criarIMProduto(ProdutoAssinaturaVindiBO__b produtoBO) {
        System.debug('Criar IM Produto');
        Item_de_manutencao__c imProduto = inicializaItemDefault(produtoBO);

        imProduto.ValorUtilizado__c = produtoBO.ValorPago__c;

        if (produtoBO.ItemDeManutencao__c == 'TAXA') { //taxa de prorrogacao
            imProduto.RecordTypeId = ItemDeManutencaoTipoDeRegistro.TAXA_DE_PRORROGACAO;
        } else { // multa
            imProduto.RecordTypeId = ItemDeManutencaoTipoDeRegistro.MULTA_NAO_COMPENSATORIA;
        }

        this.itensParaCriar.add(imProduto);
    }

    private void preencherAtualizacoesBigObject(ProdutoAssinaturaVindiBO__b produtoBO) {
        
        ProdutoAssinaturaVindiBO__b produtoBOParaDeletar = new ProdutoAssinaturaVindiBO__b();
        produtoBOParaDeletar.ProcessadoNoSF__c = produtoBO.ProcessadoNoSF__c;
        produtoBOParaDeletar.ProductItemId__c = produtoBO.ProductItemId__c;
        this.registrosBOExcluir.add(produtoBOParaDeletar);

        ProdutoAssinaturaVindiBO__b produtoAtualizadoBO = preencherNovosDados(produtoBO);
        produtoAtualizadoBO.ProcessadoNoSF__c = 'TRUE';
        

        this.registrosBOInserir.add(produtoAtualizadoBO);
    }

    public static ProdutoAssinaturaVindiBO__b preencherNovosDados(ProdutoAssinaturaVindiBO__b produtoBO) {

        ProdutoAssinaturaVindiBO__b produtoAtualizadoBO = new ProdutoAssinaturaVindiBO__b();
        produtoAtualizadoBO.ProcessadoNoSF__c = produtoBO.ProcessadoNoSF__c;
        produtoAtualizadoBO.ProductItemId__c = produtoBO.ProductItemId__c;
        produtoAtualizadoBO.DataCriacao__c = produtoBO.DataCriacao__c;
        produtoAtualizadoBO.ClienteId__c = produtoBO.ClienteId__c;
        produtoAtualizadoBO.AssinaturaId__c = produtoBO.AssinaturaId__c;
        produtoAtualizadoBO.ValorEmAberto__c = produtoBO.ValorEmAberto__c;
        produtoAtualizadoBO.ValorPago__c = produtoBO.ValorPago__c;
        produtoAtualizadoBO.ValorUnitario__c = produtoBO.ValorUnitario__c;
        produtoAtualizadoBO.Quantidade__c = produtoBO.Quantidade__c;
        produtoAtualizadoBO.CiclosTotais__c = produtoBO.CiclosTotais__c;

        return produtoAtualizadoBO;
    }
}