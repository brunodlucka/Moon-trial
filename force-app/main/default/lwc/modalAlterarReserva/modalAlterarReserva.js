import { LightningElement, api } from 'lwc';

export default class ModalAlterarReserva extends LightningElement {

    @api erro;
    @api resgate;

    get obterClasseDinamica() {
        return `slds-button slds-button_brand slds-button_full-width slds-align_absolute-center ${this.desabilitaAcao ? 'botaoModalDesabilitado' : 'botaoModal'}`;
    }

    get desabilitaAcao() {
        return this.resgate && this.resgate.QuantidadeParcelasComplemento__c && this.resgate.QuantidadeParcelasComplemento__c > 0;
    }

    modalIsOpen = {
        modalAlterarReservaIsOpen : true,
        modalEditarHospedesIsOpen : false,
        modalEditarData : false,
    }

    closeModalOnclick() {
        this.modalIsOpen.modalAlterarReservaIsOpen = false;
        this.modalIsOpen.modalEditarHospedesIsOpen = false;
        this.modalIsOpen.modalEditarData = false;
        this.criadorEventosModal();
    }

    handleClickEditarHospedes() {
        this.modalIsOpen.modalAlterarReservaIsOpen = false;
        this.modalIsOpen.modalEditarHospedesIsOpen = true;
        this.modalIsOpen.modalEditarData = false;
        this.criadorEventosModal();
    }

    handleClickEditarData() {
        this.modalIsOpen.modalAlterarReservaIsOpen = false;
        this.modalIsOpen.modalEditarHospedesIsOpen = false;
        this.modalIsOpen.modalEditarData = true;
        this.criadorEventosModal();
    }

    criadorEventosModal() {
        const modalEvents = new CustomEvent('modalevt', {
            detail: this.modalIsOpen
        })
        this.dispatchEvent(modalEvents);
    }
}