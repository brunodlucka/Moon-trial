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
import obterDadosDoCaso from '@salesforce/apex/SurveyController.obterDadosDoCaso';
import obterIdExternoSurvey from '@salesforce/apex/SurveyController.obterIdExternoSurvey';
import { toastErro } from 'c/showToast';

import obterQuantidadeDeDiariasUtilizadas from '@salesforce/apex/CancelarReservaOmnibeesController.obterQuantidadeDeDiariasUtilizadas';
import obterValorPagoComplemento from '@salesforce/apex/CancelarReservaOmnibeesController.obterValorPagoComplemento';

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
    caseId;
    protocolId;
    surveyExternalId;

    quantidadeDiariasResgate;
    retornoValorPago;

    semMulta = false;

    labels = {
        botaoCancelarReservaCancelamentoBloqueado, botaoCancelarReservaCancelamentoSemMulta,
        botaoCancelarReservaConfirmacao, botaoCancelarReservaBotaoVoltar, botaoCancelarReservaBotaoCancelarComMulta,
        botaoCancelarReservaBotaoVoltarHome, botaoCancelarReservaBotaoCancelar, botaoCancelarReservaCancelamentoNaoConfirmado,
        botaoCancelarReservaAtencaoCancelamentoComMulta, botaoCancelarReservaSemDevolucaoDeDiarias, botaoCancelarReservaConfirmadaComSucesso
    };

    get showCloseButton() {
        return !this.loadSpinner;
    }

    get cancelamentoConfirmadoComSucesso() {
        return `Você pediu e sua reserva ${this.resgate.Numero_da_reserva__c} foi cancelada com sucesso.`    
    }

    get cancelamentoConfirmadoComSucessoSecundario() {
        if (this.semMulta) {
            if (this.quantidadeDiariasResgate) {
                if (this.retornoValorPago && this.retornoValorPago.valorPagoComplemento) {
                    return `Devolvemos <span style="color: green;">${this.quantidadeDiariasResgate} ${this.quantidadeDiariasResgate == 1 ? 'diária' : 'diárias'}</span> do seu plano e foi gerada uma carta de crédito de <span style="color: green;">R$ ${this.retornoValorPago.valorPagoComplemento.toLocaleString('pt-BR', { minimumFractionDigits: 2, maximumFractionDigits: 2 })}</span>, com validade até ${this.retornoValorPago.dataValidadeCreditoFormatada}.`;
                }
    
                return `Devolvemos <span style="color: green;">${this.quantidadeDiariasResgate} ${this.quantidadeDiariasResgate == 1 ? 'diária' : 'diárias'}</span> do seu plano.`;
            }
        }

        return null;
    }

    get exibirMensagemDeConfirmacaoCancelamentoSemMulta() {
        if (this.semMulta && !this.cancelamentoConfirmado && !this.cancelamentoNaoConfirmado) {
            if (this.quantidadeDiariasResgate) {
                if (this.retornoValorPago && this.retornoValorPago.valorPagoComplemento) {
                    return `Poxa!😔 Você tem certeza de que deseja <span style="color: red;">cancelar</span> sua reserva?<br><br>
                            Cancelando agora, serão devolvidas <span style="color: green;">${this.quantidadeDiariasResgate} ${this.quantidadeDiariasResgate == 1 ? 'diária' : 'diárias'}</span> do seu plano e será gerada uma carta de crédito de <span style="color: green;">R$ ${this.retornoValorPago.valorPagoComplemento.toLocaleString('pt-BR', { minimumFractionDigits: 2, maximumFractionDigits: 2 })}</span>, com validade até ${this.retornoValorPago.dataValidadeCreditoFormatada}.<br><br>
                            Para utilizar a sua carta de crédito, pedimos que entre em contato com a nossa central de atendimento.`;
                }
    
                return `Poxa!😔 Você tem certeza de que deseja <span style="color: red;">cancelar</span> sua reserva?<br><br>
                        Cancelando agora, serão devolvidas <span style="color: green;">${this.quantidadeDiariasResgate} ${this.quantidadeDiariasResgate == 1 ? 'diária' : 'diárias'}</span> do seu plano.`;
            }
        }
        
        return null;
    }

    get exibirMensagemDeConfirmacaoCancelamentoComMulta() {
        if (!this.semMulta && !this.cancelamentoConfirmado && !this.cancelamentoNaoConfirmado) {
            if (this.quantidadeDiariasResgate) {
                if (this.retornoValorPago && this.retornoValorPago.valorPagoComplemento) {
                    return `<span style="color: red;">Atenção:</span> infelizmente, sua reserva já ultrapassou o prazo de cancelamento gratuito. Por isso, não será possível solicitar a devolução das suas diárias e do reembolso.<br><br>
                            Mesmo assim, você deseja <span style="color: red;">cancelar</span> sua reserva?`;
                }
    
                return `<span style="color: red;">Atenção:</span> infelizmente, sua reserva já ultrapassou o prazo de cancelamento gratuito. Por isso, não será possível solicitar a devolução das suas diárias.<br><br>
                        Mesmo assim, você deseja <span style="color: red;">cancelar</span> sua reserva?`;
            }
        }

        return null;
    }

    async connectedCallback() {
        this.getSurveyExternalId();
        this.loadSpinner = true;
        this.semMulta = this.cancelamentoSemMulta ? true : false;

        if (this.resgate) {
            if (this.cancelamentoSemMulta && this.resgate.QuantidadeParcelasComplemento__c) {
                await obterValorPagoComplemento({ idVindiComplemento: this.resgate.IdVindiComplemento__c, 
                                                  idAssinaturaVindi: this.resgate.Conta__r.Id_Assinatura_Vindi__c,
                                                  idConta: this.resgate.Conta__c })
                        .then(result => {
                            this.retornoValorPago = result;
                        }).catch(error => {
                            toastErro('Ocorreu um erro inesperado', this, error);
                        });
            }
            
            await obterQuantidadeDeDiariasUtilizadas({ idResgate: this.resgate.Id })
                    .then(result => {
                        this.quantidadeDiariasResgate = result;
                    }).catch(error => {
                        toastErro('Ocorreu um erro inesperado', this, error);
                    });
        }
        
        this.loadSpinner = false;
    }

    closeModalOnClick() {
        this.showModalCancelarReserva = false;
        this.criadorEventosModal();
    }

    criadorEventosModal() {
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
        const valorPago = this.retornoValorPago && this.retornoValorPago.valorPagoComplemento ? this.retornoValorPago.valorPagoComplemento : 0;
        executarCancelamento({resgateId : this.resgate.Id, semMulta : this.cancelamentoSemMulta, valorPagoComplemento: valorPago })
        .then(result => {
            if(result.cancelouComSucesso) {
                this.cancelamentoConfirmado = true;
                this.buscarDadosDoCaso();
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

    async buscarDadosDoCaso() {
        try {
            const results = await obterDadosDoCaso({ 
                resgateId: this.resgate?.Id, 
                assuntoIdExterno: 'AS-0017' 
            });
            if (results) {
                this.caseId = results.caseId;
                this.protocolId = results.protocolId;
            }
        } catch (error) {
            console.error('Erro ao buscar dados do caso para a pesquisa:', error);
        }
    }

    async getSurveyExternalId() {
        try {
            this.surveyExternalId = await obterIdExternoSurvey();
        } catch (error) {
            console.error('Erro ao obter ID externo da pesquisa:', error);
        }
    }
}