import { LightningElement, api, wire } from 'lwc';
import { toastErro, toastAviso } from 'c/showToast';

import obterDisponibilidadeDeHoteis from '@salesforce/apex/ObterDispHoteisOmnibeesController.executar';
import obterDadosConsulta from '@salesforce/apex/CarrinhoDeReservaDadosUseCase.obterDadosDeConsulta';

import { subscribe, unsubscribe, MessageContext } from 'lightning/messageService';
import scrollInfinitoMC from '@salesforce/messageChannel/ScrollInfinitoMessageChannel__c';
import filtrosHoteisMC from '@salesforce/messageChannel/FiltrosHoteisMessageChannel__c';

import msgInformeQtdHospedesFiltroPesquisaOmnibees from '@salesforce/label/c.msgInformeQtdHospedesFiltroPesquisaOmnibees';

import { CurrentPageReference } from 'lightning/navigation';

const INICIAR = 'iniciar';
const SCROLL = 'scroll';

export default class FormularioDePesquisaOmnibees extends LightningElement {
    mensagemDeDestinoObrigatorio = 'Por favor, selecione o destino.';
    mensagemDeDataDeCheckInObrigatoria = 'Por favor, selecione a data de check-in.';
    mensagemDeDataDeCheckOutObrigatoria = 'Por favor, selecione a data de check-out.';
    mensagemDeDataDeCheckInValidoObrigatoria = 'Por favor, selecione valor de check-in válido.';
    mensagemDeDataDeCheckOutValidoObrigatoria = 'Por favor, selecione valor de check-out válido.';
    mensagemDeErroAoCarregarHoteis = 'Desculpe, ocorreu um erro ao carregar os hotéis.';
    mensagemDeErroDeIdadeDaCriancaObrigatoria = 'Por favor, indique a idade das crianças.';
    mensagemDeErroDeQuantidadeDeHospedesObrigatoria = msgInformeQtdHospedesFiltroPesquisaOmnibees;
    @api estruturaVertical = false;
    @api recordId;
    @api camposParaPreenchimentoAutomaticoPesquisa;

    dataDeCheckIn;
    dataDeCheckOut;
    minDataDeCheckIn;
    maxDataDeCheckIn;
    minDataDeCheckOut;
    maxDataDeCheckOut;
    destino;
    quartos;

    carregandoHoteis = false;

    hoteis = [];

    @api numeroDaPagina;
    @api informacoesDePaginacao;

    inscricaoScrollInfinito = null;
    inscricaoFiltrosHoteis = null;

    acao;
    // ação pode ser 'scroll', para buscar páginas seguintes na pesquisa de hotéis ou 'iniciar', para realizar uma nova busca a partir da primeira pagina
    amenidadesDosHoteis;
    amenidadesDosQuartos;
    categoriasSelecionadas;
    amenidadesDosHoteisSelecionadas;
    amenidadesDosQuartosSelecionadas;
    regimesDeAlimentacaoSelecionados;

    @wire(MessageContext)
    messageContext;

    get paginaAbertaPeloSite() {
        return this.camposParaPreenchimentoAutomaticoPesquisa && this.camposParaPreenchimentoAutomaticoPesquisa.site;
    }

    // Armazena a referência da página
    currentPageReference = null;
    tokenSite = null;
    urlParams = {};
    siteCodigoDoHotel;

    @wire(CurrentPageReference)
    setCurrentPageReference(pageRef) {
        this.currentPageReference = pageRef;
    }

    connectedCallback() {

        console.log('<<<<<<< connectedCallback >>>>>>>');

        this.camposAutomatico();
        this.inscreverNoCanalDeMensagemDoScrollInifito();
        this.inscreverNoCanalDeMensagemDeFiltros();

        if (this.camposParaPreenchimentoAutomaticoPesquisa && 
            this.camposParaPreenchimentoAutomaticoPesquisa.site && 
            !this.camposParaPreenchimentoAutomaticoPesquisa.renderizou) {
                this.botaoPesquisarFoiClicado();
        }
    }

    get codigoDaCidade() {
        if (this.destino.tipoRegistro === 'Cidades') {
            return this.destino.cidadeId;
        } else {
            return null;
        }
    }

