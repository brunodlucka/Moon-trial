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

    @track destinosVisiveis = false;

    janelaFoiClicada = null;

    renderedCallback(){
        Promise.all([
            loadStyle(this, lightningIconCSS)
        ]);
        // this.verificaDestinoSelecionado();
    }

    connectedCallback() {
        if(this.camposParaPreenchimentoAutomaticoPesquisa) {
            this.nomePesquisado = this.camposParaPreenchimentoAutomaticoPesquisa.hotelPreenchidoAutomaticamente.nome;
            this.exibirListBoxHotelCidade = false;
            this.buscarDestinos(this.nomePesquisado);
        }
        this.adicionarEventoDeFechamentoDoMenu();
    }

    verificaDestinoSelecionado(){
        if(this.nomePesquisado != null){
            this.mudarDestinoSelecionado(true);
        }
    }

    close() {
        this.destinosVisiveis = false;
        if(!this.isDestinoSelecionado() && this.nomePesquisado == null) {
            this.nomePesquisado = "";
        } else if (this.nomePesquisado == ""){
            this.mudarDestinoSelecionado(false);
        }
    }

    disconnectedCallback() {
        this.removerEventoDeFechamentoDoMenu();
    }

    adicionarEventoDeFechamentoDoMenu() {
        this.janelaFoiClicada = () => this.close();

        window.addEventListener('click', this.janelaFoiClicada);
    }

    removerEventoDeFechamentoDoMenu() {
        window.removeEventListener('click', this.janelaFoiClicada);
    }

    exibirListaExibicao(result){
        this.listDestinos = result.destinos;
        if(this.exibirListBoxHotelCidade){
            this.destinosVisiveis = true;
            this.exibirListBoxOptions();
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
                console.error('error',error);
            }).finally(()=>{
                this.exibirListBoxHotelCidade = true;
                this.removerLoader();
            })
    }

    obterLoader() {
        return this.template.querySelector('.loader');
    }

    exibirLoader() {
        this.obterLoader().classList.add('show');
    }

    removerLoader() {
        this.obterLoader().classList.remove('show');
    }

    isInputValidoParaPesquisa(element) {
        return element.target.value !== '' && element.target.value.length > 2;
    }

    executarBusca(element){
        this.exibirLoader();
        console.log('Mostrar spinner? ' + this.mostrarSpinner);
        clearTimeout(this.timeoutId);
        this.nomePesquisado = element.target.value;
        this.timeoutId = setTimeout(this.buscarDestinos.bind(this), 200, element.target.value); // Adjust as necessary
    }

    elementoFilhoFoiClicado(event) {
        event.stopPropagation();
    }

    removerListaExibicao(element){
        clearTimeout(this.timeoutId); // no-op if invalid id
        this.nomePesquisado = element.target.value;
        this.listDestinos = [];
        this.listDestinosExibicao = this.listDestinos;
        this.esconderListBoxOptions();
        this.removerLoader();
    }

    limparPesquisa() {
        this.nomePesquisado = "";
        this.listDestinos = [];
        this.listDestinosExibicao = [];
        this.esconderListBoxOptions();
        this.removerLoader();
    }

    mudarDestinoSelecionado(status){
        this.destinoSelecionado=status;
    }

    isDestinoSelecionado(){
        return this.destinoSelecionado === true;
    }

    async handleOnBlur() {
        if(!this.listDestinosExibicao) {return;}
        if(this.isDestinoSelecionado()) {return;}

        this.nomePesquisado = this.listDestinos[0].nomePadrao;

        this.inputDestino = await Promise.resolve(this.montarRetornoDestino(this.listDestinos[0]));

        this.esconderListBoxOptions();

        this.enviarInputDestino();
        this.mudarDestinoSelecionado(true);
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

    obterListBoxOptions() {
        return this.template.querySelector("[data-id=listboxOptions]");
    }

    esconderListBoxOptions() {
        this.obterListBoxOptions().classList.remove("slds-is-open");
    }

    exibirListBoxOptions() {
        this.obterListBoxOptions().classList.add("slds-is-open");
    }

    async verificarExistencia(event){
        let retorno;
        this.esconderListBoxOptions();
        this.nomePesquisado = event.currentTarget.dataset.control;
        this.listDestinos.forEach((destino) => {
            if(event.currentTarget.dataset.id  === destino.id) {
                retorno = this.montarRetornoDestino(destino);
            }
        })

        return await Promise.resolve(retorno);
    }

    montarRetornoDestino(destino) {
        let retorno;

        if(destino.tipoRegistro === 'Cidades') {
            retorno = new Cidade(destino.cidadeId, destino.estadoId, destino.paisId, destino.nomeApiTipoRegistro, destino.nome);
        } else if(destino.tipoRegistro === 'Hotéis') {
            retorno = new Hotel(destino.cidadeId, destino.estadoId, destino.paisId, destino.hotelId, destino.nomeApiTipoRegistro, destino.nome);
        }

        return retorno;
    }

    enviarInputDestino(){
        const newEvent = new CustomEvent('inputdestino',{
            detail: {
                inputDestino : this.inputDestino
            }
        });
        this.dispatchEvent(newEvent);
    }

    inputDestino;

    async handleSelectedDestino(event) {
        this.inputDestino = await this.verificarExistencia(event);
        this.enviarInputDestino();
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