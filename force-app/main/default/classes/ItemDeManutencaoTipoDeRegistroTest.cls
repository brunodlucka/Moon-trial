@isTest
public class ItemDeManutencaoTipoDeRegistroTest {
    private static RecordType obterTipoDeRegistro (String developerName) {
        return [
            SELECT Id FROM RecordType WHERE SObjectType = 'Item_de_manutencao__c' AND DeveloperName =: developerName
        ];
    }

    @isTest 
    public static void deveValidarTodosRecordTypeIds() {
        System.assertEquals(ItemDeManutencaoTipoDeRegistro.DIARIAS_UTILIZADAS, obterTipoDeRegistro('Diarias_utilizadas').Id);
        System.assertEquals(ItemDeManutencaoTipoDeRegistro.MULTA_NAO_COMPENSATORIA, obterTipoDeRegistro('Multa_nao_compensatoria').Id);
        System.assertEquals(ItemDeManutencaoTipoDeRegistro.VALORES_PAGOS, obterTipoDeRegistro('Valores_pagos').Id);
        System.assertEquals(ItemDeManutencaoTipoDeRegistro.TAXA_DE_PRORROGACAO, obterTipoDeRegistro('Taxa_de_prorrogacao').Id);
        System.assertEquals(ItemDeManutencaoTipoDeRegistro.MULTA, obterTipoDeRegistro('Multa').Id);
        System.assertEquals(ItemDeManutencaoTipoDeRegistro.DESCONTO_RETENCAO, obterTipoDeRegistro('Desconto_retencao').Id);
        System.assertEquals(ItemDeManutencaoTipoDeRegistro.ABATIMENTO_MENSALIDADE, obterTipoDeRegistro('Abatimento_mensalidade').Id);
        System.assertEquals(ItemDeManutencaoTipoDeRegistro.ABATIMENTO_MULTA, obterTipoDeRegistro('Abatimento_multa').Id);
    }
}