    get codigoDoHotel() {
        if (this.destino.tipoRegistro === 'Hoteis') {
            return this.destino.hotelId;
        } else {
            return null;
        }
    }

    @api
    set carrinho(value) {
        console.log('carrinho ----> ' + value);
        if(value){
            this.handleCarrinho();
        }
    }

    handleCarrinho(){

        console.log('<<< handleCarrinho >>> ');

        if (this.currentPageReference) {
            this.urlParams = this.currentPageReference.state;
            this.tokenSite = this.urlParams.token;
            console.log('tokenSite:', this.tokenSite);
        }

        if(this.tokenSite != undefined){

            console.log('this.tokenSite --> ' + this.tokenSite);

            obterDadosConsulta({ token: this.tokenSite })
            .then(result => {
                
                console.log('result --> ' + result);

                this.siteCodigoDoHotel = result.codigoHotel;
                this.dataDeCheckIn = this.converterParaData(result.checkIn);
                this.dataDeCheckOut = this.converterParaData(result.checkOut);
                this.quartos = result.quartos;
                this.destino = result.destino;
                this.botaoPesquisarFoiClicado();
                
            })
            .catch(error => {
                console.error('Erro ao obter carrinho: ', error);
            });
        }
    }

    destinoEvent(event) {
        this.destino = event.detail.inputDestino;
    }

    converterParaData(string) {
        if (string == null) {
            return null;
        }

        const [ano, mes, dia] = string.split('-');

        if (ano == null || mes == null || dia == null) {
            return null;
        }

        return new Date(ano, mes - 1, dia);
    }

    calendarioEvent(event) {
        this.dataDeCheckIn = this.converterParaData(event.detail.inputEntrada);
        this.dataDeCheckOut = this.converterParaData(event.detail.inputSaida);
        this.minDataDeCheckIn = this.converterParaData(event.detail.minchekin);
        this.maxDataDeCheckIn = this.converterParaData(event.detail.maxcheckin);
        this.minDataDeCheckOut = this.converterParaData(event.detail.mincheckout);
        this.maxDataDeCheckOut = this.converterParaData(event.detail.maxcheckout);
    }

    quartosEvent(event) {

        console.log('event --> ' + JSON.stringify(event, null, 2));
        console.log('event.detail --> ' + JSON.stringify(event.detail, null, 2));
        console.log('event.detail.listaQuartos --> ' + JSON.stringify(event.detail.listaQuartos, null, 2));

        this.quartos = event.detail.listaQuartos.map(quarto => ({
            adultos: quarto.adulto,
            criancas: quarto.criancas.map(crianca => ({
                idade: crianca.idade,
                numero: crianca.numero
            }))
        }));

        console.log('this.quartos --> ' + JSON.stringify(this.quartos, null, 2));
    }

    validarFormulario() {

        if(this.tokenSite != undefined) return true;

        console.log('this.destino --> ' + JSON.stringify(this.destino, null, 2));

        if (this.destino == null) {
            this.exibirMensagemDeDestinoObrigatorio();
            return false;
        }
        if (this.dataDeCheckIn == null) {
            this.exibirMensagemDeDataDeCheckInObrigatoria();
            return false;
        }
        if (this.dataDeCheckOut == null) {
            this.exibirMensagemDeDataDeCheckOutObrigatoria();
            return false;
        }
        if (this.dataMenorQue(this.dataDeCheckIn, this.minDataDeCheckIn) || this.dataMaiorQue(this.dataDeCheckIn, this.maxDataDeCheckIn)){
            this.exibirMensagemDeDataDeCheckInValidoObrigatoria();
            return false;
        }
        if (this.dataMenorQue(this.dataDeCheckOut, this.minDataDeCheckOut) || this.dataMaiorQue(this.dataDeCheckOut, this.maxDataDeCheckOut)){
            this.exibirMensagemDeDataDeCheckOutValidoObrigatoria();
            return false;
        }
        for(let hospede of this.quartos){
            if (hospede.adultos == 0) {
                this.exibirMensagemDeQuantidadeDeHospedesObrigatoria();
                return false;
            }

            for(let crianca of hospede.criancas) {
                if(!crianca.idade) {
                    this.exibirMensagemDeIdadeDaCriancaObrigatoria();
                    return false;
                }
            }
        }
        return true;
    }

