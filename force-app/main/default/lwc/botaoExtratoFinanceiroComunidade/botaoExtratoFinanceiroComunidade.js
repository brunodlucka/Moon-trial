import { LightningElement } from 'lwc';

export default class BotaoExtratoFinanceiroComunidade extends LightningElement {

    showModal = false;

    handleClick() {
        this.showModal = true;
    }

    handleClose() {
        this.showModal = false;
    }
}