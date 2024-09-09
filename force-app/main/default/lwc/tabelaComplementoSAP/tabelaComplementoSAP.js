import { LightningElement, api } from 'lwc';
import { toastErro } from 'c/showToast';

import obterDocsTransacionaisComplementoSAP from '@salesforce/apex/ComplementoSAPController.obterDocsTransacionaisComplementoSAP';

export default class TabelaComplementoSAP extends LightningElement {
    @api recordId;
    dados = [];

    connectedCallback() {
        obterDocsTransacionaisComplementoSAP({ resgateId: this.recordId })
        .then(result => {
            this.dados = result;
        }).catch(error => {
            console.error(JSON.stringify(error));
            toastErro(JSON.stringify(error), this, error);
        })
    }
}