    dataMaiorQue(data1, data2) {
        return data1 > data2;
    }

    dataMenorQue(data1, data2) {
        return data1 < data2;
    }

    exibirMensagemDeDestinoObrigatorio() {
        toastAviso(this.mensagemDeDestinoObrigatorio, this);
    }

    exibirMensagemDeDataDeCheckInObrigatoria() {
        toastAviso(this.mensagemDeDataDeCheckInObrigatoria, this);
    }

    exibirMensagemDeDataDeCheckOutObrigatoria() {
        toastAviso(this.mensagemDeDataDeCheckOutObrigatoria, this);
    }

    exibirMensagemDeDataDeCheckInValidoObrigatoria() {
        toastAviso(this.mensagemDeDataDeCheckInValidoObrigatoria, this);
    }

    exibirMensagemDeDataDeCheckOutValidoObrigatoria() {
        toastAviso(this.mensagemDeDataDeCheckOutValidoObrigatoria, this);
    }

    exibirMensagemDeErroAoCarregarHoteis() {
        toastErro(this.mensagemDeErroAoCarregarHoteis, this);
    }

    exibirMensagemDeIdadeDaCriancaObrigatoria(){
        toastAviso(this.mensagemDeErroDeIdadeDaCriancaObrigatoria, this);
    }

    exibirMensagemDeQuantidadeDeHospedesObrigatoria(){
        toastAviso(this.mensagemDeErroDeQuantidadeDeHospedesObrigatoria, this);
    }

    obterClassificacaoMinimaHotel(hoteis){
        hoteis.forEach(hotel => {
            const min = Math.min(...hotel.valoresTaxaDiaria);
            const index = hotel.valoresTaxaDiaria.indexOf(min);
            hotel.classificacaoMinima = hotel.classificacao[index];
            hotel.ordemDeClassificacao = this.atribuirOrdemDeClassificacaoDoHotel(hotel.classificacaoMinima);
        });
    }

    atribuirOrdemDeClassificacaoDoHotel(classificacaoMinima){
        if(classificacaoMinima == 'Básico Duplo'){
            return 1;
        }
        else if(classificacaoMinima == 'Básico Triplo'){
            return 2;
        }
        else if(classificacaoMinima == 'Completo Duplo'){
            return 3;
        }
        else if(classificacaoMinima == 'Completo Triplo'){
            return 4;
        }
        else if(classificacaoMinima == 'Ideal Duplo'){
            return 5;
        }
        else if(classificacaoMinima == 'Ideal Triplo'){
            return 6;
        }
        else if(classificacaoMinima == 'Exclusivo Duplo'){
            return 7;
        }
        else if(classificacaoMinima == 'Exclusivo Triplo'){
            return 8;
        }
        else if(classificacaoMinima == 'Requinte Duplo'){
            return 9;
        }
        else if(classificacaoMinima == 'Requinte Triplo'){
            return 10;
        }
        else if(classificacaoMinima == 'Plus Duplo'){
            return 11;
        }
        else if(classificacaoMinima == 'Plus Triplo'){
            return 11;
        }
        else if(classificacaoMinima == 'Black Duplo'){
            return 13;
        }
        else if(classificacaoMinima == 'Black Triplo'){
            return 14;
        }
        else if(classificacaoMinima == 'Flex'){
            return 15;
        }
    }

    camposAutomatico() {
        if(this.camposParaPreenchimentoAutomaticoPesquisa){
            this.destino = this.camposParaPreenchimentoAutomaticoPesquisa.hotelPreenchidoAutomaticamente;
            this.dataDeCheckIn = this.camposParaPreenchimentoAutomaticoPesquisa.dataDeCheckInAutomaticamente;
            this.dataDeCheckOut = this.camposParaPreenchimentoAutomaticoPesquisa.dataDeCheckOutAutomaticamente;
            this.minDataDeCheckIn = this.camposParaPreenchimentoAutomaticoPesquisa.limiteDeCheckInMinAutomaticamente;
            this.maxDataDeCheckIn = this.camposParaPreenchimentoAutomaticoPesquisa.limiteDeCheckInMaxAutomaticamente;
            this.minDataDeCheckOut = this.camposParaPreenchimentoAutomaticoPesquisa.limiteDeCheckOutMinAutomaticamente;
            this.maxDataDeCheckOut = this.camposParaPreenchimentoAutomaticoPesquisa.limiteDeCheckOutMaxAutomaticamente;
            this.quartos = this.camposParaPreenchimentoAutomaticoPesquisa.hospedesAutomaticamente;
        }
    }

