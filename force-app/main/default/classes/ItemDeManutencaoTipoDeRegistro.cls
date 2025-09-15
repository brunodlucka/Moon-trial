public class ItemDeManutencaoTipoDeRegistro {
    public static final Id DIARIAS_UTILIZADAS;
    public static final Id MULTA_NAO_COMPENSATORIA;
    public static final Id VALORES_PAGOS;
    public static final Id TAXA_DE_PRORROGACAO;
    public static final Id MULTA;
    public static final Id DESCONTO_RETENCAO;
    public static final Id ABATIMENTO_MENSALIDADE;
    public static final Id ABATIMENTO_MULTA;
    public static final Id DIARIAS_REDUZIDAS;
    public static final Id DIARIAS_NAO_UTILIZADAS;
    public static final Id MIGRACAO_ITEM_PRODUTO_VINDI;
    public static final Id ESTORNO_DIARIAS_UTILIZADAS;

    static {
        Map<String, Schema.RecordTypeInfo> tipoDeRegistroPorNome = Schema.SObjectType.Item_de_manutencao__c.getRecordTypeInfosByDeveloperName();

        DIARIAS_UTILIZADAS = tipoDeRegistroPorNome.get('Diarias_utilizadas').getRecordTypeId();
        MULTA_NAO_COMPENSATORIA = tipoDeRegistroPorNome.get('Multa_nao_compensatoria').getRecordTypeId();
        VALORES_PAGOS = tipoDeRegistroPorNome.get('Valores_pagos').getRecordTypeId();
        TAXA_DE_PRORROGACAO = tipoDeRegistroPorNome.get('Taxa_de_prorrogacao').getRecordTypeId();
        MULTA = tipoDeRegistroPorNome.get('Multa').getRecordTypeId();
        DESCONTO_RETENCAO = tipoDeRegistroPorNome.get('Desconto_retencao').getRecordTypeId();
        ABATIMENTO_MENSALIDADE = tipoDeRegistroPorNome.get('Abatimento_mensalidade').getRecordTypeId();
        ABATIMENTO_MULTA = tipoDeRegistroPorNome.get('Abatimento_multa').getRecordTypeId();
        DIARIAS_REDUZIDAS = tipoDeRegistroPorNome.get('Diarias_reduzidas').getRecordTypeId();
        DIARIAS_NAO_UTILIZADAS = tipoDeRegistroPorNome.get('Diarias_nao_utilizadas').getRecordTypeId();
        MIGRACAO_ITEM_PRODUTO_VINDI = tipoDeRegistroPorNome.get('MigracaoItemDeProdutoVindi').getRecordTypeId();
        ESTORNO_DIARIAS_UTILIZADAS = tipoDeRegistroPorNome.get('Estorno_de_Diarias_Utilizadas').getRecordTypeId();
    }
}