/**
 * Descrição: Modal utilizado para realizar cancelamento de quarto na reserva. 
 * Referência: Está acoplado na tela de detalhes da reserva (botão alterar reserva -> botão cancelar quarto) 
 * Autor: Leonardo Barão
 * Data: 20/07/2023
 */
import { LightningElement, track, api } from 'lwc';

import ModalSurveyMontreal from "c/modalSurveyMontreal";

import labelModalCancelarQuartoModalMontrealCabecalho from'@salesforce/label/c.labelModalCancelarQuartoModalMontrealCabecalho';
import labelModalCancelarQuartoModalMontrealBotaoCancelar from'@salesforce/label/c.labelModalCancelarQuartoModalMontrealBotaoCancelar';
import labelModalAlterarReservaFechar from'@salesforce/label/c.labelModalAlterarReservaFechar';
import labelModalCancelarQuartoModalMontrealBotaoOK from'@salesforce/label/c.labelModalCancelarQuartoModalMontrealBotaoOK';
import labelModalCancelarQuartoBotaoPrincipal from'@salesforce/label/c.labelModalCancelarQuartoBotaoPrincipal';
import labelModalCancelarQuartoTituloSelecionar from'@salesforce/label/c.labelModalCancelarQuartoTituloSelecionar';
import labelModalCancelarQuartoCheckBoxSelecionarQuarto from'@salesforce/label/c.labelModalCancelarQuartoCheckBoxSelecionarQuarto';
import msgModalCancelarQuartoAguardarCancelamento from'@salesforce/label/c.msgModalCancelarQuartoAguardarCancelamento';
import msgModalCancelarQuartoSelecionarPeloMenosUmQuarto from'@salesforce/label/c.msgModalCancelarQuartoSelecionarPeloMenosUmQuarto';
import msgModalCancelarQuartoConfirmarCancelamento from'@salesforce/label/c.msgModalCancelarQuartoConfirmarCancelamento';
import msgModalCancelarQuartoErroDataCancelamento from'@salesforce/label/c.msgModalCancelarQuartoErroDataCancelamento';
import msgModalCancelarQuartoErroNoCancelamento from'@salesforce/label/c.msgModalCancelarQuartoErroNoCancelamento';
import msgModalCancelarQuartoSucessoNoCancelamento from'@salesforce/label/c.msgModalCancelarQuartoSucessoNoCancelamento';
import telaDeDetalhesDaReservaHospedes from '@salesforce/label/c.telaDeDetalhesDaReservaHospedes';
import telaDeDetalhesDaReservaNome from '@salesforce/label/c.telaDeDetalhesDaReservaNome';

import cancelarQuartoOmnibees from '@salesforce/apex/CancelarQuartoOmnibeesController.cancelarQuartoOmnibees';
import obterDadosDoCaso from '@salesforce/apex/SurveyController.obterDadosDoCaso';

export default class ModalCancelarQuarto extends LightningElement {

    @track showSpinner = false;
    @track cancelamentoConfirmado = false;

    @api resgate;
    @api informacoesDaReserva;
    @api quartosSelecionados;

    quartosSelecionadosUpdate = [];
    modo=2;

    get showCloseButton() { 
        return !this.showSpinner;
    }

    labels = {
        labelModalCancelarQuartoModalMontrealCabecalho,
        labelModalCancelarQuartoModalMontrealBotaoCancelar,
        labelModalAlterarReservaFechar,
        labelModalCancelarQuartoModalMontrealBotaoOK,
        labelModalCancelarQuartoBotaoPrincipal,
        labelModalCancelarQuartoTituloSelecionar,
        labelModalCancelarQuartoCheckBoxSelecionarQuarto,
        telaDeDetalhesDaReservaHospedes,
        telaDeDetalhesDaReservaNome
    };

    mensagens = {
        msgModalCancelarQuartoAguardarCancelamento,
        msgModalCancelarQuartoSelecionarPeloMenosUmQuarto,
        msgModalCancelarQuartoConfirmarCancelamento,
        msgModalCancelarQuartoErroDataCancelamento,
        msgModalCancelarQuartoErroNoCancelamento,
        msgModalCancelarQuartoSucessoNoCancelamento
    }

    modalIsOpen = {
        modalAlterarReservaIsOpen : false,
        modalEditarHospedesIsOpen : false,
        modalEditarData : false,
        modalCancelarQuartoIsOpen : true
    };

    connectedCallback() {
        this.atualizarQuartosSelecionadosComItemDeResgate();
    }

    atualizarQuartosSelecionadosComItemDeResgate() {
        this.quartosSelecionados.forEach((quarto) => {
            if (quarto.statusDoQuarto != 'Cancelado') {
                const quartoUpdate = {
                    ...quarto,
                    Item_de_resgate__c : quarto.hospedes[0].Item_de_resgate__c
                }
    
                this.quartosSelecionadosUpdate.push(quartoUpdate);
            }
        });
    }

