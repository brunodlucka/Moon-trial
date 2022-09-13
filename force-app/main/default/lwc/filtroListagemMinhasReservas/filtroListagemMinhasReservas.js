import { LightningElement, wire, track, api } from 'lwc';
import {
  toastErro
} from 'c/showToast';
import { getPicklistValues } from 'lightning/uiObjectInfoApi';
import STATUS_FIELD from '@salesforce/schema/Resgate__c.Status__c';
import { label  } from 'c/minhasReservasCustomLabels';
import pegarMinhasReservas from '@salesforce/apex/ResgateMinhasReservasController.minhasReservas';
import obtemIdRecordType from '@salesforce/apex/ResgateMinhasReservasController.obtemIdRecordType';
 
export default class FiltroListagemMinhasReservas extends LightningElement {
  @track labels = label;
  @track numeroDaReservaFiltro = '';
  @track statusDaReservaFiltro = '';
  @track dataCheckinFiltro = '';
  @track dataCheckoutFiltro = '';


  @track
  idRecordType;
  carregouDados = true;
  btnFiltroIsDisabled = true;

  @track
  searchOptions;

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
      this.searchOptions = data.values;
    } else if(error){
      console.log( error.body.message);
    }
    
  }; 
  
  connectedCallback() {
    this.buscaReservasBanco();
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
    this.dataCheckinFiltro = event.detail.value;
    this.buttonIsDisabled();
  }

  handleCheckoutChange(event) {
    this.dataCheckoutFiltro = event.detail.value;
    this.buttonIsDisabled();
  }

  buscaReservasBanco() {
    this.carregouDados = false;
    pegarMinhasReservas({ numeroDaReserva: this.numeroDaReservaFiltro, statusDaReserva: this.statusDaReservaFiltro, dataCheckin: this.dataCheckinFiltro, dataCheckout: this.dataCheckoutFiltro }).then((response) => {
      if(response.Status == 'ERRO'){
          toastErro(this.labels.MensagemErroBusca, this)
          return;
      }

      if((response.minhasReservas.length == 0) && (
          (this.numeroDaReservaFiltro) ||
          (this.statusDaReservaFiltro) ||
          (this.dataCheckinFiltro) ||
          (this.dataCheckoutFiltro)
        )){
          this.eventoFiltroReservas(response.minhasReservas);
          toastErro(this.labels.MensagemSemReservas, this);
      } else {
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
    this.dataCheckinFiltro = '';
    this.dataCheckoutFiltro = '';

    this.esconderBotaoLimparFiltro();
    this.buscaReservasBanco();
    this.btnFiltroIsDisabled = true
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
      (!this.dataCheckinFiltro) &&
      (!this.dataCheckoutFiltro)
    ) {
      this.btnFiltroIsDisabled = true;
    } else {
      this.btnFiltroIsDisabled = false;
    }
  }
}