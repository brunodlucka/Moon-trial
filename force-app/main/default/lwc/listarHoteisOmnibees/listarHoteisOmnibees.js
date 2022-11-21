import { LightningElement, api, track, wire } from 'lwc';
import {toastErro} from 'c/showToast';
import obterDescricaoDeHoteis from '@salesforce/apex/ObterDescricaoHotelOmnibeesController.executar';
import FORM_FACTOR from '@salesforce/client/formFactor';

import { publish, MessageContext, subscribe, unsubscribe } from 'lightning/messageService';
import scrollInfinitoMC from '@salesforce/messageChannel/ScrollInfinitoMessageChannel__c';
import filtrosHoteisMC from '@salesforce/messageChannel/FiltrosHoteisMessageChannel__c';

const SCROLL = 'scroll';

export default class ListarHoteisOmnibees extends LightningElement {
    hoteisAExibir; //irá incrementar os hoteis que chegam do componente pai
    // @api hoteis; teste

    @api acao;
    informacoesPagina;

    quartos = [];
    mensagemDeErroQuartos = 'Desculpe, ocorreu um erro ao carregar os quartos.';
    loadSpinner = false;
    aguardandoResposta = false;
    msgSpinner;

    // @track hoteisFiltrados    = []; //comentado temporariamente, verificar necessidade
    @track filtroCategoria    = [];
    @track filtroAlimentacao  = [];
    @track filtroAmenidadeHotel = [];
    @track filtroAmenidadeQuarto = [];
    @track quantidadeDeHoteisEncontrados;
    @track exibirQuantidadeTotalDeHoteis = true;

    // timeoutId; // utilizada no setTimeout

    @wire(MessageContext)
    messageContext;

    inscricaoFiltrosHoteis = null;

    @api 
    get informacoesDePaginacao() {
        return this.informacoesPagina;
    }

    set informacoesDePaginacao(value) {
        this.informacoesPagina = value;
    }

    connectedCallback(){
        // this.definirHoteisTotais(this.hoteis);
        // this.definirHoteisFiltrados(this.hoteisTotais);
        // this.redefinirQuantidadeDeHoteis();
        this.inscreverNoCanalDeMensagemDeFiltros();
        // console.log('Informações de paginação chegando no connectedCallback do listarHoteis >>> ' + JSON.stringify(this.informacoesDePaginacao));
        this.redefinirQuantidadeDeHoteis(this.informacoesDePaginacao.quantidadeTotalDeEstadiaEmQuartos);
        this.adicionarEventoDeScroll();
    }

    renderedCallback() {
        let quantidade;
        if(this.contemFiltrosDeCategoria(this.filtroCategoria)) {
            quantidade = 0
        }
        else {
            quantidade = this.informacoesDePaginacao.quantidadeTotalDeEstadiaEmQuartos
        }
        this.redefinirQuantidadeDeHoteis(quantidade);
    }

    @api
    get hoteis() {
        console.log('Entrou no getter');
        return this.hoteisAExibir;
    }

    set hoteis(value) {
        // console.log('Entrou no setter >>> ' + JSON.stringify(value));
        console.log('Existe a acao no setter >>> ' + this.acao);

        this.exibirQuantidadeTotalDeHoteis = true;

        let copiaHoteis = [];
        if(this.acao == SCROLL) {
            // this.incrementarHoteisTotais(value);
            copiaHoteis = [
                ... this.hoteisAExibir,
                ... value
            ];
        }
        else {
            copiaHoteis = value;
            // this.redefinirQuantidadeDeHoteis(this.informacoesDePaginacao.quantidadeTotalDeEstadiaEmQuartos);
            this.adicionarEventoDeScroll();
            if (this.isMobile) {
                this.rolarParaAPrimeiraDiv();
            }
            else {
                this.rolarParaOTopoDaPagina();
            }
        }

        if(this.contemFiltrosDeCategoria(this.filtroCategoria)) {
            copiaHoteis = this.filtrarHotelPorCategoria(copiaHoteis);
            console.log('copiahoteis aqui >>> ' + JSON.stringify(copiaHoteis));
            console.log('tamanho copiahoteis aqui >>> ' + copiaHoteis.length);

            if(copiaHoteis.length == 0) {
                this.removerEventoDeScroll();
                this.removerLoader();
                this.redefinirQuantidadeDeHoteis(0);
            }
            else {
                this.exibirQuantidadeTotalDeHoteis = false;
            }
        }

        this.definirAguardoDeResposta(false);

        this.loadSpinner = false;
        this.hoteisAExibir = copiaHoteis;
        // console.log('Todos os hoteis a exibir >>> ' + JSON.stringify(this.hoteisAExibir));
    }

