import { LightningElement, api, track, wire } from 'lwc';
import {toastErro} from 'c/showToast';
import obterDescricaoDeHoteis from '@salesforce/apex/ObterDescricaoHotelOmnibeesController.executar';
import isCommunity from '@salesforce/apex/ObterDescricaoHotelOmnibeesController.isCommunity';
import FORM_FACTOR from '@salesforce/client/formFactor';

import { publish, MessageContext, subscribe, unsubscribe } from 'lightning/messageService';
import scrollInfinitoMC from '@salesforce/messageChannel/ScrollInfinitoMessageChannel__c';
import filtrosHoteisMC from '@salesforce/messageChannel/FiltrosHoteisMessageChannel__c';

import msgAguardeCarregarQuartos from '@salesforce/label/c.msgAguardeCarregarQuartos';
import msgAguardeAplicarFiltros from '@salesforce/label/c.msgAguardeAplicarFiltros';

import iconeCamaVerde from '@salesforce/resourceUrl/IconeCamaVerde';
import iconeCamaLaranja from '@salesforce/resourceUrl/IconeCamaLaranja';

import { CurrentPageReference } from 'lightning/navigation';

import { loadStyle } from 'lightning/platformResourceLoader';
import FontFacePoppins from '@salesforce/resourceUrl/FontFacePoppins';

const SCROLL = 'scroll';

export default class ListarHoteisOmnibees extends LightningElement {
    hoteisAExibir; //irá incrementar os hoteis que chegam do componente pai

    acessoComunidade;

    @api acao;
    @api grupoDeFiltrosSelecionados;
    informacoesPagina;
    quartos = [];
    mensagemDeErroQuartos = 'Desculpe, ocorreu um erro ao carregar os quartos.';
    mensagemDeErroSemHorario = 'Não foi possível seguir com o processo de marcação pois o hotel não possui horário de check-in.';
    loadSpinner = false;
    aguardandoResposta = false;
    msgSpinner;

    @track filtroCategoria = [];
    @track quantidadeDeHoteisEncontrados;
    @track exibirQuantidadeTotalDeHoteis = true;

    @wire(MessageContext)
    messageContext;

    inscricaoFiltrosHoteis = null;

    @api carrinho = false;

    currentPageReference = null;
    identificadorCarrinho = null;
    urlParams = {};

    @wire(CurrentPageReference)
    setCurrentPageReference(pageRef) {
        this.currentPageReference = pageRef;
    }

    @api 
    get informacoesDePaginacao() {
        return this.informacoesPagina;
    }

    set informacoesDePaginacao(value) {
        this.informacoesPagina = value;
    }

    async connectedCallback(){
        this.acessoComunidade = await isCommunity();

         loadStyle(this, FontFacePoppins + '/fonts.css')
            .then(() => {
                console.log('Fontes carregadas com sucesso');
            })
            .catch(error => {
                console.error('Erro ao carregar fontes:', error);
            });

        this.inscreverNoCanalDeMensagemDeFiltros();
        this.redefinirQuantidadeDeHoteis(this.informacoesDePaginacao.quantidadeTotalDeEstadiaEmQuartos);
        this.adicionarEventoDeScroll();
        if(this.grupoDeFiltrosSelecionados && this.grupoDeFiltrosSelecionados.categoriasSelecionadas && this.grupoDeFiltrosSelecionados.categoriasSelecionadas.length > 0) {
            this.filtroCategoria = this.grupoDeFiltrosSelecionados.categoriasSelecionadas;
            this.exibirQuantidadeTotalDeHoteis = false;
        }

        if (this.currentPageReference) {
            this.urlParams = this.currentPageReference.state;
            this.identificadorCarrinho = this.urlParams.token;
            if(this.identificadorCarrinho != undefined){
                this.verquartos();
            }
        }
    }

    disconnectedCallback() {
        this.desinscreverNoCanalDeMensagemDeFiltros();
    }

