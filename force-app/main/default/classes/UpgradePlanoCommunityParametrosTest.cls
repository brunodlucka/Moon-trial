@isTest
public class UpgradePlanoCommunityParametrosTest {
    @isTest
    public static void criarObjetoParametrosTest() {
        UpgradePlanoCommunityParametros params = new UpgradePlanoCommunityParametros();
<<<<<<< HEAD
        params.assinaturaId = 'a001';
        params.cicloAtual = 1;
        params.contaId = 'c001';
        params.credito = 100.0;
        params.mensalidadePlanoUpgrade = 50.0;
        params.novoPlanoId = 'p001';
        params.totalCiclos = 12;
        params.casoId = 'ca001';
        params.quantidadeDiariasUpgrade = 5;
        params.diariasRestantesContratadasDoPlanoAtual = 2;
        params.assinaturaEscolhida = 's001';
=======
        params.assinaturaId = '';
        params.cicloAtual = 0;
        params.contaId = '';
        params.credito = 0;
        params.mensalidadePlanoUpgrade = 0;
        params.novoPlanoId = '';
        params.totalCiclos = 0;
>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65

        Assert.isNotNull(params, 'O objeto deve ter sido inicializado');
    }
}