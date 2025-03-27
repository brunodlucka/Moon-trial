/**
 * Classe filha/derivada da classe CancelamentoAssinaturasAbstract. Exclusiva para as operações de cancelamento voluntário.
 * Autor: Leonardo Barão
 * Data: 08/09/2023
 */
public class CancelamentoVoluntarioUseCase extends CancelamentoAssinaturasAbstract {
    public CancelamentoVoluntarioUseCase(List<ParametrosProcesso> parametros, Case casoCancelamento, Id accountId, Log log) {
        super(parametros, casoCancelamento, accountId, log);
    }

    protected override String obterStatusAssinaturaCancelada(ParametrosProcesso parametros) {
        String statusAssinatura = SubscriptionPickListsValues.CANCELAMENTO_QUITADO;

        if (parametros.saldoFinal > 0) { statusAssinatura = SubscriptionPickListsValues.CANCELAMENTO_CREDITO; } 
        else if (parametros.saldoFinal < 0) { statusAssinatura = SubscriptionPickListsValues.CANCELAMENTO_DEBITO; } 

        return statusAssinatura;
    }

    protected override String obterTipoDeCancelamentoDoCaso() {
        String tipoCancelamento = SubscriptionPickListsValues.CANCELAMENTO_QUITADO;

        if (this.saldoFinal > 0) { tipoCancelamento = SubscriptionPickListsValues.CANCELAMENTO_CREDITO; }
        else if (this.saldoFinal < 0) { tipoCancelamento = SubscriptionPickListsValues.CANCELAMENTO_DEBITO; }

        return tipoCancelamento;
    }
}