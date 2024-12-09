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

    public void definirItemDeDesconto(Id tipoRegistroDescontoId, Decimal ciclos, Decimal porcentagemDesconto, Decimal valorTotalDesconto) {
        this.itemDeManutencao.RecordTypeId = tipoRegistroDescontoId;
        this.itemDeManutencao.CiclosTotais__c = ciclos;
        this.itemDeManutencao.CiclosUtilizados__c = 0;
        this.itemDeManutencao.ValorUtilizado__c = 0;
        this.itemDeManutencao.ValorPercentual__c = porcentagemDesconto;
        this.itemDeManutencao.ValorTotal__c = valorTotalDesconto;
    }

    public Item_de_manutencao__c obterItemDeManutencao() {
        return this.itemDeManutencao;
    }
}