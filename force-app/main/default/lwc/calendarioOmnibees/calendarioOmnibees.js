import { api, LightningElement, track} from "lwc";
import {toastErro } from 'c/showToast';
import { obterDataAtual, converterParaFormatoAmericano, addDays} from 'c/utils';
import { loadStyle } from 'lightning/platformResourceLoader';
import lightningCalendarCss from '@salesforce/resourceUrl/LightningCalendarOmnibeesOverride';
import FORM_FACTOR from '@salesforce/client/formFactor';
import limiteMaximoCheckIn from '@salesforce/apex/ConfiguracaoEmpresaUtils.obterLimiteMaximoCheckIn';
import limiteMaximoCheckOut from '@salesforce/apex/ConfiguracaoEmpresaUtils.obterLimiteMaximoCheckOut';

export default class CalendarioOmnibess extends LightningElement {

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

    get isMobile() {
        return FORM_FACTOR === 'Small';
    }

    obterLimiteMaximoCheckIn(hoje) {
        limiteMaximoCheckIn()
        .then((result) => {
            this.limiteCheckIn = result;
            let dataLimiteChekin = this.obterLimiteMaximoDeCheckIn(hoje);
            this.preencherDataMaximaDeCheckin(dataLimiteChekin);
        })
    }

    obterLimiteMaximoCheckOut(dataSelecionada) {
        limiteMaximoCheckOut()
        .then((result) => {
            this.limiteCheckOut = result;
            let dataMaximaCheckOut = this.definirDataMaximaDeCheckout(dataSelecionada);
            this.maxcheckout = converterParaFormatoAmericano(dataMaximaCheckOut);
        })
    }

    connectedCallback(){
        try {
            if(this.camposParaPreenchimentoAutomaticoPesquisa) {
                this.datasNaVertical = true;
                this.dataEntrada = converterParaFormatoAmericano(this.camposParaPreenchimentoAutomaticoPesquisa.dataDeCheckInAutomaticamente);
                this.dataSaida = converterParaFormatoAmericano(this.camposParaPreenchimentoAutomaticoPesquisa.dataDeCheckOutAutomaticamente);
                this.verificarTipoDeTela();
            }
            else{
                this.datasNaVertical = false;
                let hoje = obterDataAtual();
                this.preencherDataMinimaDeCheckin(hoje);
                this.obterLimiteMaximoCheckIn(hoje);
                this.verificarTipoDeTela();
            }
        }catch (erro) {
            toastErro("Erro innesperado no componente calendarioOmnibees",this, erro);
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

    inputCheckInChange(event){
        let dataSelecionada = new Date(event.target.value);
        this.dataEntrada = event.target.value;
        let dataMinimaCheckOut = this.definirDataMinimaDeCheckout(dataSelecionada);
        this.mincheckout = converterParaFormatoAmericano(dataMinimaCheckOut);
        this.obterLimiteMaximoCheckOut(dataSelecionada);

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

    obterLimiteMaximoDeCheckIn(targetDate){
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