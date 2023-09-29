import { LightningElement, api, track } from 'lwc';

export default class CancelamentoAssinaturasValores extends LightningElement {
    @api calculadoraCancelamentoListModel;
    @track listModelCancelamento;

    connectedCallback() {
        this.listModelCancelamento = this.calculadoraCancelamentoListModel.map(calcModel => {
            return {
                ...calcModel,
                tituloCard: calcModel.assinatura.Name,
                estiloSaldo: calcModel.saldoFinal >= 0 ? 'valorSaldoPositivo' : 'valorSaldoNegativo',
                ciclos: `${calcModel.ciclosPagos} / ${calcModel.totalCiclos}`
            }
        });
    }
}