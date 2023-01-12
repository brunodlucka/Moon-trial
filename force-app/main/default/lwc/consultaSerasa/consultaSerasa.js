import { LightningElement,track, api} from 'lwc';
import obterInformacoesDoSerasa from '@salesforce/apex/ConsultaSerasaController.obterInformacoesDoSerasa';

export default class ConsultaSerasa extends LightningElement {  
    @api recordId;
    @track dadosSerasa;
    @track carregouDados = false;
    @track loadSpinner = false;


    connectedCallback() {
        this.obterInformacoesDoSerasa();
    }

    obterInformacoesDoSerasa() {
        this.loadSpinner = true;
        obterInformacoesDoSerasa({Id : this.recordId})
        .then(result => {
            this.dadosSerasa = result;
            this.carregouDados = true;
        }).catch(error => {
            console.error('ERRO:' + error);
        }).finally(() => {
            this.loadSpinner = false;
        });
    }
}