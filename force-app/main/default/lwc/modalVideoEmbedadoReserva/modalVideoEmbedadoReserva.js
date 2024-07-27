import { LightningElement } from 'lwc';

export default class ModalVideoEmbedadoReserva extends LightningElement {
    
    closeModalOnclick() {
        this.template.querySelector('.slds-modal').classList.remove('slds-fade-in-open');
        this.template.querySelector('.slds-backdrop').classList.remove('slds-backdrop_open');
    }
}