    renderedCallback() {
        let quantidade;
        if(this.contemFiltrosDeCategoria(this.filtroCategoria)) {
            // quantidade = 0
            return;
        }
        
        quantidade = this.informacoesDePaginacao.quantidadeTotalDeEstadiaEmQuartos
        this.redefinirQuantidadeDeHoteis(quantidade);
    }

    @api
    get hoteis() {
        let arrayHoteis = this.hoteisAExibir.map((hotel) => {
            let iconeCama;
            let textoQuartos;
            let styleTextoQuartos;

            if (hotel.totalQuartosDisponiveis == 1) {
                iconeCama = iconeCamaLaranja;
                textoQuartos = 'Último quarto disponível';
                styleTextoQuartos = 'color: #D97616';
            } else if (hotel.totalQuartosDisponiveis > 1 && hotel.totalQuartosDisponiveis <= 5) {
                iconeCama = iconeCamaVerde;
                textoQuartos = `Últimos ${hotel.totalQuartosDisponiveis} quartos disponíveis`;
                styleTextoQuartos = 'color: #007048';
            } else if (hotel.totalQuartosDisponiveis >= 6 && hotel.totalQuartosDisponiveis <= 30) {
                iconeCama = iconeCamaVerde;
                textoQuartos = `${hotel.totalQuartosDisponiveis} quartos disponíveis`;
                styleTextoQuartos = 'color: #007048';
            } else  {
                iconeCama = iconeCamaVerde;
                textoQuartos = 'Muitos quartos disponíveis';
                styleTextoQuartos = 'color: #007048';
            }


            // rating
            let star1 = 1 <= hotel.rating ? 'slds-icon_container null slds-icon__svg--default icone-star' : 'slds-icon_container null slds-icon__svg--default icone-nostar';
            let star2 = 2 <= hotel.rating ? 'slds-icon_container null slds-icon__svg--default icone-star' : 'slds-icon_container null slds-icon__svg--default icone-nostar';
            let star3 = 3 <= hotel.rating ? 'slds-icon_container null slds-icon__svg--default icone-star' : 'slds-icon_container null slds-icon__svg--default icone-nostar';
            let star4 = 4 <= hotel.rating ? 'slds-icon_container null slds-icon__svg--default icone-star' : 'slds-icon_container null slds-icon__svg--default icone-nostar';
            let star5 = 5 <= hotel.rating ? 'slds-icon_container null slds-icon__svg--default icone-star' : 'slds-icon_container null slds-icon__svg--default icone-nostar';
            

            return {
                ...hotel,
                iconeCama,
                textoQuartos,
                styleTextoQuartos,
                star1,
                star2,
                star3,
                star4,
                star5
            }
        });

        return arrayHoteis;
    }

    set hoteis(value) {
        this.exibirQuantidadeTotalDeHoteis = true;

        let hoteisFiltrados = value;
        if(this.contemFiltrosDeCategoria(this.filtroCategoria)) {
            this.exibirQuantidadeTotalDeHoteis = false;
            hoteisFiltrados = this.filtrarHotelPorCategoria(value);

            if(hoteisFiltrados.length === 0) {
                this.removerEventoDeScroll();
                this.removerLoader();
            }
        }

        let copiaHoteis = [];

        if(this.acao == SCROLL) {
            copiaHoteis = [
                ... this.hoteisAExibir,
                ... hoteisFiltrados
            ];
        }
        else {
            copiaHoteis = this.executarOperacoesDaPrimeiraPagina(hoteisFiltrados);
        }

        const setHoteis = new Set(copiaHoteis);

        this.definirAguardoDeResposta(false);

        this.loadSpinner = false;
        this.definirHoteisAExibir(Array.from(setHoteis));        

        if(this.hoteisAExibir.length === 0) {
            this.redefinirQuantidadeDeHoteis(0);
            this.exibirQuantidadeTotalDeHoteis = true;
        }
    }

