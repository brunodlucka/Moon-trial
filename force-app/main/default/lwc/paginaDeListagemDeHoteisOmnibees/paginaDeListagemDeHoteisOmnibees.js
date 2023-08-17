import { api, LightningElement, track  } from 'lwc';
import FORM_FACTOR from '@salesforce/client/formFactor';
import { converterParaFormatoBrasileiro } from 'c/utils';

import CarecteristicasHotel from '@salesforce/label/c.SecaoCaracteristicaHotel';

const TELA_LISTAGEM_DE_HOTEIS = 'TELA_LISTAGEM_DE_HOTEIS';
const TELA_DETALHES_DO_HOTEL = 'TELA_DETALHES_DO_HOTEL';

const CRUMB_SELECAO_QUARTOS_LABEL = 'Seleção de quartos';
const CRUMB_SELECAO_QUARTOS_NAME = 'SELECIONAR_QUARTOS';
const CRUMB_LISTAGEM_HOTEIS_LABEL = 'Lista de hotéis';
const CRUMB_LISTAGEM_HOTEIS_NAME = 'LISTAGEM_HOTEL';
export default class PaginaDeListagemDeHoteisOmnibees extends LightningElement {
    tela = null;

    @track crumbNavigation = [];

    @api idDoCaso;
    @api mostrarFiltros = false;

    @api informacoesDePaginacao;
    @api numeroDaPagina;
    @api acao;
    @api amenidadesDosHoteis;
    @api amenidadesDosQuartos;
    
    grupoDeFiltrosSelecionados = {};

    carregandoQuartos
    quartos = [];
    hoteis = [];
    hotel = {};
    informacoesAdicionaisDoHotel = {};
    exibirListagem = false;
    exibirDetalhesDoHotel = false;

    activeSections = ['A'];
    activeSectionsMessage = '';

    label = {
        CarecteristicasHotel
    };
    
    @api
    camposParaPreenchimentoAutomaticoPesquisa;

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

    get exibirTelaDeListagemDeHoteis() {
        return this.tela === TELA_LISTAGEM_DE_HOTEIS;
    }

    get exibirTelaDeDetalhesDoHotel() {
        return this.tela === TELA_DETALHES_DO_HOTEL;
    }

    connectedCallback() {
        this.preencherFiltroPesquisaInicial();
        this.breadCrumbHome();
        this.grupoDeFiltrosSelecionados.hoteis = [];
    }

    definirAcao(acao) {
        this.acao = acao;
    }

    definirInformacoesDePaginacao(informacoesDePaginacao) {
        this.informacoesDePaginacao = informacoesDePaginacao;
    }

    definirNumeroDaPaginaAtual(numeroDaPagina) {
        this.numeroDaPagina = numeroDaPagina;
    }

    definirAmenidadesDosHoteis(amenidadesDosHoteis) {
        this.amenidadesDosHoteis = amenidadesDosHoteis;
    }

    definirAmenidadesDosQuartos(amenidadesDosQuartos) {
        this.amenidadesDosQuartos = amenidadesDosQuartos;
    }

    definirCategoriasSelecionadas(categoriasSelecionadas){
        this.grupoDeFiltrosSelecionados.categoriasSelecionadas = categoriasSelecionadas
    }

    definirAmenidadesDosHoteisSelecionadas(amenidadesHotelSelecionadas){
        this.grupoDeFiltrosSelecionados.amenidadesHotelSelecionadas = amenidadesHotelSelecionadas
    }

    definirAmenidadesDosQuartosSelecionadas(amenidadesQuartoSelecionadas) {
        this.grupoDeFiltrosSelecionados.amenidadesQuartoSelecionadas = amenidadesQuartoSelecionadas
    }

    definirRegimesDeAlimentacaoSelecionados(regimesDeAlimentacaoSelecionados){
        this.grupoDeFiltrosSelecionados.regimesDeAlimentacaoSelecionados = regimesDeAlimentacaoSelecionados
    }

    definirTela(tela) {
        this.tela = tela;
    }

    breadCrumbHome(){
        this.adicionarCrumbNavigation(CRUMB_LISTAGEM_HOTEIS_LABEL, CRUMB_LISTAGEM_HOTEIS_NAME);
    }

    adicionarCrumbNavigation(label, name){
        this.crumbNavigation.push({label:label, name:name, index:this.crumbNavigation.length});
    }

    adicionarCrumb(){
        if(this.crumbNavigation.length === 1){
            this.adicionarCrumbNavigation(CRUMB_SELECAO_QUARTOS_LABEL, CRUMB_SELECAO_QUARTOS_NAME);
        }
    }

