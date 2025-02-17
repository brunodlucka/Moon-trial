/**
 * UseCase utilizada para persistir os objetos do SF relacionados ao Upgrade de assinatura.
 * Essa UseCase tem a finalidade de realizar a persistencia nos objetos SF quando o Upgrade é feito pelo console.
 * Autor: Leonardo Barão
 * Data: 30/01/2025
 */
public class UpgradePlanoConsoleUseCase extends UpgradePlanoAbstract {

    public UpgradePlanoConsoleUseCase(UpgradePlanoAbstract.UpgradePlanoParametros parametros) {
        super(parametros);
    }

    public override void executar() {
        Savepoint sp = Database.setSavepoint();

        try {
            obterObjetos();
            sinalizarAtivosEmProcessamento();
            criarOportunidade(false);
            criarCotacao();
            criarLinhasDeCotacao();
            atualizarCaso();
        } catch (Exception ex) {
            System.debug('Exception UpgradePlanoConsoleUseCase >>> ' + ex.getMessage());
            System.debug(ex.getStackTraceString());
            Database.rollback(sp);
            
            this.log.excecaoSemSalvar(ex);
            this.log.setContaId(this.parametros?.contaId);
            this.log.salvar();
        }
    }

    private void atualizarCaso() {
        this.casoUpgrade.Status = CasePickListsValues.FINALIZADO;
        this.caseRepo.atualizar(this.casoUpgrade);
    }
}