    executarOperacoesDaPrimeiraPagina(hoteisFiltrados) {
        let copiaHoteis = hoteisFiltrados;
        this.adicionarEventoDeScroll();
        this.rolarTela();
        return copiaHoteis;
    }

    @api redefinirAcao(acao) {
        this.acao = acao;
    }

    @api efetuarOperacoesDeUltimaPagina() {
        this.removerEventoDeScroll();
        this.removerLoader();
    }

    definirHoteisAExibir(hoteis) {
        this.hoteisAExibir = hoteis;
        this.lancarTotalHoteisParaContainer(hoteis);
    }

    lancarTotalHoteisParaContainer(hoteis) {
        this.dispatchEvent(new CustomEvent('hoteisemexibicao', {
            bubbles: true,
            composed: true,
            detail: hoteis
            },
        ));
    }

    definirAguardoDeResposta(aguardandoResposta) {
        this.aguardandoResposta = aguardandoResposta;
    }

    definirMensagemDoSpinner(msgSpinner) {
        this.msgSpinner = msgSpinner;
    }

    redefinirQuantidadeDeHoteis(quantidadeTotalDeEstadiaEmQuartos) {
        this.setLabelQuantidadeDeHoteisEncontrados(quantidadeTotalDeEstadiaEmQuartos);
    }

    verquartos(){
        if(this.hoteis.length > 0){
            this.definirMensagemDoSpinner(msgAguardeCarregarQuartos);
            this.loadSpinner = true;
            let hotelIndex = 0;
            let hotel = this.hoteis[hotelIndex];
            this.obterDescricaoDeHoteis(hotel);
        }  
    }

    get temHoteis() {
        return this.hoteis.length > 0;
    }

    get somenteUmHotel() {
        return this.hoteis.length == 1;
    }

    get isMobile() {
        return FORM_FACTOR === 'Small';
    }

    /* resize da imagem do hotel quando for desktop/tablet */
    get resizeImagemHotel() {
        return FORM_FACTOR != 'Small' ? 'border-radius: 15px; width: 267px; height: 181px;' : 'border-radius: 15px;';
    }

    rolarTela() {
        if (this.isMobile) {
            this.rolarParaAPrimeiraDiv();
        }
        else {
            this.rolarParaOTopoDaPagina();
        }
    }

    rolarParaOTopoDaPagina() {
        window.scrollTo({top: 0, behavior: 'smooth'});
    }

    rolarParaAPrimeiraDiv() {
        const elemento = this.template.querySelector('[data-id="quantidadeTotalDeHoteis"]');
        if(elemento) {
            elemento.scrollIntoView({block: "start", behavior: "smooth"});
        }
    }

    filtrarHotelPorCategoria(hoteisFiltradosAux){
        hoteisFiltradosAux = hoteisFiltradosAux.filter( hotel => {
            if(hotel.ordemDeClassificacao <= this.filtroCategoria[0].ordemDeClassificacao){
                return hotel;
            }
        });
        return hoteisFiltradosAux;
    }

    setLabelQuantidadeDeHoteisEncontrados(totalHoteisEncontrados) {
        if(totalHoteisEncontrados > 1) {
            this.quantidadeDeHoteisEncontrados = totalHoteisEncontrados + ' hotéis encontrados.';
        }
        else if(totalHoteisEncontrados == 1) {
            this.quantidadeDeHoteisEncontrados = totalHoteisEncontrados + ' hotel encontrado.';
        }
        else{
            this.quantidadeDeHoteisEncontrados = 'Ops... por enquanto não temos nenhum hotel nestas datas. Que tal tentar uma nova busca para uma data diferente?';
        }
    }

    handleClick(event) {
        this.definirMensagemDoSpinner(msgAguardeCarregarQuartos);
        this.loadSpinner = true;
        let hotelIndex = event.target.dataset.indiceDoHotel;
        let hotel = this.hoteis[hotelIndex];
        this.obterDescricaoDeHoteis(hotel);
    }