    removeCrumb(indiceInicial) {
        if(indiceInicial != -1){
            this.crumbNavigation.splice(indiceInicial);
        }
    }

    mostrarCrumbSelecionado(event){
        const name = event.currentTarget.name;
        event.preventDefault();

        let crumbEncontrado = this.crumbNavigation.find(crumb => crumb.name == name);
        this.crumbNavigation = [...this.crumbNavigation.filter(crumb => crumb.index <= crumbEncontrado.index)];
    }

    handleCrumbNavigationClicado(event){
        const name = event.target.name;
        event.preventDefault();

        this.mostrarCrumbSelecionado(event);
        this.navegarPara(name);
    }

    navegarPara(crumbSelecionado) {
        if (crumbSelecionado === CRUMB_LISTAGEM_HOTEIS_NAME) {
            this.hoteis = this.grupoDeFiltrosSelecionados.hoteis;
            this.definirTela(TELA_LISTAGEM_DE_HOTEIS);
            this.removeCrumb(this.crumbNavigation.findIndex(crumb => crumb.name === CRUMB_SELECAO_QUARTOS_NAME));
        }
    }
    
    preencherFiltroPesquisaInicial() {
        let dataDeCheckInAutomaticamente = new Date(new Date().getTime()+(30*24*60*60*1000));
        let dataDeCheckOutAutomaticamente = new Date(new Date().getTime()+(37*24*60*60*1000));
        let limiteDeCheckInMinAutomaticamente = new Date();

        this.camposParaPreenchimentoAutomaticoPesquisa = {
            hotelPreenchidoAutomaticamente: {
                cidadeId: '6712713',
                estadoId: '5906543',
                paisId: '40',
                tipoRegistro: 'Cidades',
                nome: 'Rio De Janeiro'
            },
            hospedesAutomaticamente: [
                {
                    adulto: 2,  
                    adultos: 2,
                    number: 1,
                    crianca: 0,
                    criancas: []
                }
            ],
            dataDeCheckInAutomaticamente,
            dataDeCheckOutAutomaticamente,
            limiteDeCheckInMinAutomaticamente,
            site: true,
            renderizou: false
        }
    }

    filtrosOnClick() {
        this.mostrarFiltros = !this.mostrarFiltros;
    }

    quartosEncontrados(event){
        this.quartos = event.detail.quartos;
    }

    hoteisencontrados(event) {
        const detalhesDoEvento = event.detail;

        this.definirHoteis(detalhesDoEvento.hoteis);
        this.definirAcao(detalhesDoEvento.acao);
        this.definirAmenidadesDosHoteis(detalhesDoEvento.amenidadesDosHoteis);
        this.definirAmenidadesDosQuartos(detalhesDoEvento.amenidadesDosQuartos);
        this.definirInformacoesDePaginacao(detalhesDoEvento.informacoesDePaginacao);
        this.definirNumeroDaPaginaAtual(detalhesDoEvento.numeroDaPagina);

        /* FILTROS */
        this.definirCategoriasSelecionadas(detalhesDoEvento.categoriasSelecionadas);
        this.definirAmenidadesDosHoteisSelecionadas(detalhesDoEvento.amenidadesHotelSelecionadas);
        this.definirAmenidadesDosQuartosSelecionadas(detalhesDoEvento.amenidadesQuartoSelecionadas);
        this.definirRegimesDeAlimentacaoSelecionados(detalhesDoEvento.regimesDeAlimentacaoSelecionados);

        this.hotel = {};
        this.definirTela(TELA_LISTAGEM_DE_HOTEIS);        

        this.template.querySelector('c-listar-hoteis-omnibees').redefinirAcao(this.acao);
    }

    definirHoteis(hoteis) {
        this.hoteis = hoteis;

        if(this.grupoDeFiltrosSelecionados.hoteis.length == 0) {
            this.grupoDeFiltrosSelecionados.hoteis = hoteis;
        }
    }

    hoteisemexibicaoListener(event) {
        this.grupoDeFiltrosSelecionados.hoteis = event.detail;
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
        this.definirTela(TELA_DETALHES_DO_HOTEL);
        this.adicionarCrumb();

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

    handleSectionToggle(event) {
        const openSections = event.detail.openSections;
        if (openSections.length === 0) {
            this.activeSectionsMessage = 'All sections are closed';
        } else {
            this.activeSectionsMessage =
                'Open sections: ' + openSections.join(', ');
        }
    }
}