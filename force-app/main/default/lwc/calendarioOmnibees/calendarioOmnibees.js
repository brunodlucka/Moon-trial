import { LightningElement, track} from "lwc";
import { toastAviso, toastErro } from 'c/showToast';
import { obterDataAtual, converterParaFormatoAmericano, addDays} from 'c/utils';
import { loadStyle } from 'lightning/platformResourceLoader';
import lightningCalendarCss from '@salesforce/resourceUrl/LightningCalendarOmnibeesOverride';

export default class CalendarioOmnibess extends LightningElement {

    @track minchekin;
    @track maxcheckin;
    @track mincheckout;
    @track maxcheckout;
    @track selector;
    @track disabled;
    @track dataEntrada;
    @track dataSaida;
    @track checkinInvalido;

    connectedCallback(){
        this.checkinInvalido = true;
        try {
            let hoje = obterDataAtual();
            this.preencherDataMinimaDeCheckin(hoje);

            let dataLimiteChekin = this.obterLimiteMaximoDeCheckIn(hoje);
            this.preencherDataMaximaDeCheckin(dataLimiteChekin);
        } catch (erro) {
            toastErro("Erro innesperado no componente calendarioOmnibees",this, erro);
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
        return addDays(dataSelecionada, 30);
    }

    liberarCampoDeCheckout(){this.checkinInvalido = false;}

    inputCheckInChange(event){
        this.liberarCampoDeCheckout();
        let dataSelecionada = new Date(event.target.value);
        this.dataEntrada = event.target.value;
        console.log('this.dataEntrada: ' + this.dataEntrada);

        let dataMinimaCheckOut = this.definirDataMinimaDeCheckout(dataSelecionada);
        let dataMaximaCheckOut = this.definirDataMaximaDeCheckout(dataSelecionada);
        
        console.log('minCheckOut: ' + dataMinimaCheckOut);
        console.log('maxCheckOut: ' + dataMaximaCheckOut);
        
        this.mincheckout = converterParaFormatoAmericano(dataMinimaCheckOut);
        this.maxcheckout = converterParaFormatoAmericano(dataMaximaCheckOut);
        console.log('this.maxcheckout: ' + this.maxcheckout);

        let detail = {
            inputEntrada : this.dataEntrada, 
            inputSaida : this.dataSaida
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
            inputSaida : this.dataSaida
        }
        this.dispararEventoParaContainer('inputcalendario', detail);
    }

    renderedCallback() {
        console.log(lightningCalendarCss);
        Promise.all([
            loadStyle(this, lightningCalendarCss)
        ])
    }

    obterLimiteMaximoDeCheckIn(targetDate){
        let dataLimite =  new Date(targetDate);
        dataLimite.setDate(dataLimite.getDate() + 90);
        return dataLimite;
    }
}