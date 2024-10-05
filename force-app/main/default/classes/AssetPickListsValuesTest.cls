@isTest
public class AssetPickListsValuesTest {
    @isTest
    public static void acertarConstantesTest() {
        System.assertEquals(AssetPickListsValues.DISPONIVEL, 'Disponível');
        System.assertEquals(AssetPickListsValues.INDISPONIVEL, 'Indisponível');
        System.assertEquals(AssetPickListsValues.UTILIZADO, 'Utilizado');
        System.assertEquals(AssetPickListsValues.CANCELADO_POR_UPGRADE, 'Cancelado por Upgrade');
        System.assertEquals(AssetPickListsValues.CANCELADO_POR_DOWNGRADE, 'Cancelado por Downgrade');
        System.assertEquals(AssetPickListsValues.CANCELADO_POR_REDUCAO, 'Cancelado por Redução');
        System.assertEquals(AssetPickListsValues.EM_CONVERSAO, 'Em conversão');
        System.assertEquals(AssetPickListsValues.CONVERTIDO, 'Convertido');
        System.assertEquals(AssetPickListsValues.CANCELADO, 'Cancelado');
        System.assertEquals(AssetPickListsValues.RESERVADO, 'Reservado');
        System.assertEquals(AssetPickListsValues.EM_PROCESSAMENTO, 'Em Processamento');
        System.assertEquals(AssetPickListsValues.CANCELADO_POR_MIGRACAO, 'Cancelado por migração de plano');
    }
}