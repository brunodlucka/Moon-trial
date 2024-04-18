/**
 * UseCase utilizada para perder Oportunidade e inativar o cliente na Vindi. 
 * Essa UseCase tem a finalidade ser chamada na execução da classe PerderOportunidadePendenteBatch.
 * Autor: Leonardo Barão
 * Data: 12/04/2024
 */
public class PerderOportunidadePendenteUseCase implements Queueable, Database.AllowsCallouts {
    Opportunity oportunidade;
    Log log;

    ClienteVindiCallout clienteVindiCallOut;

    public PerderOportunidadePendenteUseCase(Opportunity oportunidade) {
        this.oportunidade = oportunidade;
        this.log = new Log();
        this.clienteVindiCallOut = new ClienteVindiCallout(this.log);
    }

    public void execute(QueueableContext context) {
        try {
            inativarClienteVindi();
            perderOportunidade();
        } catch (Exception ex) {
            System.debug('Exception PerderOportunidadePendenteUseCase: ' + 'Message: ' + ex.getMessage() + ' -> Stack:' + ex.getStackTraceString());
            this.log.excecaoSemSalvar(ex);
        } finally {
            this.log.setContaId(this.oportunidade?.AccountId);
            this.log.salvar();
        }
    }

    private void inativarClienteVindi() {
       this.clienteVindiCallOut.deletar(this.oportunidade.Account);
    }

    private void perderOportunidade() {
        this.oportunidade.StageName = OpportunityPickListsValues.FECHADOPERDIDO;
        this.oportunidade.Motivo_do_Insucesso__c = OpportunityPickListsValues.NAO_PAGAMENTO_PRIMEIRA_PARCELA;
        this.oportunidade.Bypass_Validacao__c = true;
        update this.oportunidade;

        this.oportunidade.Bypass_Validacao__c = false;
        update this.oportunidade;
    }
}