    async confirmarCancelamentoClick() {
        const itemDeResgateIds = this.retornaIdsItemDeResgateSelecionados();
        
        if (itemDeResgateIds.size == 0) {
            this.exibirMensagemDeAvisoParaSelecionarUmQuarto();
            return false;
        } else {
            await ModalSurveyMontreal.open({
                title: this.labels.labelModalCancelarQuartoModalMontrealCabecalho,
                label: this.labels.labelModalCancelarQuartoModalMontrealCabecalho,
                content: this.mensagens.msgModalCancelarQuartoConfirmarCancelamento,
                cancelLabel: this.labels.labelModalCancelarQuartoModalMontrealBotaoCancelar,
                okLabel: this.labels.labelModalCancelarQuartoModalMontrealBotaoOK,
                variant: 'question',
                size: 'small'
            }).then(result => {
                if (result) {
                    this.executaCancelamentoQuarto(itemDeResgateIds);
                }
            });
        }
    }

    executaCancelamentoQuarto(itens) {
        this.showSpinner = true;

        cancelarQuartoOmnibees({ itemDeResgateIds : Array.from(itens) })
        .then(result => {
            if (result) {
                this.cancelamentoConfirmado = true;
                this.exibirMensagemDeSucessoNoCancelamentoDeQuarto();
            } else {
                this.exibirMensagemDeErroNoCancelamentoDeQuarto();    
            }
        }).catch(error => {
            console.error(JSON.stringify(error));
            this.exibirMensagemDeErroNoCancelamentoDeQuarto();
        }).finally(() => {
            this.showSpinner = false;
        });
    }

    retornaIdsItemDeResgateSelecionados() {
        const itemDeResgateIds = new Set();
        const checkboxes = [...this.template.querySelectorAll('.cbCancelQuarto')].filter(input => input.checked);

        checkboxes.forEach((cb) => {
            let dataId = cb.getAttribute('data-id');
            if (!itemDeResgateIds.has(dataId)) {
                itemDeResgateIds.add(dataId);
            }
        });

        return itemDeResgateIds;
    }

    handleCheckBoxCancelarQuartoChange(e) {
        this.template.querySelectorAll(`[id="${e.target.id}"]`).forEach((input) => input.checked = e.target.checked);
    }

    async exibirMensagemDeAvisoParaSelecionarUmQuarto() {
        await ModalSurveyMontreal.open({
            title: this.labels.labelModalCancelarQuartoModalMontrealCabecalho,
            label: this.labels.labelModalCancelarQuartoModalMontrealCabecalho,
            content: this.mensagens.msgModalCancelarQuartoSelecionarPeloMenosUmQuarto,
            cancelLabel: this.labels.labelModalAlterarReservaFechar,
            variant: 'info',
            size: 'small'
        });
    }

    async exibirMensagemDeErroNoCancelamentoDeQuarto() {
        await ModalSurveyMontreal.open({
            title: this.labels.labelModalCancelarQuartoModalMontrealCabecalho,
            label: this.labels.labelModalCancelarQuartoModalMontrealCabecalho,
            content: this.mensagens.msgModalCancelarQuartoErroNoCancelamento,
            okLabel: this.labels.labelModalAlterarReservaFechar,
            variant: 'error',
            size: 'small'
        }).then(() => {
            this.closeModalOnclick();
        });
    }

    async exibirMensagemDeSucessoNoCancelamentoDeQuarto() {
        let caseId = this.resgate?.Caso__c;
        let protocolId = null;

        try {
            const results = await obterDadosDoCaso({ 
                resgateId: this.resgate?.Id, 
                assuntoIdExterno: 'AS-0107' 
            });
            if (results) {
                caseId = results.caseId || caseId;
                protocolId = results.protocolId;
            }
        } catch (error) {
            console.error('Erro ao buscar dados do caso para a pesquisa:', error);
        }

        await ModalSurveyMontreal.open({
            title: this.labels.labelModalCancelarQuartoModalMontrealCabecalho,
            label: this.labels.labelModalCancelarQuartoModalMontrealCabecalho,
            content: this.mensagens.msgModalCancelarQuartoSucessoNoCancelamento.replace('{0}', this.resgate.Numero_da_reserva__c),
            variant: 'success',
            size: 'small',
            resgateId: this.resgate?.Id,
            caseId: caseId,
            protocolId: protocolId
        }).then(() => {
            this.closeModalAndRefresh();
        });
    }

    closeModalOnclick() {
        this.modalIsOpen.modalAlterarReservaIsOpen = false;
        this.modalIsOpen.modalEditarHospedesIsOpen = false;
        this.modalIsOpen.modalEditarData = false;
        this.modalIsOpen.modalCancelarQuartoIsOpen = false;
        this.criadorEventosModal();
    }    

    closeModalAndRefresh() {
        this.modalIsOpen.modalAlterarReservaIsOpen = false;
        this.modalIsOpen.modalEditarHospedesIsOpen = false;
        this.modalIsOpen.modalEditarData = false;
        this.modalIsOpen.modalCancelarQuartoIsOpen = false;

        const modalEvents = new CustomEvent('botaofecharcancelarquartoevent', {
            detail: {
                modalCancelarQuartoIsOpen : this.modalIsOpen.modalCancelarQuartoIsOpen,
                cancelamentoConfirmado : this.cancelamentoConfirmado
            }
        });
        
        this.dispatchEvent(modalEvents);        
    }

    criadorEventosModal() {
        const modalEvents = new CustomEvent('botaocancelarquartoevent', {
            detail: {
                modalCancelarQuartoIsOpen : this.modalIsOpen.modalCancelarQuartoIsOpen,
            }
        });
        
        this.dispatchEvent(modalEvents);
    }
}