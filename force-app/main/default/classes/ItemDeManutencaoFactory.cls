/**
 * Classe fábrica para construção de objetos de item de manutenção. 
 * Autor: Leonardo Barão
 * Data: 09/12/2024
 */
public class ItemDeManutencaoFactory {
    Item_de_manutencao__c itemDeManutencao;

    public ItemDeManutencaoFactory(SBQQ__Subscription__c assinatura, Case caso) {
        this.itemDeManutencao = new Item_de_manutencao__c(
            Assinatura__c = assinatura.Id,
            Conta__c = assinatura.SBQQ__Account__c,
            Caso__c = caso.Id,
            Assunto__c = caso.Assunto__c,
            QuoteLine__c = assinatura.SBQQ__QuoteLine__c
        );
    }

    public void definirItemDeDesconto(Id tipoRegistroDescontoId, Decimal ciclos, Decimal desconto, Decimal valorTotalDesconto) {
        this.itemDeManutencao.RecordTypeId = tipoRegistroDescontoId;
        this.itemDeManutencao.CiclosTotais__c = ciclos;
        this.itemDeManutencao.CiclosUtilizados__c = 0;
        this.itemDeManutencao.ValorUtilizado__c = 0;
        this.itemDeManutencao.ValorTotal__c = valorTotalDesconto;

        if (tipoRegistroDescontoId == ItemDeManutencaoTipoDeRegistro.DESCONTO_RETENCAO) 
            this.itemDeManutencao.ValorPercentual__c = desconto;
        else if (tipoRegistroDescontoId == ItemDeManutencaoTipoDeRegistro.DESCONTO_MANUAL) 
            this.itemDeManutencao.Valor__c = desconto;
    }

    public void definirItemDeProrrogacao(Decimal ciclos, Decimal valorTotal, Decimal valorMensal, String idVindi){
        this.itemDeManutencao.RecordTypeId = ItemDeManutencaoTipoDeRegistro.TAXA_DE_PRORROGACAO;
        this.itemDeManutencao.Valor__c = valorMensal;
        this.itemDeManutencao.ValorTotal__c = valorTotal;
        this.itemDeManutencao.IdVindi__c = idVindi;
        this.itemDeManutencao.CiclosTotais__c = ciclos;
    }

    public void definirQuoteLineReferencia(Id quoteLineId) {
        this.itemDeManutencao.QuoteLine__c = quoteLineId;
    }

    public void definirCartaDeCredito(Id cartaDeCreditoId) {
        this.itemDeManutencao.CartaDeCredito__c = cartaDeCreditoId;
    }

    public Item_de_manutencao__c obterItemDeManutencao() {
        return this.itemDeManutencao;
    }
}