    botaoPesquisarFoiClicado() {
        console.log(' <<<< botaoPesquisarFoiClicado >>>>');
        if(this.validarFormulario()) {
            this.definirHoteis(null);
            this.definirInformacoesDePaginacao(null);
            this.definirPaginaAtual(1);
            this.definirAcao(INICIAR);
            this.obterDisponibilidadeDeHoteis(true);
        }
    }

    async obterDisponibilidadeDeHoteis(carregarSpinner) {
        this.carregandoHoteis = carregarSpinner;

        console.log(' <<<< obterDisponibilidadeDeHoteis >>>>');

        try {
            if(this.ultrapassouAUltimaPagina()) {
                this.efetuarOperacoesDeUltimaPagina();
                return;
            }

            let identificadorDaRespostaAux = !this.informacoesDePaginacao ? null : this.informacoesDePaginacao.identificadorDaResposta;

            if(this.tokenSite != undefined){
                console.log('<<<obterDisponibilidadeDeHoteis IF>>>');
                var result  = await obterDisponibilidadeDeHoteis({
                    requisicao: {
                        codigoDaCidade: null,
                        codigoDoHotel: this.siteCodigoDoHotel,
                        dataDeCheckIn: this.dataDeCheckIn,
                        dataDeCheckOut: this.dataDeCheckOut,
                        quartos: this.quartos,
                        numeroDaPagina: this.numeroDaPagina,
                        identificadorDaResposta: identificadorDaRespostaAux,
                        amenidadesDosHoteis: this.amenidadesDosHoteisSelecionadas,
                        amenidadesDosQuartos: this.amenidadesDosQuartosSelecionadas,
                        regimesDeAlimentacao: this.regimesDeAlimentacaoSelecionados
                    },
                    idCaso : this.recordId
                });

                console.log('<<<obterDisponibilidadeDeHoteis result>>> ' + result);
            }else{
                var result  = await obterDisponibilidadeDeHoteis({
                    requisicao: {
                        codigoDaCidade: this.codigoDaCidade,
                        codigoDoHotel: this.codigoDoHotel,
                        dataDeCheckIn: this.dataDeCheckIn,
                        dataDeCheckOut: this.dataDeCheckOut,
                        quartos: this.quartos,
                        numeroDaPagina: this.numeroDaPagina,
                        identificadorDaResposta: identificadorDaRespostaAux,
                        amenidadesDosHoteis: this.amenidadesDosHoteisSelecionadas,
                        amenidadesDosQuartos: this.amenidadesDosQuartosSelecionadas,
                        regimesDeAlimentacao: this.regimesDeAlimentacaoSelecionados
                    },
                    idCaso : this.recordId
                });
            }

            console.log('<<<obterDisponibilidadeDeHoteis result>>> ' + JSON.stringify(result, null, 2));
            console.log('<<<obterDisponibilidadeDeHoteis result hoteis>>> ' + JSON.stringify(result.hoteis, null, 2));
            console.log('<<<result.erro>>> ' + result.erro);
            
            if(result.erro) {
                toastErro(result.erro, this);
                this.carregandoHoteis = false;
                return;
            }

            this.definirHoteis(result.hoteis);

            console.log('<<<this.informacoesDePaginacao>>> ' + this.informacoesDePaginacao);

            if(!this.informacoesDePaginacao) {
                console.log('<<<result.informacoesDePaginacao>>> ' + result.informacoesDePaginacao);
                this.definirInformacoesDePaginacao(result.informacoesDePaginacao);
            }
            console.log('DEBUG TESTE 1');
            this.definirAmenidadesDosHoteis(result.amenidadesDosHoteis);
            console.log('DEBUG TESTE 2');
            this.definirAmenidadesDosQuartos(result.amenidadesDosQuartos);
            console.log('DEBUG TESTE 3');

            this.lancarEventoDeHoteisEncontrados();

        } catch (error) {
            console.error(error);
            this.exibirMensagemDeErroAoCarregarHoteis();

        } finally {
            this.carregandoHoteis = false;
        }
    }

