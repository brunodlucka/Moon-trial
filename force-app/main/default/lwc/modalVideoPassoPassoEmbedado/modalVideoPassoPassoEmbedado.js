import { LightningElement, track } from 'lwc';


export default class ModalVideoPassoPassoEmbedado extends LightningElement {

    @track abrirModal = false;

    abrirPopup() {
        this.abrirModal = true;
    }

    closeModalOnclick() {
        this.abrirModal = false;
    }

}