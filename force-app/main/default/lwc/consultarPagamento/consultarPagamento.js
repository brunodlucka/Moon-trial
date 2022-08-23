import { api, LightningElement, track, wire } from 'lwc';
import consultarPagamento from '@salesforce/apex/ConverterDiariasController.consultarPagamento';
import { CurrentPageReference } from 'lightning/navigation';
import { CloseActionScreenEvent } from 'lightning/actions';
import { toastErro } from 'c/showToast';

const ERRO_INESPERADO_MSG = "Ocorreu um erro inesperado";

export default class ConsultarPagamento extends LightningElement {
    @api recordId;
    @track faturaDTO;
    @track carregouDados = false;
    @track loadSpinner = false;
    @track isDialogVisible = false;

    @wire(CurrentPageReference)
    getStateParameters(currentPageReference) {
        if (currentPageReference) {
            this.recordId = currentPageReference.state.recordId;
        }
    }

    connectedCallback() {
        this.consultarPagamento();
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

    concluirClick() {
        this.dispatchEvent(new CloseActionScreenEvent());
        eval("$A.get('e.force:refreshView').fire();");
    }
}