    lancarEventoDeHoteisEncontrados() {

        console.log(' <<<<<<<<<<<<< lancarEventoDeHoteisEncontrados >>>>>>>>>>>>>>');

        let hoteis = this.hoteis;

        console.log(' <<<<<<<<<<<<< hoteis >>>>>>>>>>>>>> ' + hoteis);

        this.obterClassificacaoMinimaHotel(hoteis);

        console.log(' <<<<<<<<<<<<< depois obterClassificacaoMinimaHotel >>>>>>>>>>>>>> ');


                console.log(' <<<<<<<<<<<<< 1 >>>>>>>>>>>>>> ' + hoteis);
                console.log(' <<<<<<<<<<<<< 2 >>>>>>>>>>>>>> ' + this.numeroDaPagina);
                console.log(' <<<<<<<<<<<<< 3 >>>>>>>>>>>>>> ' + this.informacoesDePaginacao);
                console.log(' <<<<<<<<<<<<< 4 >>>>>>>>>>>>>> ' + this.acao);
                console.log(' <<<<<<<<<<<<< 5 >>>>>>>>>>>>>> ' + this.amenidadesDosHoteis);
                console.log(' <<<<<<<<<<<<< 6 >>>>>>>>>>>>>> ' + this.amenidadesDosQuartos);
                console.log(' <<<<<<<<<<<<< 7 >>>>>>>>>>>>>> ' + this.categoriasSelecionadas);
                console.log(' <<<<<<<<<<<<< 8 >>>>>>>>>>>>>> ' + this.amenidadesDosHoteisSelecionadas);
                console.log(' <<<<<<<<<<<<< 9 >>>>>>>>>>>>>> ' + this.amenidadesDosQuartosSelecionadas);
                console.log(' <<<<<<<<<<<<< 10 >>>>>>>>>>>>>> ' + this.regimesDeAlimentacaoSelecionados);
                console.log(' <<<<<<<<<<<<< 11 >>>>>>>>>>>>>> ' + this.quartos);
                console.log(' <<<<<<<<<<<<< 12 >>>>>>>>>>>>>> ' + this.destino);
                console.log(' <<<<<<<<<<<<< 13 >>>>>>>>>>>>>> ' + this.dataDeCheckIn);
                console.log(' <<<<<<<<<<<<< 14 >>>>>>>>>>>>>> ' + this.dataDeCheckOut);
                console.log(' <<<<<<<<<<<<< 15 >>>>>>>>>>>>>> ' + this.minDataDeCheckIn);
                console.log(' <<<<<<<<<<<<< 16 >>>>>>>>>>>>>> ' + this.maxDataDeCheckIn);
                console.log(' <<<<<<<<<<<<< 17 >>>>>>>>>>>>>> ' + this.minDataDeCheckOut);
                console.log(' <<<<<<<<<<<<< 18 >>>>>>>>>>>>>> ' + this.maxDataDeCheckOut);

        this.dispatchEvent(new CustomEvent('hoteisencontrados', {
            bubbles: true,
            composed: true,
            detail: {
                hoteis : hoteis,
                numeroDaPagina : this.numeroDaPagina,
                informacoesDePaginacao : this.informacoesDePaginacao,
                acao : this.acao,
                amenidadesDosHoteis : this.amenidadesDosHoteis,
                amenidadesDosQuartos : this.amenidadesDosQuartos,
                categoriasSelecionadas : this.categoriasSelecionadas,
                amenidadesHotelSelecionadas : this.amenidadesDosHoteisSelecionadas,
                amenidadesQuartoSelecionadas : this.amenidadesDosQuartosSelecionadas,
                regimesDeAlimentacaoSelecionados : this.regimesDeAlimentacaoSelecionados,
                quartos : this.quartos,
                destino : this.destino,
                dataDeCheckIn : this.dataDeCheckIn,
                dataDeCheckOut : this.dataDeCheckOut,
                minDataDeCheckIn : this.minDataDeCheckIn,
                maxDataDeCheckIn : this.maxDataDeCheckIn,
                minDataDeCheckOut : this.minDataDeCheckOut,
                maxDataDeCheckOut : this.maxDataDeCheckOut
            },
        }));
    }

