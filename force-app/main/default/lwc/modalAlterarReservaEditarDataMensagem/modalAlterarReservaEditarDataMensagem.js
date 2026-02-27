import { LightningElement, api } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';  
import executarAlteracao from '@salesforce/apex/AlterarDataReservaController.executar';
import obterDadosDoCaso from '@salesforce/apex/SurveyController.obterDadosDoCaso';
import obterIdExternoSurvey from '@salesforce/apex/SurveyController.obterIdExternoSurvey';
import msgAlterarReservaPeriodoDisponibilidade from '@salesforce/label/c.msgAlterarReservaPeriodoDisponibilidade';
import msgAlterarReservaPontuacaoIgualSucesso from '@salesforce/label/c.msgAlterarReservaPontuacaoIgualSucesso';
import msgAlterarReservaTituloSucesso from '@salesforce/label/c.msgAlterarReservaTituloSucesso';
import isCommunity from '@salesforce/apex/AvisoInadimplenciaController.isCommunity';

export default class ModalAlterarReservaEditarDataMensagem extends NavigationMixin(LightningElement) {
    @api erro;
    @api msgAlteracao;
    @api informacoesDaReserva;
    @api checkin;
    @api checkout;
    @api diferencaValorReserva;
    @api assinaturasAtivas;
    @api totalDiariasSelecionadas;
    @api iniciarAcaoAlterarReserva;

    msgFinal;
    tituloFinal;
    showSpinner = false;
    showCloseButton = true;
    listaAssinaturas = [];
    comunidade = false;
    caseId;
    protocolId;
    surveyExternalId;
    
    labels = {
        msgAlterarReservaPeriodoDisponibilidade,
    };   

    connectedCallback() {
        this.getSurveyExternalId();
        this.getComunidade();

        if(this.assinaturasAtivas != null) {
            this.listaAssinaturas = this.assinaturasAtivas.listaAssinaturas.map(assinatura => ({
                id: assinatura.id,
                nomeAssinatura: assinatura.nomeAssinatura,
                diariasDisponiveis: assinatura.diariasDisponiveis,
                diariasSelecionadas: assinatura.diariasSelecionadas,
            }));
        }

        if (this.iniciarAcaoAlterarReserva) {
            this.alterarReserva();
        }
    }
    
    async getComunidade() {
        this.comunidade = await isCommunity();
    }

    async getSurveyExternalId() {
        try {
            this.surveyExternalId = await obterIdExternoSurvey();
        } catch (error) {
            console.error('Erro ao obter ID externo da pesquisa:', error);
        }
    }

    modalIsOpen = {
        modalAlterarReservaDataMsgIsOpen : true,
        modalEditarData : true,
    }

    closeModalOnclick() {
        try {
            this.modalIsOpen.modalAlterarReservaDataMsgIsOpen = false;
            this.modalIsOpen.modalEditarData = false;
            this.criadorEventosModal();
        } 
        catch (error) {
            console.error(error);
        }
    }

    refreshPageOnClick() { 
        try {
            document.location.reload();
        } 
        catch (error) {
            console.error(error);
        }
    }

    criadorEventosModal() {
        const modalEvents = new CustomEvent('modalmensagemevt', {
            detail: {
                modalAlterarReservaMsgIsOpen : this.modalIsOpen.modalAlterarReservaDataMsgIsOpen,
                modalEditarData : this.modalIsOpen.modalEditarData
            }
        })
        this.dispatchEvent(modalEvents);
    }

    async alterarReserva() {
        this.showSpinner = true;
        this.showCloseButton = false;

        let paramEntrada = {
            codigoDoHotel: this.informacoesDaReserva.codigoDoHotel,
            dataDeCheckIn: this.checkin,
            dataDeCheckOut: this.checkout,
            numeroDaReserva: this.informacoesDaReserva.numeroDaReservaNoResgate,
            numeroDoQuarto: this.informacoesDaReserva.itensDeResgate.length,
            hospedes: this.informacoesDaReserva.hospedes,
            resgate: this.informacoesDaReserva.resgate,
            diferencaValorReserva: this.diferencaValorReserva,
            listaAssinaturas: this.listaAssinaturas
        };

        executarAlteracao({entrada: paramEntrada})
        .then((result) => {
            this.preencherMensagemFinal(result);
        }).catch((error) => {
            console.error(error);
        }).finally(() => {
            this.showSpinner = false;
            this.iniciarAcaoAlterarReserva = false;
        })
    }

    preencherMensagemFinal(result) {
        this.msgAlteracao = null;
        this.showCloseButton = true;

        if (result.msgErro) {
            this.erro = result.msgErro;
        }
        else {
            this.msgFinal = msgAlterarReservaPontuacaoIgualSucesso;
            this.tituloFinal = this.formatLabel(msgAlterarReservaTituloSucesso, this.informacoesDaReserva.numeroDaReservaNoResgate); 
            this.buscarDadosDoCaso();
        }
    }

    async buscarDadosDoCaso() {
        try {
            const resgateId = this.informacoesDaReserva?.resgate?.Id;
            const results = await obterDadosDoCaso({ 
                resgateId: resgateId, 
                assuntoIdExterno: 'AS-0006' 
            });
            if (results) {
                this.caseId = results.caseId;
                this.protocolId = results.protocolId;
            }
        } catch (error) {
            console.error('Erro ao buscar dados do caso para a pesquisa:', error);
        }
    }

    formatLabel(stringToFormat, ...formattingArguments) {
        if (typeof stringToFormat !== 'string') throw new Error('\'stringToFormat\' must be a String');
        return stringToFormat.replace(/{(\d+)}/gm, (match, index) =>
            (formattingArguments[index] === undefined ? '' : `${formattingArguments[index]}`));
    }    
}