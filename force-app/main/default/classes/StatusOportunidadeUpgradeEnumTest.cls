@isTest
public class StatusOportunidadeUpgradeEnumTest {
    @isTest
    public static void validarValoresEnumTest() {
        System.assertEquals(StatusOportunidadeUpgradeEnum.ANALISE_CREDITO.name(), 'ANALISE_CREDITO');
        System.assertEquals(StatusOportunidadeUpgradeEnum.FECHADO_GANHO.name(), 'FECHADO_GANHO');
        System.assertEquals(StatusOportunidadeUpgradeEnum.ERRO.name(), 'ERRO');
    }
}