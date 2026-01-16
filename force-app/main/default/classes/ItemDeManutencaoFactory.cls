/**
 * Classe fábrica para construção de objetos de item de manutenção. 
 * Autor: Leonardo Barão
 * Data: 09/12/2024
 */
public class ItemDeManutencaoFactory {
    Item_de_manutencao__c itemDeManutencaoDefault;

    public ItemDeManutencaoFactory(SBQQ__Subscription__c assinatura, Case caso) {
        this.itemDeManutencaoDefault = new Item_de_manutencao__c(
            Assinatura__c = assinatura.Id,
            Conta__c = assinatura.SBQQ__Account__c,
            Caso__c = caso.Id,
            Assunto__c = caso.Assunto__c,
            QuoteLine__c = assinatura.SBQQ__QuoteLine__c
        );
    }

    public ItemDeManutencaoFactory(SBQQ__Subscription__c assinatura) {
        this.itemDeManutencaoDefault = new Item_de_manutencao__c(
            Assinatura__c = assinatura.Id,
            Conta__c = assinatura.SBQQ__Account__c,
            QuoteLine__c = assinatura.SBQQ__QuoteLine__c
        );
    }

    public Item_de_manutencao__c definirItemDeDesconto(Id tipoRegistroDescontoId, Decimal ciclos, Decimal valorTotalDesconto, 
                                                        Decimal valorDescontoPercentual, Decimal valorDescontoFracionado) {
        Item_de_manutencao__c itemDeManutencao = this.itemDeManutencaoDefault.clone(false, true, false, false);

        itemDeManutencao.RecordTypeId = tipoRegistroDescontoId;
        itemDeManutencao.CiclosTotais__c = ciclos;
        itemDeManutencao.CiclosUtilizados__c = 0;
        itemDeManutencao.ValorUtilizado__c = 0;
        itemDeManutencao.ValorTotal__c = valorTotalDesconto;
        itemDeManutencao.ValorPercentual__c = valorDescontoPercentual;
        itemDeManutencao.Valor__c = valorDescontoFracionado;
        itemDeManutencao.DataCriacaoVindi__c = System.today();

        return itemDeManutencao;
    }

    public Item_de_manutencao__c definirItemDeAbatimento(Id tipoRegistroAbatimentoId, Decimal ciclos, Decimal valorTotalAbatimento, Decimal valorFracionadoAbatimento) {
        Item_de_manutencao__c itemDeManutencao = this.itemDeManutencaoDefault.clone(false, true, false, false);

        itemDeManutencao.RecordTypeId = tipoRegistroAbatimentoId;
        itemDeManutencao.CiclosTotais__c = ciclos;
        itemDeManutencao.CiclosUtilizados__c = 0;
        itemDeManutencao.ValorUtilizado__c = 0;
        itemDeManutencao.ValorTotal__c = valorTotalAbatimento;
        itemDeManutencao.Valor__c = valorFracionadoAbatimento;

        return itemDeManutencao;
    }    


    public Item_de_manutencao__c definirItemDeProrrogacao(Decimal ciclos, Decimal valorTotal, Decimal valorMensal, String idVindi){
        Item_de_manutencao__c itemDeManutencao = this.itemDeManutencaoDefault.clone(false, true, false, false);

        itemDeManutencao.RecordTypeId = ItemDeManutencaoTipoDeRegistro.TAXA_DE_PRORROGACAO;
        itemDeManutencao.Valor__c = valorMensal;
        itemDeManutencao.ValorTotal__c = valorTotal;
        itemDeManutencao.IdVindi__c = idVindi;
        itemDeManutencao.CiclosTotais__c = ciclos;

        return itemDeManutencao;
    }

    public Item_de_manutencao__c definirItemDeMulta(Decimal ciclos, Decimal valor, Integer quantidade) {
        Item_de_manutencao__c itemDeManutencao = this.itemDeManutencaoDefault.clone(false, true, false, false);

        itemDeManutencao.RecordTypeId = ItemDeManutencaoTipoDeRegistro.MULTA_NAO_COMPENSATORIA;
        itemDeManutencao.Valor__c = (valor / ciclos).setScale(2);
        itemDeManutencao.ValorTotal__c = itemDeManutencao.Valor__c * ciclos;
        itemDeManutencao.ValorUtilizado__c = 0;
        itemDeManutencao.CiclosTotais__c = ciclos;
        itemDeManutencao.Quantidade__c = quantidade;

        return itemDeManutencao;
    }

    public Item_de_manutencao__c definirItemDeMultaDeCancelamento(Decimal valor) {
        Item_de_manutencao__c itemDeManutencao = this.itemDeManutencaoDefault.clone(false, true, false, false);

        itemDeManutencao.RecordTypeId = ItemDeManutencaoTipoDeRegistro.MULTA;
        itemDeManutencao.ValorTotal__c = valor;

        return itemDeManutencao;
    }

