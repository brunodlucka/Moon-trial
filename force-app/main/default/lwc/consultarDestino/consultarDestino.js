import { LightningElement, track, api, wire } from 'lwc';
import buscarDestinos from '@salesforce/apex/DestinoController.consultarDestinos';
import { loadStyle } from 'lightning/platformResourceLoader';
import lightningIconCSS from '@salesforce/resourceUrl/LightningIconOmnibeesOverride';

export default class ConsultarDestino extends LightningElement {
    @api recordId;
    @api camposParaPreenchimentoAutomaticoPesquisa;
    @track nomePesquisado = "";
    @track detalhesDestino;
    @track comentariosDoCaso = "";
    @track mostrarSpinner = false;
    @track exibirListBoxHotelCidade = true;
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

    connectedCallback() {
        if(this.camposParaPreenchimentoAutomaticoPesquisa) {
            this.nomePesquisado = this.camposParaPreenchimentoAutomaticoPesquisa.hotelPreenchidoAutomaticamente.nome;
            this.exibirListBoxHotelCidade = false;
            this.buscarDestinos(this.nomePesquisado);
        }
    }

    exibirListaExibicao(result){
        this.listDestinos = result.destinos;
        if(this.exibirListBoxHotelCidade){
            this.template.querySelector("[data-id=listboxOptions]").classList.add("slds-is-open");
        }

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
    }

    buscarDestinos(dest) {
        buscarDestinos({destino:dest})
            .then(result => {
                this.exibirListaExibicao(result);
            })
            .catch(error => {
                console.log('error',error);
            }).finally(()=>{
                this.exibirListBoxHotelCidade = true;
            })
    }

    isInputValidoParaPesquisa(element) {
        return element.target.value !== '' && element.target.value.length > 2;
    }

    handleOnBlur(){
        if(!this.isDestinoSelecionado()){
            this.nomePesquisado = "";
            this.template.querySelector("[data-id=listboxOptions]").classList.remove("slds-is-open");
            this.enviarInputDestino(null);
        }
    }

    executarBusca(element){
        clearTimeout(this.timeoutId);
        this.nomePesquisado = element.target.value;
        this.timeoutId = setTimeout(this.buscarDestinos.bind(this), 1000, element.target.value); // Adjust as necessary
    }

    removerListaExibicao(element){
        clearTimeout(this.timeoutId); // no-op if invalid id
        this.nomePesquisado = element.target.value;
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
        this.template.querySelector("[data-id=listboxOptions]").classList.remove("slds-is-open");
        this.nomePesquisado = event.currentTarget.dataset.control;
        this.listDestinos.forEach((destino) => {
            if(event.currentTarget.dataset.id  === destino.id) {
                if(destino.tipoRegistro === 'Cidades') {
                    retorno = new Cidade(destino.cidadeId, destino.estadoId, destino.paisId, destino.nomeApiTipoRegistro, destino.nome);
                } else if(destino.tipoRegistro === 'Hotéis') {
                    retorno = new Hotel(destino.cidadeId, destino.estadoId, destino.paisId, destino.hotelId, destino.nomeApiTipoRegistro, destino.nome);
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
        this.enviarInputDestino(retorno);
        this.mudarDestinoSelecionado(true);

    }
}

class Cidade{
    constructor(cidadeId, estadoId, paisId, tipoRegistro, nome){
        this.cidadeId = cidadeId;
        this.estadoId = estadoId;
        this.paisId = paisId;
        this.tipoRegistro = tipoRegistro;
        this.nome = nome;
    }
}

class Hotel{
    constructor(cidadeId, estadoId, paisId, hotelId, tipoRegistro, nome){
        this.cidadeId = cidadeId;
        this.estadoId = estadoId;
        this.paisId = paisId;
        this.hotelId = hotelId;
        this.tipoRegistro = tipoRegistro;
        this.nome = nome;
    }
}