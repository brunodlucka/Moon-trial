/**
 * Classe filha/derivada da classe CancelamentoAssinaturasAbstract. Exclusiva para as operações de cancelamento voluntário.
 * Autor: Leonardo Barão
 * Data: 08/09/2023
 */
public class CancelamentoVoluntarioUseCase extends CancelamentoAssinaturasAbstract {
    public CancelamentoVoluntarioUseCase(List<ParametrosProcesso> parametros, Case casoCancelamento, Id accountId, Log log) {
        super(parametros, casoCancelamento, accountId, log);
    }

    protected override void realizarOperacoesVindi(Account conta, Contrato_Pai__c contratoPai) {
        super.realizarOperacoesVindi(conta, contratoPai);

        if (estaOcorrendoUmCancelamentoTotal()) { 
            this.assinaturaVindiCallout.deletarAssinatura(conta.Id_Assinatura_Vindi__c); 
        } else {
            for (ParametrosProcesso parametros : this.parametrosDasAssinaturasEmCancelamento) {
                SBQQ__Subscription__c assinaturaCancelada = this.assinaturaPorIdMap.get(parametros.subscriptionId);
                this.produtoAssinaturaVindiCallout.inativarProdutoNaAssinatura(assinaturaCancelada.SBQQ__OriginalQuoteLine__r.IdVindiItemAssinatura__c);
                if (assinaturaPossuiMultasEmAberto(parametros)) {
                    inativarMultasNaAssinaturaVindi(parametros);
                }
            }
        }
    }

    protected override String obterStatusAssinaturaCancelada(ParametrosProcesso parametros) {
        String statusAssinatura = SubscriptionPickListsValues.CANCELAMENTO_QUITADO;

        if (saldoFinalPositivo(parametros)) { statusAssinatura = SubscriptionPickListsValues.CANCELAMENTO_CREDITO; } 
        else if (saldoFinalNegativo(parametros)) { statusAssinatura = SubscriptionPickListsValues.CANCELAMENTO_DEBITO; } 

        return statusAssinatura;
    }

    protected override String obterTipoDeCancelamentoDoCaso() {
        String tipoCancelamento = SubscriptionPickListsValues.CANCELAMENTO_QUITADO;

        if (saldoFinalPositivo()) { tipoCancelamento = SubscriptionPickListsValues.CANCELAMENTO_CREDITO; }
        else if (saldoFinalNegativo()) { tipoCancelamento = SubscriptionPickListsValues.CANCELAMENTO_DEBITO; }

        return tipoCancelamento;
    }

    private Boolean assinaturaPossuiMultasEmAberto(ParametrosProcesso parametros) {
        return parametros.idsMultasEmAberto != null;
    }

    private void inativarMultasNaAssinaturaVindi(ParametrosProcesso parametros) {
        for (String idMultaEmAberto : parametros.idsMultasEmAberto) {
            this.produtoAssinaturaVindiCallout.inativarProdutoNaAssinatura(idMultaEmAberto);
        }
    }
}