    @api redefinirAcao(acao) {
        this.acao = acao;
    }

    /* @api executar(parametros) {
        this.preparaFiltro(parametros);
        this.filtrarParametros();
    } */

    /* @api recarregar(hoteis) {
        this.limparHoteisDaPesquisaAnterior();
        this.definirHoteisTotais(hoteis);
        this.definirHoteisFiltrados(this.hoteisTotais);
        // this.redefinirQuantidadeDeHoteis(); a quantidade vai ser fixa
        this.adicionarEventoDeScroll();
        this.definirAguardoDeResposta(false);
    } */

    /* @api incrementar(hoteis) {
        this.incrementarHoteisTotais(hoteis);
        this.definirHoteisFiltrados(this.hoteisTotais);
        // this.redefinirQuantidadeDeHoteis(); a quantidade vai ser fixa
        this.definirAguardoDeResposta(false);
        this.removerLoader();
    } */

    @api efetuarOperacoesDeUltimaPagina() {
        this.removerEventoDeScroll();
        this.removerLoader();
    }

   /*  incrementarHoteisTotais(hoteis) {
        this.hoteisTotais = [
            ... this.hoteisTotais,
            ... hoteis
        ];
    } */

    definirHoteisTotais(hoteis) {
        this.hoteisTotais = hoteis;
    }

    definirHoteisFiltrados(hoteis) {
        this.hoteisFiltrados = hoteis;
    }

    definirAguardoDeResposta(aguardandoResposta) {
        this.aguardandoResposta = aguardandoResposta;
    }

    definirMensagemDoSpinner(msgSpinner) {
        this.msgSpinner = msgSpinner;
    }

    // get hoteisAExibir() {
    //     return this.hoteisFiltrados;
    // }

    // não ta sendo utilizado
    // @api pesquisar(parametros) {
    //     this.hoteisFiltrados = parametros;
    //     this.redefinirQuantidadeDeHoteis();
    // }

    // @api limpar() {
    //     this.filtroAlimentacao = [];
    //     this.filtroCategoria = [];
    //     this.hoteisFiltrados = this.hoteis;
    //     this.redefinirQuantidadeDeHoteis();
    // }

    // limparHoteisDaPesquisaAnterior() {
    //     this.hoteisTotais = [];
    //     this.hoteis = [];
    // }

