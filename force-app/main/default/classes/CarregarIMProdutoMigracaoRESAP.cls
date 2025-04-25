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
        if (produtoBO.ValorEmAberto__c != null && produtoBO.ValorEmAberto__c > 0) {
            Item_de_manutencao__c imSaldoInadimplente = inicializaItemDefault(produtoBO);
            imSaldoInadimplente.RecordTypeId = ItemDeManutencaoTipoDeRegistro.SALDO_INADIMPLENTE_MIGRACAO;
            imSaldoInadimplente.ValorTotal__c = produtoBO.ValorEmAberto__c;
            this.itensParaCriar.add(imSaldoInadimplente);
        }

        if (produtoBO.ValorPago__c != null && produtoBO.ValorPago__c > 0) {
            Item_de_manutencao__c imValorPagoMigracao = inicializaItemDefault(produtoBO);
            imValorPagoMigracao.RecordTypeId = ItemDeManutencaoTipoDeRegistro.VALORES_PAGOS_MIGRACAO;
            imValorPagoMigracao.ValorTotal__c = produtoBO.ValorPago__c;
            this.itensParaCriar.add(imValorPagoMigracao);
        }
    }
    
    private void criarIMProduto(ProdutoAssinaturaVindiBO__b produtoBO) {
        Item_de_manutencao__c imProduto = inicializaItemDefault(produtoBO);

        imProduto.IdVindi__c = produtoBO.ProductItemId__c;
        imProduto.ValorUtilizado__c = produtoBO.ValorPago__c;
        imProduto.CiclosTotais__c = produtoBO.CiclosTotais__c;
        imProduto.CiclosUtilizados__c = produtoBO.CiclosPagos__c;
        imProduto.ValorTotal__c = produtoBO.ValorUnitario__c * produtoBO.Quantidade__c * produtoBO.CiclosTotais__c;
        imProduto.Valor__c = (imProduto.ValorTotal__c / produtoBO.CiclosTotais__c).setScale(2);

        if (produtoBO.ItemDeManutencao__c == 'TAXA') { //taxa de prorrogacao
            imProduto.RecordTypeId = ItemDeManutencaoTipoDeRegistro.TAXA_DE_PRORROGACAO;
        } else { // multa
            imProduto.RecordTypeId = ItemDeManutencaoTipoDeRegistro.MULTA_NAO_COMPENSATORIA;
        }

        this.itensParaCriar.add(imProduto);
    }

    private void preencherAtualizacoesBigObject(ProdutoAssinaturaVindiBO__b produtoBO) {
        this.registrosBOExcluir.add(produtoBO);

        ProdutoAssinaturaVindiBO__b produtoAtualizadoBO = produtoBO;
        produtoAtualizadoBO.ProcessadoNoSF__c = 'TRUE';
        this.registrosBOInserir.add(produtoAtualizadoBO);
    }
}