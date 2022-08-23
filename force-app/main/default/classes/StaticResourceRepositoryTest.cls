@isTest
public class StaticResourceRepositoryTest {

    @isTest
    public static void obterPeloNomeTest() {
        StaticResource recursoEstatico = new StaticResourceRepository().obterPeloNome('ModeloDeEnvioDeExtratoFinaneiro');

        System.assert(recursoEstatico != null, 'Deveria existir um recurso estático com esse nome');
    }
}