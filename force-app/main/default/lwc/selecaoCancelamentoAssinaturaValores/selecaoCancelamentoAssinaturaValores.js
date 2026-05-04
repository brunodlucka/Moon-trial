import { LightningElement, api, track } from 'lwc';
import { FlowAttributeChangeEvent } from 'lightning/flowSupport';

export default class SelecaoCancelamentoAssinaturaValores extends LightningElement {

    @api calculadoraCancelamentoListModel;
    
    @api
    get assinaturasSelecionadas(){
        return this.listModelCancelamento.map(item => !!item.checked)
    }

    @track listModelCancelamento = [];

    connectedCallback() {
        this.listModelCancelamento = this.calculadoraCancelamentoListModel.map((item, index) => ({
            ...item,
            checked: false,
            idCheckbox: `chk-${index}`,
            tituloCard: item.assinatura.Name,
            ciclosPagos: item.ciclosPagos + '/' + item.totalCiclos
        }));

        this.notifyFlow();
    }

    handleCheckboxChange(event) {
        try {
            const index = Number(event.target.dataset.index);
            const value = event.target.checked ?? false;

            this.listModelCancelamento[index].checked = value;
            this.listModelCancelamento = [...this.listModelCancelamento];

            this.notifyFlow();

        } catch (err) {
            console.error('Erro no handleCheckboxChange', err);
        }
    }

    notifyFlow() {
        const assinaturasSelecionadas = this.listModelCancelamento.map(item => !!item.checked);

        this.dispatchEvent(
            new FlowAttributeChangeEvent('assinaturasSelecionadas', assinaturasSelecionadas)
        );
    }
<<<<<<< HEAD
}
=======
}
>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65
