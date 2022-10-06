import botaoCancelarReservaCancelamentoBloqueado from'@salesforce/label/c.botaoCancelarReservaCancelamentoBloqueado';
import botaoCancelarReservaCancelamentoSemMulta from'@salesforce/label/c.botaoCancelarReservaCancelamentoSemMulta';
import botaoCancelarReservaConfirmacao from'@salesforce/label/c.botaoCancelarReservaConfirmacao';
import botaoCancelarReservaBotaoVoltar from'@salesforce/label/c.botaoCancelarReservaBotaoVoltar';
import botaoCancelarReservaBotaoCancelarComMulta from'@salesforce/label/c.botaoCancelarReservaBotaoCancelarComMulta';
import botaoCancelarReservaBotaoVoltarHome from'@salesforce/label/c.botaoCancelarReservaBotaoVoltarHome';
import botaoCancelarReservaBotaoCancelar from'@salesforce/label/c.botaoCancelarReservaBotaoCancelar';
import botaoCancelarReservaCancelamentoNaoConfirmado from'@salesforce/label/c.botaoCancelarReservaCancelamentoNaoConfirmado';
import botaoCancelarReservaAtencaoCancelamentoComMulta from '@salesforce/label/c.botaoCancelarReservaAtencaoCancelamentoComMulta';
import botaoCancelarReservaSemDevolucaoDeDiarias from '@salesforce/label/c.botaoCancelarReservaSemDevolucaoDeDiarias';
import botaoCancelarReservaConfirmadaComSucesso from '@salesforce/label/c.botaoCancelarReservaConfirmadaComSucesso';

import { LightningElement, api } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';
import GreenCheck from '@salesforce/resourceUrl/GreenCheck';
import executarCancelamento from '@salesforce/apex/CancelarReservaOmnibeesController.executar';
import { toastErro } from 'c/showToast';

const ERRO_INESPERADO_MSG = "Ocorreu um erro inesperado";

export default class ModalCancelarReserva extends NavigationMixin(LightningElement) {

    images = {
        GreenCheck
    }

    loadSpinner = false;

    @api resgate;

    @api cancelamentoComMulta;
    @api cancelamentoSemMulta;
    @api cancelamentoBloqueado;
    dataCancelamentoSemMulta;

    showModalCancelarReserva = true;
    cancelamentoConfirmado = false;
    cancelamentoNaoConfirmado = false;

    labels = {
        botaoCancelarReservaCancelamentoBloqueado, botaoCancelarReservaCancelamentoSemMulta,
        botaoCancelarReservaConfirmacao, botaoCancelarReservaBotaoVoltar, botaoCancelarReservaBotaoCancelarComMulta,
        botaoCancelarReservaBotaoVoltarHome, botaoCancelarReservaBotaoCancelar, botaoCancelarReservaCancelamentoNaoConfirmado,
        botaoCancelarReservaAtencaoCancelamentoComMulta, botaoCancelarReservaSemDevolucaoDeDiarias, botaoCancelarReservaConfirmadaComSucesso
    };

     get cancelamentoConfirmadoComSucesso() {
        return this.labels.botaoCancelarReservaConfirmadaComSucesso
            .replace("{numeroDaReserva}", this.resgate.Numero_da_reserva__c);
    }

     renderedCallback() {
        if(this.cancelamentoSemMulta) {
            this.encontrarPalavraNoTextoEAlterarCorDaFonte('cancelamentoSemMulta', 'cancelar', null);
        }

        else if(this.cancelamentoComMulta) {
            this.encontrarPalavraNoTextoEAlterarCorDaFonte('atencaoMulta', 'Atenção:', 'multa');
            this.encontrarPalavraNoTextoEAlterarCorDaFonte('semDevolucao', 'não', null);
            this.encontrarPalavraNoTextoEAlterarCorDaFonte('confirmacaoCancelamento', 'cancelar', null);
        }
     }

    closeModalOnClick() {
        this.showModalCancelarReserva = false;
        this.criadorEventosModal();
    }

    criadorEventosModal() {
        console.log(this.modalIsOpen);
        const modalEvents = new CustomEvent('modalcancelarevt', {
            detail: {
                showModalCancelarReserva : this.showModalCancelarReserva,
                cancelamentoConfirmado : this.cancelamentoConfirmado 
            }
        })
        this.dispatchEvent(modalEvents);
    }

    confirmarCancelamentoComMulta() {
        this.executarCancelamento();
        this.cancelamentoComMulta = false;
    }

    confirmarCancelamentoSemMulta() {
        this.executarCancelamento();
        this.cancelamentoSemMulta = false;
    }

    closeModalCancelamentoConfirmado() {
        this.showModalCancelarReserva = false;
        this.criadorEventosModal();
    }

    closeModalCancelamentoNaoConfirmado() {
        this.cancelamentoNaoConfirmado = false;
        this.showModalCancelarReserva = false;
        this.criadorEventosModal();
    }

    executarCancelamento() {
        this.loadSpinner = true;
        executarCancelamento({resgate : this.resgate, semMulta : this.cancelamentoSemMulta})

        .then(result => {
            if(result.cancelouComSucesso) {
                this.cancelamentoConfirmado = true;
            }
            else {
                this.cancelamentoNaoConfirmado = true;
                toastErro(result.descricaoDoErro, this, null);
            }
        })

        .catch(error => {
            this.cancelamentoNaoConfirmado = true;
            toastErro(ERRO_INESPERADO_MSG, this, error);
        })

        .finally(() => {
            this.loadSpinner = false;
        });
    }

    encontrarPalavraNoTextoEAlterarCorDaFonte(idDoElemento, palavra, palavra2) {
        const texto = this.template.querySelector(`[data-id="${idDoElemento}"]`).innerText;
        if(texto === null) {return;}
        if(!texto.includes(palavra)) {return;}

        var resposta;

        if(palavra2 != null) {
            resposta = texto
                .replace(palavra, "<span style=\"color:red\">"+palavra+"</span>")
                .replace(palavra2, "<span style=\"color:red\">"+palavra2+"</span>");
        }
        else {
            resposta = texto.replace(palavra, "<span style=\"color:red\">"+palavra+"</span>");
        }

        resposta = '<b>'+resposta+'</b>';
        this.template.querySelector(`[data-id="${idDoElemento}"]`).innerHTML = resposta;
    }

}