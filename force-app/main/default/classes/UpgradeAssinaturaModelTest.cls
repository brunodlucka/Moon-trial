@isTest
public class UpgradeAssinaturaModelTest {
    @isTest
    public static void criarObjetoModeloTest() {
        UpgradeAssinaturaModel model = new UpgradeAssinaturaModel();
        model.cicloAtual = 0;
        model.credito = 0;
        model.diariasDisponiveis = 0;
        model.diariasQueSofreraoUpgrade = 0;
        model.diariasRestantesContratadasDoPlanoAtual = 0;
        model.mensalidadePlanoUpgrade = 0;
        model.novaMensalidadePlanoAtual = 0;
        model.novaMensalidadeTotal = 0;
        model.novoPlano = '';
        model.novoValorTotal = 0;
        model.totalCiclos = 0;
        model.totalCiclosNovoPlano = 0;
        
        Assert.isNotNull(model, 'O objeto deve ter sido inicializado');
    }
}