    efetuarOperacoesDeUltimaPagina() {
        this.lancarEventoDeUltimaPagina();
    }

    lancarEventoDeUltimaPagina() {
        this.dispatchEvent(new CustomEvent('ultimapagina', {
            bubbles: true,
            composed: true,
            detail: {
               ultimaPagina : true
            },
        }));
    }

    definirHoteis(hoteis) {
        console.log('<<<DEFINIR HOTEIS hoteis >>> ' + JSON.stringify(hoteis, null, 2));
        this.hoteis = hoteis;
    }

    definirPaginaAtual(numeroDaPagina) {
        this.numeroDaPagina = numeroDaPagina;
    }

    definirInformacoesDePaginacao(informacoesDePaginacao) {
        this.informacoesDePaginacao = informacoesDePaginacao;
    }

    definirAcao(acao) {
        this.acao = acao;
    }

    definirAmenidadesDosHoteis(amenidadesDosHoteis) {
        this.amenidadesDosHoteis = amenidadesDosHoteis;
    }

    definirAmenidadesDosQuartos(amenidadesDosQuartos) {
        this.amenidadesDosQuartos = amenidadesDosQuartos;
    }

    definirAmenidadesDosHoteisSelecionadas(amenidadesDosHoteisSelecionadas) {
        this.amenidadesDosHoteisSelecionadas = amenidadesDosHoteisSelecionadas;
    }

    definirCategoriasSelecionadas(categoriasSelecionadas){
        this.categoriasSelecionadas = categoriasSelecionadas;
    }

    definirAmenidadesDosQuartosSelecionadas(amenidadesDosQuartosSelecionadas) {
        this.amenidadesDosQuartosSelecionadas = amenidadesDosQuartosSelecionadas;
    }

    definirRegimesDeAlimentacaoSelecionados(regimesDeAlimentacaoSelecionados) {
        this.regimesDeAlimentacaoSelecionados = regimesDeAlimentacaoSelecionados;
    }

    primeiraPagina() {
        return this.numeroDaPagina == 1;
    }

    ultrapassouAUltimaPagina() {
        if(!this.informacoesDePaginacao) {
            return false;
        }
        return this.numeroDaPagina > this.informacoesDePaginacao.quantidadeTotalDePaginas;
    }

    incrementarPagina() {
        this.numeroDaPagina++;
    }

    inscreverNoCanalDeMensagemDoScrollInifito() {
        if(this.inscricaoScrollInfinito) {return;}

        this.inscricaoScrollInfinito = subscribe (
            this.messageContext,
            scrollInfinitoMC,
            (message) => {
                this.estaProximoAoFimDaPaginaEvent(message)
            }
        );
    }

    estaProximoAoFimDaPaginaEvent(message) {
        const estaProximoAoFimDaPagina = message.estaProximoAoFimDaPagina;

        if(estaProximoAoFimDaPagina) {
            this.incrementarPagina();
            this.definirAcao(SCROLL);
            this.obterDisponibilidadeDeHoteis(false);
        }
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
        if(message.alterouCategoria) {
            this.lancarEventoDeHoteisEncontrados();
            return;
        }

        this.definirHoteis(null);
        this.definirInformacoesDePaginacao(null);
        this.definirPaginaAtual(1);
        this.definirAcao(INICIAR);
        this.definirCategoriasSelecionadas(message.categoriasSelecionadas);
        this.definirAmenidadesDosHoteisSelecionadas(message.amenidadesHotelSelecionadas);
        this.definirAmenidadesDosQuartosSelecionadas(message.amenidadesQuartoSelecionadas);
        this.definirRegimesDeAlimentacaoSelecionados(message.regimesDeAlimentacaoSelecionados);
        this.obterDisponibilidadeDeHoteis(false);
    }
}