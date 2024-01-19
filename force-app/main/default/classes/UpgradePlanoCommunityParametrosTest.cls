@isTest
public class UpgradePlanoCommunityParametrosTest {
    @isTest
    public static void criarObjetoParametrosTest() {
        UpgradePlanoCommunityParametros params = new UpgradePlanoCommunityParametros();
        params.assinaturaId = '';
        params.cicloAtual = 0;
        params.contaId = '';
        params.credito = 0;
        params.mensalidadePlanoUpgrade = 0;
        params.novoPlanoId = '';
        params.totalCiclos = 0;

        Assert.isNotNull(params, 'O objeto deve ter sido inicializado');
    }
}