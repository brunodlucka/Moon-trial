import { LightningElement, api } from 'lwc';

export default class ModalAlterarReserva extends LightningElement {

    @api erro;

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
        console.log(this.modalIsOpen);
        const modalEvents = new CustomEvent('modalevt', {
            detail: this.modalIsOpen
        })
        this.dispatchEvent(modalEvents);
    }
}