    redefinirQuantidadeDeHoteis(quantidadeTotalDeEstadiaEmQuartos) {
        this.setLabelQuantidadeDeHoteisEncontrados(quantidadeTotalDeEstadiaEmQuartos);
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

    /* preparaFiltro(parametros){

        if(parametros.filter(e => e.objeto === 'categoriaHotel').length > 0) {
            let categoriaHotel = parametros.filter(e => e.objeto === 'categoriaHotel');

            if (categoriaHotel.filter(e => e.value === 'limpar').length > 0) {
                this.filtroCategoria = [];
            }else{
                this.filtroCategoria = categoriaHotel; 
            }
        }

        if(parametros.filter(e => e.objeto === 'regimeAlimentacao').length > 0){
            let regimeAlimentacao = parametros.filter(e => e.objeto === 'regimeAlimentacao');
            if (regimeAlimentacao.filter(e => e.value === 'limpar').length > 0) {
                this.filtroAlimentacao = [];
            }else{
                this.filtroAlimentacao = regimeAlimentacao;
            }
        }

        if(parametros.filter(e => e.objeto === 'amenidadeHotel').length > 0){
            let amenidadeHotel = parametros.filter(e => e.objeto === 'amenidadeHotel');

            if (amenidadeHotel.filter(e => e.value === 'limpar').length > 0) {
                this.filtroAmenidadeHotel = [];
            }else{
                this.filtroAmenidadeHotel = amenidadeHotel;
            }
        }
        if(parametros.filter(e => e.objeto === 'amenidadeQuarto').length > 0) {
            let amenidadeQuarto = parametros.filter(e => e.objeto === 'amenidadeQuarto');

            if (amenidadeQuarto.filter(e => e.value === 'limpar').length > 0) { 
                this.filtroAmenidadeQuarto = [];
            }else{
                this.filtroAmenidadeQuarto = amenidadeQuarto; 
            }
        }
    } */

    /* filtrarParametros(){
        let hoteisFiltradosAux = this.hoteisTotais;
        this.loadSpinner = true;

        hoteisFiltradosAux = this.filtrarHotelPorCategoria(hoteisFiltradosAux);
        hoteisFiltradosAux = this.filtrarHotelPorAlimentacao(hoteisFiltradosAux);
        hoteisFiltradosAux = this.filtrarHotelPorAmenidadeHotel(hoteisFiltradosAux);
        hoteisFiltradosAux = this.filtrarHotelPorAmenidadeQuarto(hoteisFiltradosAux);

        this.hoteisFiltrados = hoteisFiltradosAux;
        this.setLabelQuantidadeDeHoteisEncontrados(this.hoteisFiltrados.length);

        if(this.naoTemFiltroSelecionado()){
            this.hoteisFiltrados = this.hoteis;
        }

        this.loadSpinner = false;
        // if(!this.isMobile) {
        //     this.rolarParaOTopoDaPagina();
        // }
    } */

    rolarParaOTopoDaPagina() {
        window.scrollTo({top: 0, behavior: 'smooth'});
    }

    rolarParaAPrimeiraDiv() {
        const elemento = this.template.querySelector('[data-id="quantidadeTotalDeHoteis"]');
        if(elemento) {
            elemento.scrollIntoView({block: "start", behavior: "smooth"});
        }
    }

    /* filtrarHotelPorAmenidadeHotel(hoteisFiltradosAux) {
        if(this.filtroAmenidadeHotel.length > 0 ) {//possui filtros ativos
            hoteisFiltradosAux = hoteisFiltradosAux.filter( hotel => {
                let contador = 0;

                hotel.amenidadesHotel.forEach( amenidadeHotelDoHotel => {
                    this.filtroAmenidadeHotel.forEach( filtro =>{
                        if(filtro.label == amenidadeHotelDoHotel.HotelAmenity){
                            contador++;
                        }
                    })
                });
                if(contador == this.filtroAmenidadeHotel.length){//Verifica se hotel possui as amenidades selecionadas no filtro
                    return hotel;
                }
            });
        }
        return hoteisFiltradosAux;
    } */

    /* filtrarHotelPorAmenidadeQuarto(hoteisFiltradosAux) {
        if(this.filtroAmenidadeQuarto.length > 0 ) {
            hoteisFiltradosAux = hoteisFiltradosAux.filter( hotel => {
                let contador = 0;

                hotel.amenidadesQuarto.forEach( amenidadeQuartoDoHotel => {
                    this.filtroAmenidadeQuarto.forEach( filtro => {
                        if(filtro.label == amenidadeQuartoDoHotel.RoomAmenity){
                            contador++;
                        }
                    })
                });
                if(contador == this.filtroAmenidadeQuarto.length){//Verifica se hotel possui as amenidades selecionadas no filtro
                    return hotel;
                }
            });
        }
        return hoteisFiltradosAux;
    } */

    /* naoTemFiltroSelecionado() {
        return !this.filtroCategoria && !this.filtroAlimentacao && !this.filtroAmenidadeHotel && !this.filtroAmenidadeQuarto;
    } */

    filtrarHotelPorCategoria(hoteisFiltradosAux){
        // if(this.filtroCategoria.length > 0) {
            hoteisFiltradosAux = hoteisFiltradosAux.filter( hotel => {
                console.log('Ordem de Classificação do hotel ' + hotel.ordemDeClassificacao)
                console.log('this.filtroCategoria[0].ordemClassificação ' + this.filtroCategoria[0].ordemDeClassificacao)
                if(hotel.ordemDeClassificacao <= this.filtroCategoria[0].ordemDeClassificacao){
                    return hotel;
                }
            });
        // }
        return hoteisFiltradosAux;
    }

    filtrarHotelPorAlimentacao(hoteisFiltradosAux) {
        if(this.filtroAlimentacao.length > 0) {
            hoteisFiltradosAux = hoteisFiltradosAux.filter( hotel => {
                let temAlimentacao  = false;
                this.filtroAlimentacao.forEach(alimentacao => {
                    hotel.ratePlans.forEach(plans => {
                        if(plans.regimeAlimentacao == alimentacao.label){
                            temAlimentacao  = true;
                        }
                    })
                });

                if(temAlimentacao){
                    return hotel;
                }
            })
        }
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
            this.quantidadeDeHoteisEncontrados = 'Nenhum hotel foi encontrado.';
        }
    }