    async obterDescricaoDeHoteis(hotel) {
        const hotelCode = hotel.hotelCode;

        try {
            const informacoesAdicionaisDoHotel = await obterDescricaoDeHoteis({
                requisicao: {
                    codigoDoHotel: hotelCode,
                }
            });
            if(this.hotelSemHorarioCheckInOut(informacoesAdicionaisDoHotel)) {
                toastErro(this.mensagemDeErroSemHorario, this);
            }

            this.quartos = informacoesAdicionaisDoHotel.quartos;
            this.lancarEventoDeDetalhesDoHotel(hotel, informacoesAdicionaisDoHotel);
            this.loadSpinner = false;

        } catch (error) {
            console.error(error);
            this.exibirMensagemDeErroAoCarregarQuartos();
        }
    }

    hotelSemHorarioCheckInOut(informacoesAdicionaisDoHotel) {
        return Object.keys(informacoesAdicionaisDoHotel.horario).length != 2;
    }

    lancarEventoDeDetalhesDoHotel(hotel, informacoesAdicionaisDoHotel) {
        this.dispatchEvent(new CustomEvent('detalhesdohotel', {
            detail: {
                hotel, 
                informacoesAdicionaisDoHotel,
            },
        }));
    }

    exibirMensagemDeErroAoCarregarQuartos() {
        toastErro(this.mensagemDeErroQuartos, this);
    }

    adicionarEventoDeScroll() {
        window.addEventListener(SCROLL, this.funcaoScroll);
    }

    removerEventoDeScroll() {
        window.removeEventListener(SCROLL, this.funcaoScroll);
    }

    funcaoScroll = () => {
        if(this.atendeuRequisitosParaPublicarNoCanalDeMensagem()) {
            this.definirAguardoDeResposta(true);
            this.exibirLoader();
            this.publicarNoCanalDeMensagem();
        }
    }

    atendeuRequisitosParaPublicarNoCanalDeMensagem() {
        return this.atingiuOElementoDeFimDePagina(this.obterLoader()) && !this.aguardandoResposta;
    }

    atingiuOElementoDeFimDePagina(elemento) {
        const rect = elemento.getBoundingClientRect();

        const estaVisivel = rect.top >= 0 &&
        rect.left >= 0 &&
        rect.bottom <= (window.innerHeight || document.documentElement.clientHeight) &&
        rect.right <= (window.innerWidth || document.documentElement.clientWidth);

        return estaVisivel;
    }

    obterLoader() {
        return this.template.querySelector('.loader');
    }

    exibirLoader() {
        this.obterLoader().classList.add('show');
    }

    removerLoader() {
        setTimeout(() => {
            this.obterLoader().classList.remove('show');
        },
        1000)
    }

    publicarNoCanalDeMensagem() {
        const payload = { estaProximoAoFimDaPagina : true };
        publish(this.messageContext, scrollInfinitoMC, payload);
    }

    inscreverNoCanalDeMensagemDeFiltros() {
        if(this.inscricaoFiltrosHoteis) {return;}

        this.inscricaoFiltrosHoteis = subscribe (
            this.messageContext,
            filtrosHoteisMC,
            (message) => {  
                this.selecinouFiltrosEvent(message)
            }
        );
    }

    selecinouFiltrosEvent(message) {
        if(this.contemFiltrosDeCategoria(message.categoriasSelecionadas)) {
            this.filtroCategoria = message.categoriasSelecionadas;
        }
        else {
            this.filtroCategoria = [];
        }

        if(message.carregarSpinner) {
            this.definirMensagemDoSpinner(msgAguardeAplicarFiltros);
            this.loadSpinner = true;
        }
    }

    contemFiltrosDeCategoria(categoriasSelecionadas) {
        return categoriasSelecionadas.length > 0;
    }

    desinscreverNoCanalDeMensagemDeFiltros() {
        unsubscribe(this.inscricaoFiltrosHoteis);
        this.inscricaoFiltrosHoteis = null;
    }
}