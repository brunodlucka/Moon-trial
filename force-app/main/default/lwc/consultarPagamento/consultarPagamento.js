import { api, LightningElement, track, wire } from 'lwc';
import consultarPagamento from '@salesforce/apex/ConverterDiariasController.consultarPagamento';
import { CurrentPageReference } from 'lightning/navigation';
import { CloseActionScreenEvent } from 'lightning/actions';
import { toastErro } from 'c/showToast';
import { loadStyle } from 'lightning/platformResourceLoader';
import successAnimation from '@salesforce/resourceUrl/successAnimation';

const ERRO_INESPERADO_MSG = "Ocorreu um erro inesperado";


export default class ConsultarPagamento extends LightningElement {
    @api recordId;
    @track faturaDTO;
    @track carregouDados = false;
    @track loadSpinner = false;
    @track isDialogVisible = false;
    carregouCssExterno = false;

    @wire(CurrentPageReference)
    getStateParameters(currentPageReference) {
        if (currentPageReference) {
            this.recordId = currentPageReference.state.recordId;
        }
    }

    connectedCallback() {
        this.consultarPagamento();
    }

    renderedCallback() {
        this.carregarCssExterno();
    }

    consultarPagamento() {
        this.loadSpinner = true;
        consultarPagamento ({resgateId : this.recordId})
        .then(result => {

            if(result.ocorreuExcecao) {
                toastErro(ERRO_INESPERADO_MSG, this, null);
                this.dispatchEvent(new CloseActionScreenEvent());
                return;
            }

            this.faturaDTO = result;
            this.carregouDados = true;

        }).catch(error => {
            toastErro(ERRO_INESPERADO_MSG, this, error);
            console.error('error: ' + error);

        }).finally(() => {
            this.loadSpinner = false;
        });
    }

    carregarCssExterno() {
        if(this.carregouCssExterno) {return;}

        Promise.all([
            loadStyle(this, successAnimation)
        ])
        .then(() => {
            this.carregouCssExterno = true;
        })
        .catch((error) => {
            console.error('erro: ', error);
        })
    }

    concluirClick() {
        this.dispatchEvent(new CloseActionScreenEvent());
        eval("$A.get('e.force:refreshView').fire();");
    }
}