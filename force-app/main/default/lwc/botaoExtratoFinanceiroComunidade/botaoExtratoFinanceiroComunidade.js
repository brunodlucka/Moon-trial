import { api, LightningElement, track, wire } from 'lwc';

export default class BotaoExtratoFinanceiroComunidade extends LightningElement {

    @api recordId;
    @track contractId;
    showModal = false;

    handleClick() {
        this.contractId = this.recordId;
        this.showModal = true;
    }

    handleClose() {
        this.showModal = false;
    }

    handleFilhoEvento(event) {
        const mensagemDoFilho = event.detail.mensagem;
        this.showModal = false;
    }
}