    handleClick(event) {
        this.definirMensagemDoSpinner('Aguarde, carregando quartos...')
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

            this.quartos = informacoesAdicionaisDoHotel.quartos;
            this.lancarEventoDeDetalhesDoHotel(hotel, informacoesAdicionaisDoHotel);
            this.loadSpinner = false;

        } catch (error) {
            console.error(error);
            this.exibirMensagemDeErroAoCarregarQuartos();
        }
    }

    lancarEventoDeDetalhesDoHotel(hotel, informacoesAdicionaisDoHotel) {
        this.dispatchEvent(new CustomEvent('detalhesdohotel', {
            bubbles: true,
            composed: true,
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
        console.log('Chamou o método adicionarEventoDeScroll');
        window.addEventListener('scroll', this.funcaoScroll);
    }

    removerEventoDeScroll() {
        window.removeEventListener('scroll', this.funcaoScroll);
        console.log('Chamou removerEventoDeScroll()');
    }

    funcaoScroll = () => {
        // console.log('Chamou a funcaoScroll');

        // const {clientHeight, scrollHeight, scrollTop } = document.documentElement;

        // const estaProximoAoFimDaPagina = scrollTop + clientHeight >= scrollHeight - 10;

        /* se a distancia entre o topo e o topo visível do documento somada a altura entre topo e a parte final visível da página
        * é maior ou igual a altura total desse documento menos 10 pixels, então faltam 10 pixels para a página acabar 
        */

        if(this.atendeuRequisitosParaPublicarNoCanalDeMensagem()) {
            this.definirAguardoDeResposta(true);
            console.log('atendeuRequisitosParaPublicarNoCanalDeMensagem');
            this.exibirLoader();
            this.publicarNoCanalDeMensagem();
        }
    }

    atendeuRequisitosParaPublicarNoCanalDeMensagem() {
        return this.elementoEstaVisivel(this.obterLoader()) && !this.aguardandoResposta;
    }

    elementoEstaVisivel(elemento) {
        const rect = elemento.getBoundingClientRect();

        const estaVisivel = rect.top >= 0 &&
        rect.left >= 0 &&
        rect.bottom <= (window.innerHeight || document.documentElement.clientHeight) &&
        rect.right <= (window.innerWidth || document.documentElement.clientWidth);

        console.log(estaVisivel);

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
        console.log('Publicou no canal');
    }

    inscreverNoCanalDeMensagemDeFiltros() {
        if(this.inscricaoFiltrosHoteis) {return;}

        console.log('Se inscreveu no canal de mensagem para carregar spinner');

        this.inscricaoFiltrosHoteis = subscribe (
            this.messageContext,
            filtrosHoteisMC,
            (message) => {
                this.selecinouFiltrosEvent(message)
            }
        );
    }

    selecinouFiltrosEvent(message) {
        console.log('Mensagem do canal de mensagem para carregar spinner >>>>> ' + JSON.stringify(message));

        if(this.contemFiltrosDeCategoria(message.categoriasSelecionadas)) {
            this.filtroCategoria = message.categoriasSelecionadas;
        }
        else {
            this.filtroCategoria = [];
        }

        if(message.carregarSpinner) {
            this.definirMensagemDoSpinner('Aguarde, aplicando filtros...');
            this.loadSpinner = true;
        }
    }

    contemFiltrosDeCategoria(categoriasSelecionadas) {
        return categoriasSelecionadas.length > 0;
    }
}