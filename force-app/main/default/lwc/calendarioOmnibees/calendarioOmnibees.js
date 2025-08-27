import { api, LightningElement, track, wire} from "lwc";
import {toastErro } from 'c/showToast';
import { obterDataAtual, converterParaFormatoAmericano, addDays} from 'c/utils';
import { loadStyle } from 'lightning/platformResourceLoader';
import lightningCalendarCss from '@salesforce/resourceUrl/LightningCalendarOmnibeesOverride';
import FORM_FACTOR from '@salesforce/client/formFactor';
import limiteMaximoCheckIn from '@salesforce/apex/ConfiguracaoEmpresaUtils.obterLimiteMaximoCheckIn';
import limiteMaximoCheckOut from '@salesforce/apex/ConfiguracaoEmpresaUtils.obterLimiteMaximoCheckOut';

import { subscribe, unsubscribe, MessageContext } from 'lightning/messageService';
import BUSCA_ALTERNATIVA_CHANNEL from '@salesforce/messageChannel/buscaAlternativaChannel__c';

export default class CalendarioOmnibess extends LightningElement {

    mensagemFormatoDataCheckInCheckOut = 'Sua entrada não corresponde ao formato permitido DD/MM/AAAA';

    @api camposParaPreenchimentoAutomaticoPesquisa;
    @track minchekin;
    @track maxcheckin;
    @track mincheckout;
    @track maxcheckout;
    @track selector;
    @track disabled;
    @track dataEntrada;
    @track dataSaida;
    @track datasNaVertical;
    @track limiteCheckOut;
    limiteCheckIn;
    labelInputData;

    @wire(MessageContext)
    messageContext;

    get isMobile() {
        return FORM_FACTOR === 'Small';
    }

    obterLimiteMaximoCheckIn(hoje) {
        limiteMaximoCheckIn()
        .then((result) => {
            this.limiteCheckIn = result;
            let dataLimiteChekin = this.definirLimiteMaximoDeCheckIn(hoje);
            this.preencherDataMaximaDeCheckin(dataLimiteChekin);
        })
    }

    async obterLimiteMaximoCheckOut(dataSelecionada) {
        await limiteMaximoCheckOut()
        .then((result) => {
            this.limiteCheckOut = result;
            let dataMaximaCheckOut = this.definirDataMaximaDeCheckout(dataSelecionada);
            this.maxcheckout = converterParaFormatoAmericano(dataMaximaCheckOut);
        })
    }

    connectedCallback(){
        try {
            let hoje = obterDataAtual();
            this.preencherDataMinimaDeCheckin(hoje);
            this.obterLimiteMaximoCheckIn(hoje);
            if(this.camposParaPreenchimentoAutomaticoPesquisa) {
                this.datasNaVertical = true;
                this.dataEntrada = converterParaFormatoAmericano(this.camposParaPreenchimentoAutomaticoPesquisa.dataDeCheckInAutomaticamente);
                this.dataSaida = converterParaFormatoAmericano(this.camposParaPreenchimentoAutomaticoPesquisa.dataDeCheckOutAutomaticamente);
                this.minchekin = converterParaFormatoAmericano(this.camposParaPreenchimentoAutomaticoPesquisa.limiteDeCheckInMinAutomaticamente);
                this.maxcheckin = converterParaFormatoAmericano(this.camposParaPreenchimentoAutomaticoPesquisa.limiteDeCheckInMaxAutomaticamente);
                this.mincheckout = converterParaFormatoAmericano(this.camposParaPreenchimentoAutomaticoPesquisa.limiteDeCheckOutMinAutomaticamente);
                this.maxcheckout = converterParaFormatoAmericano(this.camposParaPreenchimentoAutomaticoPesquisa.limiteDeCheckOutMaxAutomaticamente);
            }
            else{
                this.datasNaVertical = false;
            }

            if (!this.subscription) {
                this.subscription = subscribe(
                    this.messageContext,
                    BUSCA_ALTERNATIVA_CHANNEL,
                    (message) => this.handleBuscaAlternativa(message)
                );
            }

            this.verificarTipoDeTela();
        }catch (erro) {
            toastErro("Erro innesperado no componente calendarioOmnibees",this, erro);
        }
    }

    handleBuscaAlternativa(message){

        if(message?.to != 'FormularioDePesquisa') return;

        if(message && message.buscaAlternativa && message.buscaAlternativa.checkIn && message.buscaAlternativa.checkOut){

            this.dataEntrada = converterParaFormatoAmericano(message.buscaAlternativa.checkIn);
            this.dataSaida = converterParaFormatoAmericano(message.buscaAlternativa.checkOut);

            let detail = {
                inputEntrada : this.dataEntrada, 
                inputSaida : this.dataSaida,
                minchekin : this.minchekin,
                maxcheckin : this.maxcheckin,
                mincheckout : this.mincheckout,
                maxcheckout : this.maxcheckout
            }
            this.dispararEventoParaContainer('inputcalendario', detail);

        }
    }

    verificarTipoDeTela() {
        if(this.isMobile) {
            this.labelInputData = 'none';
        }
        else {
            this.labelInputData = 'label-hidden';
        }
    }

    preencherDataMinimaDeCheckin(date){
        this.minchekin = converterParaFormatoAmericano(date);
    }

    preencherDataMaximaDeCheckin(date){
        this.maxcheckin = converterParaFormatoAmericano(date);
    }

    definirDataMinimaDeCheckout(dataSelecionada) {
        return addDays(dataSelecionada, 2);
    }

    definirDataMaximaDeCheckout(dataSelecionada) {
        return addDays(dataSelecionada, this.limiteCheckOut);
    }

    async inputCheckInChange(event){
        let dataSelecionada = new Date(event.target.value);
        this.dataEntrada = event.target.value;
        let dataMinimaCheckOut = this.definirDataMinimaDeCheckout(dataSelecionada);
        this.mincheckout = converterParaFormatoAmericano(dataMinimaCheckOut);
        await this.obterLimiteMaximoCheckOut(dataSelecionada);

        if (!this.dataSaida || this.dataSaida <= this.dataEntrada) {
            this.dataSaida = this.mincheckout;
        }

        let detail = {
            inputEntrada : this.dataEntrada, 
            inputSaida : this.dataSaida,
            minchekin : this.minchekin,
            maxcheckin : this.maxcheckin,
            mincheckout : this.mincheckout,
            maxcheckout : this.maxcheckout
        }
        this.dispararEventoParaContainer('inputcalendario', detail);

     }

    dispararEventoParaContainer(eventName, detail) {
        this.dispatchEvent(new CustomEvent(eventName, {detail:detail}));
    }

    inputCheckOutChange(event){
        this.dataSaida = event.target.value;

        let detail = {
            inputEntrada : this.dataEntrada, 
            inputSaida : this.dataSaida,
            minchekin : this.minchekin,
            maxcheckin : this.maxcheckin,
            mincheckout : this.mincheckout,
            maxcheckout : this.maxcheckout
        }
        this.dispararEventoParaContainer('inputcalendario', detail);
    }

    renderedCallback() {
        Promise.all([
            loadStyle(this, lightningCalendarCss)
        ])
    }

    definirLimiteMaximoDeCheckIn(targetDate){
        let dataLimite =  new Date(targetDate);
        dataLimite.setDate(dataLimite.getDate() + this.limiteCheckIn);
        return dataLimite;
    }

    get checkinInvalido() {
        if(this.dataEntrada) {
            return false;
        }
        return true;
    }
}