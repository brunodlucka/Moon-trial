/**
 * Classe filha/derivada da classe CancelamentoAssinaturasAbstract. Exclusiva para as operações de cancelamento involuntário.
 * Autor: Leonardo Barão
 * Data: 08/09/2023
 */
public class CancelamentoInvoluntarioUseCase extends CancelamentoAssinaturasAbstract {
    public CancelamentoInvoluntarioUseCase(List<ParametrosProcesso> parametros, Case casoInvoluntario, Id accountId, Log log) {
        super(parametros, casoInvoluntario, accountId, log);
    }

    protected override void realizarOperacoesVindi(Account conta, Contrato_Pai__c contratoPai) {
        super.realizarOperacoesVindi(conta, contratoPai);
        this.assinaturaVindiCallout.deletarAssinatura(conta.Id_Assinatura_Vindi__c);
    }

    protected override String obterStatusAssinaturaCancelada(ParametrosProcesso parametros) {
        String statusAssinatura = SubscriptionPickListsValues.CANCELAMENTO_QUITADO_INVOLUNTARIO;

        if (saldoFinalPositivo(parametros)) { statusAssinatura = SubscriptionPickListsValues.CANCELAMENTO_CREDITO_INVOLUNTARIO; } 
        else if (saldoFinalNegativo(parametros)) { statusAssinatura = SubscriptionPickListsValues.CANCELAMENTO_DEBITO_INVOLUNTARIO; } 

        return statusAssinatura;
    }

    protected override String obterTipoDeCancelamentoDoCaso() {
        String tipoCancelamento = SubscriptionPickListsValues.CANCELAMENTO_QUITADO_INVOLUNTARIO;

        if (saldoFinalPositivo()) { tipoCancelamento = SubscriptionPickListsValues.CANCELAMENTO_CREDITO_INVOLUNTARIO; }
        else if (saldoFinalNegativo()) { tipoCancelamento = SubscriptionPickListsValues.CANCELAMENTO_DEBITO_INVOLUNTARIO; }

        return tipoCancelamento;
    }
}