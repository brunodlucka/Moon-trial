@isTest
public class UpgradePlanoCommunityParametrosTest {
    @isTest
    public static void criarObjetoParametrosTest() {
        UpgradePlanoCommunityParametros params = new UpgradePlanoCommunityParametros();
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

        Assert.isNotNull(params, 'O objeto deve ter sido inicializado');
    }
}