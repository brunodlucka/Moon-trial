@isTest
public class ItemDeManutencaoTipoDeRegistroTest {
    private static RecordType obterTipoDeRegistro (String developerName) {
        return [
            SELECT Id FROM RecordType WHERE SObjectType = 'Item_de_manutencao__c' AND DeveloperName =: developerName
        ];
    }

    @isTest
    public static void deveRetornarRecordTypeIdValoresPagosTest() {
        RecordType valoresPagos = obterTipoDeRegistro('Valores_pagos');

        System.assertEquals(ItemDeManutencaoTipoDeRegistro.VALORES_PAGOS, valoresPagos.Id);
    }

    @isTest
    public static void deveRetornarRecordTypeIdMultaNaoCompensatoriaTest() {
        RecordType multaNaoCompensatoria = obterTipoDeRegistro('Multa_nao_compensatoria');

        System.assertEquals(ItemDeManutencaoTipoDeRegistro.MULTA_NAO_COMPENSATORIA, multaNaoCompensatoria.Id);
    }

    @isTest
    public static void deveRetornarRecordTypeIdDiariasUtilizadasTest() {
        RecordType diariasUtilizadas = obterTipoDeRegistro('Diarias_utilizadas');

        System.assertEquals(ItemDeManutencaoTipoDeRegistro.DIARIAS_UTILIZADAS, diariasUtilizadas.Id);
    }
    
    @isTest
    public static void deveRetornarRecordTypeIdTaxaProrrogacaoTest() {
        RecordType diariasUtilizadas = obterTipoDeRegistro('Taxa_de_prorrogacao');

        System.assertEquals(ItemDeManutencaoTipoDeRegistro.TAXA_DE_PRORROGACAO, diariasUtilizadas.Id);
    }
}