    public Item_de_manutencao__c definirItemDeDiariasUtilizadas(Integer quantidade, Decimal valor, Integer cicloAtual, Integer ciclosTotais) {
        Item_de_manutencao__c itemDeManutencao = this.itemDeManutencaoDefault.clone(false, true, false, false);

        itemDeManutencao.RecordTypeId = ItemDeManutencaoTipoDeRegistro.DIARIAS_UTILIZADAS;
        itemDeManutencao.Quantidade__c = quantidade;
        itemDeManutencao.Valor__c = valor;
        itemDeManutencao.ValorTotal__c = valor * quantidade;
        itemDeManutencao.CiclosUtilizados__c = cicloAtual;
        itemDeManutencao.CiclosTotais__c = ciclosTotais;
        itemDeManutencao.ValorProporcional__c = (valor / ciclosTotais).setScale(2, RoundingMode.DOWN) * quantidade * (ciclosTotais - cicloAtual);

        return itemDeManutencao;
    }

    public Item_de_manutencao__c definirItemDeEstornoDeDiariasUtilizadas(Integer quantidade, Decimal valor, Integer cicloAtual, Integer ciclosTotais) {
        Item_de_manutencao__c itemDeManutencao = this.itemDeManutencaoDefault.clone(false, true, false, false);

        itemDeManutencao.RecordTypeId = ItemDeManutencaoTipoDeRegistro.ESTORNO_DIARIAS_UTILIZADAS;
        itemDeManutencao.Quantidade__c = quantidade;
        itemDeManutencao.Valor__c = valor;
        itemDeManutencao.ValorTotal__c = valor * quantidade;
        itemDeManutencao.CiclosUtilizados__c = cicloAtual;
        itemDeManutencao.CiclosTotais__c = ciclosTotais;
        itemDeManutencao.ValorProporcional__c = (valor / ciclosTotais).setScale(2, RoundingMode.DOWN) * quantidade * (ciclosTotais - cicloAtual);

        return itemDeManutencao;
    }

    public Item_de_manutencao__c definirItemDeDiariasNaoUtilizadas(Integer quantidade, Decimal valor, Integer cicloAtual, Integer ciclosTotais) {
        Item_de_manutencao__c itemDeManutencao = this.itemDeManutencaoDefault.clone(false, true, false, false);

        itemDeManutencao.RecordTypeId = ItemDeManutencaoTipoDeRegistro.DIARIAS_NAO_UTILIZADAS;
        itemDeManutencao.Quantidade__c = quantidade;
        itemDeManutencao.Valor__c = valor;
        itemDeManutencao.ValorTotal__c = valor * quantidade;
        itemDeManutencao.CiclosUtilizados__c = cicloAtual;
        itemDeManutencao.CiclosTotais__c = ciclosTotais;
        itemDeManutencao.ValorProporcional__c = (valor / ciclosTotais).setScale(2, RoundingMode.DOWN) * quantidade * (ciclosTotais - cicloAtual);

        return itemDeManutencao;
    }

    public Item_de_manutencao__c definirItemValoresPagos(Decimal valorPago, Integer ciclosPagos, Integer quantidade, Decimal valor) {
        Item_de_manutencao__c itemDeManutencao = this.itemDeManutencaoDefault.clone(false, true, false, false);

        itemDeManutencao.RecordTypeId = ItemDeManutencaoTipoDeRegistro.VALORES_PAGOS;
        itemDeManutencao.ValorTotal__c = valorPago;
        itemDeManutencao.CiclosTotais__c = ciclosPagos;
        itemDeManutencao.Quantidade__c = quantidade;
        itemDeManutencao.Valor__c = valor;

        return itemDeManutencao;
    }

    public Item_de_manutencao__c definirItemDiariasReduzidas(Decimal valorUnitario, Integer quantidade, Integer cicloAtual, Integer ciclosTotais) {
        Item_de_manutencao__c itemDeManutencao = this.itemDeManutencaoDefault.clone(false, true, false, false);

        itemDeManutencao.RecordTypeId = ItemDeManutencaoTipoDeRegistro.DIARIAS_REDUZIDAS;
        itemDeManutencao.Quantidade__c = quantidade;
        itemDeManutencao.Valor__c = valorUnitario;
        itemDeManutencao.ValorTotal__c = quantidade * valorUnitario;
        itemDeManutencao.CiclosUtilizados__c = cicloAtual;
        itemDeManutencao.CiclosTotais__c = ciclosTotais;
        itemDeManutencao.ValorProporcional__c = (valorUnitario / ciclosTotais).setScale(2, RoundingMode.DOWN) * quantidade * (ciclosTotais - cicloAtual);

        return itemDeManutencao;
    }

    public void definirQuoteLineReferencia(Id quoteLineId) {
        this.itemDeManutencaoDefault.QuoteLine__c = quoteLineId;
    }

    public void definirCartaDeCredito(Id cartaDeCreditoId) {
        this.itemDeManutencaoDefault.CartaDeCredito__c = cartaDeCreditoId;
    }

    public Item_de_manutencao__c obterItemDeManutencao() {
        return this.itemDeManutencaoDefault;
    }
}