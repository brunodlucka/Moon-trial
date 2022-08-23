import { LightningElement, track, api, wire } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import buscarDestinos from '@salesforce/apex/DestinoController.consultarDestinos';
import { loadStyle } from 'lightning/platformResourceLoader';
import lightningIconCSS from '@salesforce/resourceUrl/LightningIconOmnibeesOverride';

export default class ConsultarDestino extends LightningElement {
    @api recordId;
    @track destino = "";
    @track detalhesDestino;
    @track comentariosDoCaso = "";
    @track mostrarSpinner = false;
    @track hideButton = false;
    listDestinos = [];
    timeoutId;
    destinoSelecionado = false;
    @track listDestinosExibicao = [];

    renderedCallback(){
        Promise.all([
            loadStyle(this, lightningIconCSS)
        ]);
    }

    exibirListaExibicao(result){
        this.listDestinos = result.destinos;
        this.template.querySelector("[data-id=listboxOptions]").classList.add("slds-is-open");
        let listDestinosAux = [];
        this.listDestinos.forEach(function(destino)
        {
            listDestinosAux.push(destino);
        })

        if(listDestinosAux.length > 0)
        {
            this.listDestinosExibicao = listDestinosAux;
        }else
        {
            this.listDestinosExibicao = null;
        }
        console.log('exibir',this.listDestinosExibicao);
    }

    buscarDestinos(dest) {
        console.log('teste2', this.destino);
        buscarDestinos({destino:dest})
            .then(result => {
                console.log('result',result);
                this.exibirListaExibicao(result);
            })
            .catch(error => {
                //tratarErroInesperado(error, this, error.body.message);
                console.log('error',error);
            });
    }

    isInputValidoParaPesquisa(element) {
        return element.target.value !== '' && element.target.value.length > 2;
    }

    handleOnBlur(){
        if(!this.isDestinoSelecionado()){
            this.destino = "";
            this.template.querySelector("[data-id=listboxOptions]").classList.remove("slds-is-open");
            this.enviarInputDestino(null);
        }
    }

    executarBusca(element){
        clearTimeout(this.timeoutId);
        this.destino = element.target.value;
        console.log('entrada',element.target.value);
        this.timeoutId = setTimeout(this.buscarDestinos.bind(this), 1000, element.target.value); // Adjust as necessary
    }

    removerListaExibicao(element){
        clearTimeout(this.timeoutId); // no-op if invalid id
        this.destino = element.target.value;
        this.listDestinos = [];
        this.listDestinosExibicao = this.listDestinos;
        this.template.querySelector("[data-id=listboxOptions]").classList.remove("slds-is-open");
    }

    mudarDestinoSelecionado(status){
        this.destinoSelecionado=status;
    }

    isDestinoSelecionado(){
        return this.destinoSelecionado === true;
    }

    async handleChangeDestino(element)
    {
        if(this.isDestinoSelecionado()){
            this.mudarDestinoSelecionado(false);
        }

        console.log('valor',element);
        if(this.isInputValidoParaPesquisa(element))
        {
            this.executarBusca(element);
        }else
        {
            this.removerListaExibicao(element);
        }
    }

    async verificarExistencia(event){
        let retorno;
        console.log('this.listDestinos',this.listDestinos);
        this.template.querySelector("[data-id=listboxOptions]").classList.remove("slds-is-open");
        this.destino = event.currentTarget.dataset.control;
        this.listDestinos.forEach((destino) => {
            if(event.currentTarget.dataset.id  === destino.id) {
                console.log('in',event.currentTarget.dataset.id);
                if(destino.tipoRegistro === 'Cidades') {
                    retorno = new Cidade(destino.cidadeId, destino.estadoId,destino.paisId,destino.nomeApiTipoRegistro);
                } else if(destino.tipoRegistro === 'Hotéis') {
                    retorno = new Hotel(destino.cidadeId, destino.estadoId,destino.paisId,destino.hotelId,destino.nomeApiTipoRegistro);
                }

            }
        })

        return await Promise.resolve(retorno);
    }

    enviarInputDestino(inputDestino){
        const newEvent = new CustomEvent('inputdestino',{
            detail: {
                inputDestino : inputDestino
            }
        });
        this.dispatchEvent(newEvent);
    }

    async handleSelectedDestino(event) {
        let retorno = await this.verificarExistencia(event);
        console.log('inputDestino',retorno);
        this.enviarInputDestino(retorno);
        this.mudarDestinoSelecionado(true);

    }
}

class Cidade{
    constructor(cidadeId,estadoId,paisId,tipoRegistro){
        this.cidadeId = cidadeId;
        this.estadoId = estadoId;
        this.paisId = paisId;
        this.tipoRegistro = tipoRegistro;
    }
}

class Hotel{
    constructor(cidadeId,estadoId,paisId,hotelId,tipoRegistro){
        this.cidadeId = cidadeId;
        this.estadoId = estadoId;
        this.paisId = paisId;
        this.hotelId = hotelId;
        this.tipoRegistro = tipoRegistro;
    }
}