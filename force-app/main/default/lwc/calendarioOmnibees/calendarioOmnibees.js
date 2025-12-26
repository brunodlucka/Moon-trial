import { api, LightningElement, track, wire} from "lwc";
import {toastErro } from 'c/showToast';
import { obterDataHojeYYYYMMDD, somarDiasNaDataYYYYMMDD, formatarDataUTCParaYYYYMMDD } from 'c/dateUtils';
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
            this.maxcheckin = somarDiasNaDataYYYYMMDD(hoje, this.limiteCheckIn);
        })
    }

    async obterLimiteMaximoCheckOut(dataSelecionada) {
        await limiteMaximoCheckOut()
        .then((result) => {
            this.limiteCheckOut = result;
            this.maxcheckout = somarDiasNaDataYYYYMMDD(dataSelecionada, this.limiteCheckOut);
        })
    }

    connectedCallback(){
        try {
            let hoje = obterDataHojeYYYYMMDD();
            this.minchekin = hoje;
            this.obterLimiteMaximoCheckIn(hoje);

            if(this.camposParaPreenchimentoAutomaticoPesquisa) {
                this.datasNaVertical = true;
                this.dataEntrada = formatarDataUTCParaYYYYMMDD(new Date(this.camposParaPreenchimentoAutomaticoPesquisa.dataDeCheckInAutomaticamente));
                this.dataSaida = formatarDataUTCParaYYYYMMDD(new Date(this.camposParaPreenchimentoAutomaticoPesquisa.dataDeCheckOutAutomaticamente));
                this.minchekin = formatarDataUTCParaYYYYMMDD(new Date(this.camposParaPreenchimentoAutomaticoPesquisa.limiteDeCheckInMinAutomaticamente));
                this.maxcheckin = formatarDataUTCParaYYYYMMDD(new Date(this.camposParaPreenchimentoAutomaticoPesquisa.limiteDeCheckInMaxAutomaticamente));
                this.mincheckout = formatarDataUTCParaYYYYMMDD(new Date(this.camposParaPreenchimentoAutomaticoPesquisa.limiteDeCheckOutMinAutomaticamente));
                this.maxcheckout = formatarDataUTCParaYYYYMMDD(new Date(this.camposParaPreenchimentoAutomaticoPesquisa.limiteDeCheckOutMaxAutomaticamente));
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
            toastErro("Erro inesperado no componente calendarioOmnibees",this, erro);
        }
    }

    handleBuscaAlternativa(message){

        if(message?.to != 'FormularioDePesquisa') return;

        if(message && message.buscaAlternativa && message.buscaAlternativa.checkIn && message.buscaAlternativa.checkOut){

            this.dataEntrada = message.buscaAlternativa.checkIn;
            this.dataSaida = message.buscaAlternativa.checkOut;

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

    async inputCheckInChange(event){
        const dataSelecionada = event.target.value;
        this.dataEntrada = dataSelecionada;
        
        this.mincheckout = somarDiasNaDataYYYYMMDD(dataSelecionada, 2);
        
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

    get checkinInvalido() {
        if(this.dataEntrada) {
            return false;
        }
        return true;
    }
}