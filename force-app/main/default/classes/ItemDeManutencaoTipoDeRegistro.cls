public class ItemDeManutencaoTipoDeRegistro {
    public static final Id DIARIAS_UTILIZADAS;
    public static final Id MULTA_NAO_COMPENSATORIA;
    public static final Id VALORES_PAGOS;
    public static final Id TAXA_DE_PRORROGACAO;

    static {
        Map<String, Schema.RecordTypeInfo> tipoDeRegistroPorNome = Schema.SObjectType.Item_de_manutencao__c.getRecordTypeInfosByDeveloperName();

        DIARIAS_UTILIZADAS = tipoDeRegistroPorNome.get('Diarias_utilizadas').getRecordTypeId();
        MULTA_NAO_COMPENSATORIA = tipoDeRegistroPorNome.get('Multa_nao_compensatoria').getRecordTypeId();
        VALORES_PAGOS = tipoDeRegistroPorNome.get('Valores_pagos').getRecordTypeId();
        TAXA_DE_PRORROGACAO = tipoDeRegistroPorNome.get('Taxa_de_prorrogacao').getRecordTypeId();
    }
}