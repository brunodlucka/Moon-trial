import { api, LightningElement, wire, track } from 'lwc';
import FORM_FACTOR from '@salesforce/client/formFactor';
import { converterParaFormatoBrasileiro } from 'c/utils';

import { publish, subscribe, unsubscribe, MessageContext } from 'lightning/messageService';

export default class TelaDeListagemDeHoteisOmnibees extends LightningElement {

    @api idDoCaso;
    @api mostrarFiltros = false;

    @api informacoesDePaginacao;
    @api numeroDaPagina;
    @api acao;
    @api amenidadesDosHoteis;
    @api amenidadesDosQuartos;
    @api grupoDeFiltrosSelecionados;

    carregandoQuartos
    quartos = [];
    hotel = {};
    informacoesAdicionaisDoHotel = {};
    exibirListagem = true;

    @wire(MessageContext)
    messageContext;

    _hoteis;
    _camposParaPreenchimentoAutomaticoPesquisa;

    @track _buscaAlternativa;

    @api
    camposParaPreenchimentoAutomaticoPesquisa;

    connectedCallback() {}

    @api 
    get buscaAlternativa(){
        return this._buscaAlternativa;
    }
    set buscaAlternativa(value){
        this._buscaAlternativa = value;
    }
 
    @api
    get hoteis() {
        return this._hoteis;
    }

    set hoteis(value) {
        if(this.isMobile) {
            this.exibirListagem = true;
        }
        this._hoteis = value;
    }

    get checkin() {
        return converterParaFormatoBrasileiro(this.camposParaPreenchimentoAutomaticoPesquisa.dataDeCheckInAutomaticamente);
    }

    get checkout() {
        return converterParaFormatoBrasileiro(this.camposParaPreenchimentoAutomaticoPesquisa.dataDeCheckOutAutomaticamente);
    }

    get nomeLocal() {
        return this.camposParaPreenchimentoAutomaticoPesquisa.hotelPreenchidoAutomaticamente.nome;
    }

    get isMobile() {
        return FORM_FACTOR === 'Small';
    }

    filtrosOnClick() {
        this.mostrarFiltros = !this.mostrarFiltros;
    }

    quartosEncontrados(event){
        this.quartos = event.detail.quartos;
    }

    hoteisencontrados(event) {

        this.hoteis = event.detail.hoteis;
        this.acao = event.detail.acao;

        if(event.detail.buscaAlternativa){
           this.buscaAlternativa = JSON.parse(JSON.stringify(event.detail.buscaAlternativa));
        }

        this.template.querySelector('c-listar-hoteis-omnibees').redefinirAcao(this.acao);
    }

    definirBuscaAlternativa(buscaAlternativa){
        this.buscaAlternativa = buscaAlternativa;
    }

    eventoDeUltimaPaginaHandler(event) {
        const ultimaPagina = event.detail.ultimaPagina;

        if(ultimaPagina) {
            this.template.querySelector('c-listar-hoteis-omnibees').efetuarOperacoesDeUltimaPagina();
        }
    }

    verQuartosDoHotelHandler(event) {
        this.hotel = event.detail.hotel;
        this.informacoesAdicionaisDoHotel = event.detail.informacoesAdicionaisDoHotel;
        this.lancarEventoDeDetalhesDoHotel();
    }

    lancarEventoDeDetalhesDoHotel() {
        const hotel = this.hotel;
        const informacoesAdicionaisDoHotel = this.informacoesAdicionaisDoHotel;

        this.dispatchEvent(new CustomEvent('detalhesdohotel', {
            detail: {
                hotel, 
                informacoesAdicionaisDoHotel,
            },
        }));
    }

    limparFiltros() {
        this.template.querySelector('c-filtro-listagem-de-hoteis').limpar();
    }

    exibirListagemClick() {
        this.exibirListagem = !this.exibirListagem;
    }
}