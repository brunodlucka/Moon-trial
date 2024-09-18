import { api, LightningElement, track, wire } from 'lwc';

export default class BotaoExtratoFinanceiroComunidade extends LightningElement {

    @api recordId;
    @track contractId;
    showModal = false;

    handleClick() {
        console.log('BOTAO COMUNIDADE recordId ----> ' + this.recordId);
        this.contractId = this.recordId;
        console.log('BOTAO COMUNIDADE this.contractId ----> ' + this.contractId);
        this.showModal = true;
    }

    handleClose() {
        this.showModal = false;
    }

    handleFilhoEvento(event) {
        const mensagemDoFilho = event.detail.mensagem;
        console.log('Mensagem recebida do filho:', mensagemDoFilho);

        this.showModal = false;
    }
}