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
        console.log('RECORD: ' +this.recordId);
        this.loadSpinner = true;
        obterInformacoesDoSerasa({Id : this.recordId})
        .then(result => {
            this.dadosSerasa = result;
            console.log('Eduardo: ' + JSON.stringify(this.dadosSerasa));
            this.carregouDados = true;
        }).catch(error => {
            console.log('ERRO:' + error);
        }).finally(() => {
            this.loadSpinner = false;
        });
    }
}