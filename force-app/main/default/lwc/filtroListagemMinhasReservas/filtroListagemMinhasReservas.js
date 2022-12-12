import { LightningElement, wire, track, api } from 'lwc';
import {
  toastErro
} from 'c/showToast';
import { getPicklistValues } from 'lightning/uiObjectInfoApi';
import STATUS_FIELD from '@salesforce/schema/Resgate__c.Status__c';
import { label  } from 'c/minhasReservasCustomLabels';
import pegarMinhasReservas from '@salesforce/apex/ResgateMinhasReservasController.minhasReservas';
import obtemIdRecordType from '@salesforce/apex/ResgateMinhasReservasController.obtemIdRecordType';
import FORM_FACTOR from '@salesforce/client/formFactor';
import lightningCalendarCss from '@salesforce/resourceUrl/LightningCalendarOmnibeesOverride';
import { loadStyle } from 'lightning/platformResourceLoader';
 
export default class FiltroListagemMinhasReservas extends LightningElement {
  @track labels = label;
  @track numeroDaReservaFiltro = '';
  @track statusDaReservaFiltro = '';
  @track dataInicio = '';
  @track dataFim = '';
  @track idRecordType;
  carregouDados = true;
  dataFimIsDisabled = true;
  btnFiltroIsDisabled = true;
  @track searchOptions;
  carregouLightningCalendarCss = false;

  @wire(obtemIdRecordType)  
  responseObtemIdRecordType({data}) {
      if (data) {
        this.idRecordType = data;
      }
  }

  @wire(getPicklistValues, {
    recordTypeId: "$idRecordType",
    fieldApiName: STATUS_FIELD
     })
  pickListValues({error, data}) {
    if(data) {
      this.searchOptions = [ { label: '', value: '', selected: true }, ...data.values ];
    } else if(error){
      console.log( error.body.message);
    }
    
  }; 
  
  connectedCallback() {
    this.buscaReservasBanco();
    this.verificarTipoDeTela();
  }

  renderedCallback() {
    this.carregarLightningCalendarCss();
  }

  carregarLightningCalendarCss() {
    if(!this.isMobile) {return;}
    if(this.carregouLightningCalendarCss) {return;}

    Promise.all([
      loadStyle(this, lightningCalendarCss)
    ])
    .then(() => {
      this.carregouLightningCalendarCss = true;
      console.log('Carregou >>> ' + this.carregouLightningCalendarCss);
    })
    .catch((error) => {
        console.error('erro: ', error);
    })
  }

  handleNumeroDaReservaChange(event) {
    this.numeroDaReservaFiltro = event.detail.value;
    this.buttonIsDisabled();
  } 

  handleSearchOptionChange(event) {
    this.statusDaReservaFiltro = event.detail.value;
    this.buttonIsDisabled();
  }

  handleCheckinChange(event) {
    if(event.detail.value != null) {
      this.dataInicio = event.detail.value;
      this.dataFimIsDisabled = false;
      this.buttonIsDisabled();
    } else {
      this.dataInicio = '';
      this.dataFim = '';
      this.dataFimIsDisabled = true;
      this.buttonIsDisabled();
    }
  }

  handleCheckoutChange(event) {
    if (event.detail.value < this.dataInicio) {
      const inputDataFim = this.template.querySelector('.dataFimInput');
      toastErro(this.labels.erroDataFimMenor, this)
      inputDataFim.value = '';
      this.buttonIsDisabled();
    } else {
      this.dataFim = event.detail.value;
    }
  }

  buscaReservasBanco() {
    this.carregouDados = false;
    pegarMinhasReservas({ numeroDaReserva: this.numeroDaReservaFiltro, statusDaReserva: this.statusDaReservaFiltro, dataInicio: this.dataInicio, dataFim: this.dataFim }).then((response) => {
      if(response.Status == 'ERRO'){
          toastErro(this.labels.MensagemErroBusca, this)
          return;
      }

      if((response.minhasReservas.length == 0) && (
          (this.numeroDaReservaFiltro) ||
          (this.statusDaReservaFiltro) ||
          (this.dataInicio) ||
          (this.dataFim)
        )){
          this.eventoFiltroReservas(response.minhasReservas);
          toastErro(this.labels.MensagemSemReservas, this);
      } else {
        console.log(response);
        this.eventoFiltroReservas(response.minhasReservas);
      }
    }).catch((error) => {
        toastErro(error.body.message, this, error);
    }).finally(() => {
        this.carregouDados = true;
    });
  }

  eventoFiltroReservas(retornoReservasDoBanco) {
    const minhasReservasEvent = new CustomEvent('filtroreservas', {
      detail: retornoReservasDoBanco
    })
    this.dispatchEvent(minhasReservasEvent);
  }

  handleClickFiltrar()  {
    this.buscaReservasBanco();
    this.exibirBotaoLimparFiltro();
  }

  handleClickLimparFiltro() {
    this.numeroDaReservaFiltro = '';
    this.statusDaReservaFiltro = '';
    this.dataInicio = '';
    this.dataFim = '';

    this.esconderBotaoLimparFiltro();
    this.buscaReservasBanco();
    this.btnFiltroIsDisabled = true;
    this.dataFimIsDisabled = true;
  }
  
  exibirBotaoLimparFiltro() {
    this.definirClasseCssBotaoLimparFiltro('slds-button btn-show');
  }

  esconderBotaoLimparFiltro() {
    this.definirClasseCssBotaoLimparFiltro('slds-button btn-hidden');
  }

  definirClasseCssBotaoLimparFiltro(classe) {
    console.log(classe);
    this.template.querySelector('[data-id="divblock"]').className = classe;
  }

  buttonIsDisabled() {
    if (
      (!this.numeroDaReservaFiltro) &&
      (!this.statusDaReservaFiltro) &&
      (!this.dataInicio) &&
      (!this.dataFim)
    ) {
      this.btnFiltroIsDisabled = true;
    } else {
      this.btnFiltroIsDisabled = false;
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

  get isMobile() {
    return FORM_FACTOR === 'Small';
  }
}