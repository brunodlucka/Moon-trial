import { LightningElement, api, wire } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';
import { getRecord } from 'lightning/uiRecordApi';
import campoProtocolo from '@salesforce/schema/Case.Protocolo__c';

import LogoMontrealHorizontalSemBorda from '@salesforce/resourceUrl/LogoMontrealClube';
import GreenCheck from '@salesforce/resourceUrl/GreenCheck';
import IconePessoa from '@salesforce/resourceUrl/IconePessoa';
import IconeCalendario from '@salesforce/resourceUrl/IconeCalendario';
import IconeLocalizacao from '@salesforce/resourceUrl/IconeLocalizacao';

import modalConfirmacaoReservaReserva from '@salesforce/label/c.modalConfirmacaoReservaReserva';
import modalConfirmacaoReservaConfirmada from '@salesforce/label/c.modalConfirmacaoReservaConfirmada';
import modalConfirmacaoReservaComSucesso from '@salesforce/label/c.modalConfirmacaoReservaComSucesso';
import modalConfirmacaoReservaConsumo from '@salesforce/label/c.modalConfirmacaoReservaConsumo';
import modalConfirmacaoReservaDiaria from '@salesforce/label/c.modalConfirmacaoReservaDiaria';
import modalConfirmacaoReservaDiarias from '@salesforce/label/c.modalConfirmacaoReservaDiarias';
import modalConfirmacaoReservaAssinatura from '@salesforce/label/c.modalConfirmacaoReservaAssinatura';
import modalConfirmacaoReservaAssinaturas from '@salesforce/label/c.modalConfirmacaoReservaAssinaturas';
import modalConfirmacaoReservaInformarHospedes from '@salesforce/label/c.modalConfirmacaoReservaInformarHospedes';
import modalConfirmacaoReservaPreencherDepois from '@salesforce/label/c.modalConfirmacaoReservaPreencherDepois';
import modalConfirmacaoReservaAdultos from '@salesforce/label/c.modalConfirmacaoReservaAdultos';
import modalConfirmacaoReservaCriancas from '@salesforce/label/c.modalConfirmacaoReservaCriancas';
import modalConfirmacaoReservaQuartos from '@salesforce/label/c.modalConfirmacaoReservaQuartos';
import obterIdExternoSurvey from '@salesforce/apex/SurveyController.obterIdExternoSurvey';

export default class ModalConfirmacaoReserva extends NavigationMixin(LightningElement) {

    @api detalhesDoHotel;
    @api checkin;
    @api checkout;
    @api hospedesCriancas;
    @api hospedesAdultos;
    @api quantidadeQuartos;
    @api idCaso;
    @api quantidadeDiarias;
    @api quantidadeAssinaturas;
    @api quantidadeParcelasComplemento;
    @api valorTotalComplemento;
    @api isCommunity;
    @api resgateId;
    surveyExternalId;
    idProtocolo;

    images = {
        LogoMontrealHorizontalSemBorda,
        GreenCheck,
        IconePessoa,
        IconeCalendario,
        IconeLocalizacao
    }

    labels = {
        modalConfirmacaoReservaReserva,
        modalConfirmacaoReservaConfirmada,
        modalConfirmacaoReservaComSucesso,
        modalConfirmacaoReservaConsumo,
        modalConfirmacaoReservaDiaria,
        modalConfirmacaoReservaDiarias,
        modalConfirmacaoReservaAssinatura,
        modalConfirmacaoReservaAssinaturas,
        modalConfirmacaoReservaInformarHospedes,
        modalConfirmacaoReservaPreencherDepois,
        modalConfirmacaoReservaAdultos,
        modalConfirmacaoReservaCriancas,
        modalConfirmacaoReservaQuartos,
    }

    @wire(getRecord, { recordId: '$idCaso', fields: [campoProtocolo] })
    caseDetails({ error, data }) {
        if (data) {
            this.idProtocolo = data.fields.Protocolo__c.value;
        }
        else if (error) {
            console.error(error);
        }
    }
    
    connectedCallback(){
        this.obterSurveyExternalId();
    }

    obterSurveyExternalId(){
        obterIdExternoSurvey().then(result=>{
            this.surveyExternalId = result
        })
    }

    get deveRenderizarSurvey(){
        return Boolean(this.isCommunity) && Boolean(this.surveyExternalId);
    }

    get diariaSingular() {
        return this.quantidadeDiarias == 1;
    }

    get assinaturaSingular() {
        return this.quantidadeAssinaturas == 1;
    }

    get textoDinamicoConsumo() {
        if (this.quantidadeParcelasComplemento > 0) {
            return `${this.labels.modalConfirmacaoReservaConsumo} <span style="color: #BF0000;">${this.quantidadeDiarias} ${this.diariaSingular ? 'diária' : 'diárias'}</span> do seu plano e gerou um adicional de <span style="color: #BF0000;">R$ ${this.valorTotalComplemento.toLocaleString('pt-BR', { minimumFractionDigits: 2, maximumFractionDigits: 2 })}</span>, 
			que será pago em <span style="color: #BF0000;">${this.quantidadeParcelasComplemento} ${this.quantidadeParcelasComplemento == 1 ? 'vez' : 'vezes'}</span> de <span style="color: #BF0000;">R$ ${(Math.floor((this.valorTotalComplemento / this.quantidadeParcelasComplemento) * 100) / 100).toLocaleString('pt-BR', { minimumFractionDigits: 2, maximumFractionDigits: 2 })}</span>.`;
        }

        return `${this.labels.modalConfirmacaoReservaConsumo} <span style="color: #BF0000;">${this.quantidadeDiarias} ${this.diariaSingular ? 'diária' : 'diárias'}</span> do seu plano.`;
    }

    async navegarParaListaDeReservas() {
        if(this.isCommunity) {
            this.navegarParaConsultarReservas();
        }
        else{
            this.navegarParaProtocolo();
        }
    }

    async navegarParaEdicaoDeHospedes() {
        this.dispatchEvent(new CustomEvent("exibirmodeleditarhospedes", {
            detail: {
                modalEditarHospedes: true,
                modalConfirmacaoReserva: false
            }
        }));
    }

    navegarParaConsultarReservas() {
        this[NavigationMixin.Navigate]({
            type: 'comm__namedPage',
            attributes: {
                name: 'Minhas_Reservas__c'
            }
        });
    }

    navegarParaProtocolo() {
        this[NavigationMixin.Navigate]({
            type: 'standard__recordPage',
            attributes: {
                recordId: this.idProtocolo,
                actionName: 'view'
            }
        }, true); // "true" substitui a página atual do browser pela página que está sendo redirecionada
    }
}