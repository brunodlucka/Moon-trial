import { LightningElement, api } from 'lwc';
import labelAlterarReservaBotaoCancelarQuarto from '@salesforce/label/c.labelAlterarReservaBotaoCancelarQuarto';

import ModalMontreal from "c/modalMontreal";

import labelModalCancelarQuartoModalMontrealCabecalho from'@salesforce/label/c.labelModalCancelarQuartoModalMontrealCabecalho';
import labelModalCancelarQuartoModalMontrealBotaoCancelar from'@salesforce/label/c.labelModalCancelarQuartoModalMontrealBotaoCancelar';
import msgModalCancelarQuartoErroDataCancelamento from'@salesforce/label/c.msgModalCancelarQuartoErroDataCancelamento';

export default class ModalAlterarReserva extends LightningElement {

    @api erro;
    @api resgate;
    labelBotaoCancelarQuarto = labelAlterarReservaBotaoCancelarQuarto;

    modalIsOpen = {
        modalAlterarReservaIsOpen : true,
        modalEditarHospedesIsOpen : false,
        modalEditarData : false,
        modalCancelarQuartoIsOpen : false
    }

    labels = {
        labelModalCancelarQuartoModalMontrealCabecalho,
        labelModalCancelarQuartoModalMontrealBotaoCancelar
    }

    mensagens = {
        msgModalCancelarQuartoErroDataCancelamento
    }

    closeModalOnclick() {
        this.modalIsOpen.modalAlterarReservaIsOpen = false;
        this.modalIsOpen.modalEditarHospedesIsOpen = false;
        this.modalIsOpen.modalEditarData = false;
        this.modalIsOpen.modalCancelarQuartoIsOpen = false;
        this.criadorEventosModal();
    }

    handleClickEditarHospedes() {
        this.modalIsOpen.modalAlterarReservaIsOpen = false;
        this.modalIsOpen.modalEditarHospedesIsOpen = true;
        this.modalIsOpen.modalEditarData = false;
        this.modalIsOpen.modalCancelarQuartoIsOpen = false;
        this.criadorEventosModal();
    }

    handleClickEditarData() {
        this.modalIsOpen.modalAlterarReservaIsOpen = false;
        this.modalIsOpen.modalEditarHospedesIsOpen = false;
        this.modalIsOpen.modalEditarData = true;
        this.modalIsOpen.modalCancelarQuartoIsOpen = false;
        this.criadorEventosModal();
    }

    handleClickCancelarQuarto() {
        let dataAtual = new Date().getTime();
        let dataCancelamentoGratis = Date.parse(this.resgate.Data_Cancelamento_Gratis__c);

        if (dataAtual >= dataCancelamentoGratis) {
            this.exibirMensagemDeErroForaDoPrazoDeAlteracao();
            return false;
        }

        this.modalIsOpen.modalAlterarReservaIsOpen = false;
        this.modalIsOpen.modalEditarHospedesIsOpen = false;
        this.modalIsOpen.modalEditarData = false;
        this.modalIsOpen.modalCancelarQuartoIsOpen = true;
        this.criadorEventosModal();
    }

    criadorEventosModal() {
        const modalEvents = new CustomEvent('modalevt', {
            detail: this.modalIsOpen
        })
        this.dispatchEvent(modalEvents);
    }

    async exibirMensagemDeErroForaDoPrazoDeAlteracao() {
        await ModalMontreal.open({
            title: this.labels.labelModalCancelarQuartoModalMontrealCabecalho,
            label: this.labels.labelModalCancelarQuartoModalMontrealCabecalho,
            content: this.mensagens.msgModalCancelarQuartoErroDataCancelamento,
            cancelLabel: this.labels.labelModalCancelarQuartoModalMontrealBotaoCancelar,
            variant: 'error',
            size: 'small'
        });
    }
}