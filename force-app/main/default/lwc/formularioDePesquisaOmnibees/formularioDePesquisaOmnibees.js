import { LightningElement, api, wire } from 'lwc';
import { toastErro, toastAviso } from 'c/showToast';

import obterDisponibilidadeDeHoteis from '@salesforce/apex/ObterDispHoteisOmnibeesController.executar';

import { subscribe, unsubscribe, MessageContext } from 'lightning/messageService';
import scrollInfinitoMC from '@salesforce/messageChannel/ScrollInfinitoMessageChannel__c';
import filtrosHoteisMC from '@salesforce/messageChannel/FiltrosHoteisMessageChannel__c';


// const CONTRATO_INATIVO_OU_CANCELADO = 'Não foi possível dar andamento em sua consulta, pois o seu contrato se encontra Inativo ou Cancelado.'

const INICIAR = 'iniciar';
const SCROLL = 'scroll';


export default class FormularioDePesquisaOmnibees extends LightningElement {
    mensagemDeDestinoObrigatorio = 'Por favor, selecione o destino.';
    mensagemDeDataDeCheckInObrigatoria = 'Por favor, selecione a data de check-in.';
    mensagemDeDataDeCheckOutObrigatoria = 'Por favor, selecione a data de check-out.';
    mensagemDeErroAoCarregarHoteis = 'Desculpe, ocorreu um erro ao carregar os hotéis.';
    mensagemDeErroDeIdadeDaCriancaObrigatoria = 'Por favor, indique a idade das crianças.';
    @api estruturaVertical = false;
    @api recordId;
    @api camposParaPreenchimentoAutomaticoPesquisa;

    dataDeCheckIn;
    dataDeCheckOut;
    destino;
    quartos;

    carregandoHoteis = false;

    // codigoDaCidadeAuxiliar = null;

    // respostaDisponibilidade = {};
    hoteis = [];

    @api numeroDaPagina;
    @api informacoesDePaginacao;
    primeiraConsulta = true;
    // quantidadeTotalDePaginas;
    // identificadorDaResposta;

    inscricaoScrollInfinito = null;
    inscricaoFiltrosHoteis = null;

    acao;
    // ação pode ser 'scroll', para buscar páginas seguintes na pesquisa de hotéis ou 'iniciar', para realizar uma nova busca a partir da primeira pagina
    amenidadesDosHoteis;
    amenidadesDosQuartos;
    amenidadesDosHoteisSelecionadas;
    amenidadesDosQuartosSelecionadas;
    regimesDeAlimentacaoSelecionados;

    @wire(MessageContext)
    messageContext;


    connectedCallback() {
        this.camposAutomatico();
        this.inscreverNoCanalDeMensagemDoScrollInifito();
        this.inscreverNoCanalDeMensagemDeFiltros();
        //console.log('Informações de paginação foram preenchidas no connectedCallback do formulario >>>> ' + JSON.stringify(this.informacoesDePaginacao));
        //console.log('Número da pagina foi preenchido no connectedCallback da formulario >>>> ' + this.numeroDaPagina);
    }

    // disconnectedCallback() {
    //     //console.log('Chamou o disconnectedCallback do componente formularioDePesquisaOmnibees');
    //     this.desinscreverNoCanalDeMensagemDoScrollInifito();
    // }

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

    destinoEvent(event) {
        this.destino = event.detail.inputDestino;
        //console.log('Evento Destino' +JSON.stringify(this.destino));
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
    }

    quartosEvent(event) {
        this.quartos = event.detail.listaQuartos.map(quarto => ({
            adultos: quarto.adulto,
            criancas: quarto.criancas.map(crianca => ({
                idade: crianca.idade
            }))
        }));
    }

    validarFormulario() {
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
        for(let hospede of this.quartos){
            for(let crianca of hospede.criancas) {
                if(!crianca.idade) {
                    this.exibirMensagemDeIdadeDaCriancaObrigatoria();

                    return false;
                }
            }
        }

        return true;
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

    exibirMensagemDeErroAoCarregarHoteis() {
        toastErro(this.mensagemDeErroAoCarregarHoteis, this);
    }

    exibirMensagemDeIdadeDaCriancaObrigatoria(){
        toastAviso(this.mensagemDeErroDeIdadeDaCriancaObrigatoria, this);
    }

    obterClassificacaoMinimaHotel(hoteis){
        hoteis.forEach(hotel => {
            const min = Math.min(...hotel.valoresTaxaDiaria);
            const index = hotel.valoresTaxaDiaria.indexOf(min);
            hotel.classificacaoMinima = hotel.classificacao[index];
            hotel.ordemDeClassificacao = this.atribuirOrdemDeClassificacaoDoHotel(hotel.classificacaoMinima);
            console.log('ordem de classificação >>>>> ' + hotel.ordemDeClassificacao);
        });
    }

    atribuirOrdemDeClassificacaoDoHotel(classificacaoMinima){
        /* const plano = {
            1: 'Básico Duplo',
            2: 'Básico Triplo',
            3: 'Completo Duplo',
            4: 'Completo Triplo',
            5: 'Ideal Duplo',
            6: 'Ideal Triplo',
            7: 'Exclusivo Duplo',
            8: 'Exclusivo Triplo',
            9: 'Requinte Duplo',
            10: 'Requinte Triplo',
            11: 'Plus Duplo',
            12: 'Plus Triplo',
            13: 'Black Duplo',
            14: 'Black Triplo',
            15: 'Flex'
        }

        return plano[classificacaoMinima]; */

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
            //console.log("entrou no IF222 " +JSON.stringify(this.camposParaPreenchimentoAutomaticoPesquisa));

            this.destino = this.camposParaPreenchimentoAutomaticoPesquisa.hotelPreenchidoAutomaticamente;
            this.dataDeCheckIn = this.camposParaPreenchimentoAutomaticoPesquisa.dataDeCheckInAutomaticamente;
            this.dataDeCheckOut = this.camposParaPreenchimentoAutomaticoPesquisa.dataDeCheckOutAutomaticamente;
            this.quartos = this.camposParaPreenchimentoAutomaticoPesquisa.hospedesAutomaticamente;
        }
    }

    botaoPesquisarFoiClicado() {
        //console.log('Clicou no botão pesquisar');
        if(this.validarFormulario()) {
            this.definirHoteis(null);
            this.definirInformacoesDePaginacao(null);
            // this.definirIdentificadorDaResposta(null);
            this.definirPaginaAtual(1);
            // this.inscreverNoCanalDeMensagemDoScrollInifito();
            this.definirAcao(INICIAR);
            this.obterDisponibilidadeDeHoteis(true);
        }
    }

    async obterDisponibilidadeDeHoteis(carregarSpinner) {
        //console.log('Chamou o método assíncrono obterDisponibilidadeDeHoteis')
        try {
            this.carregandoHoteis = carregarSpinner;

            if(this.ultrapassouAUltimaPagina()) {
                //console.log('Entrou no if da ultima página');
                this.efetuarOperacoesDeUltimaPagina();
                return;
            }

            //console.log('Numero da página atual >>>> ' + this.numeroDaPagina);

            let identificadorDaRespostaAux = !this.informacoesDePaginacao ? null : this.informacoesDePaginacao.identificadorDaResposta;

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
            //console.log('GABRIEL >>>> result >>>> ' + JSON.stringify(result));
            if(result.erro) {
                toastErro(result.erro, this);
                this.carregandoHoteis = false;
                return;
            }

            // if(!this.quantidadeTotalDePaginas) {
                //     this.definirQuantidadeTotalDePaginas(informacoesDePaginacao.quantidadeTotalDePaginas);
                // }

            //console.log('Já existe as informações de paginação? ' + JSON.stringify(this.informacoesDePaginacao));

            // refatorar isso
            // if(result.hoteis.length == 0) {
            //     //console.log('Entrou no if de hoteis vazios');
            //     if(!this.informacoesDePaginacao) {
            //         this.definirInformacoesDePaginacao(result.informacoesDePaginacao);
            //     }
            //     this.incrementarPagina();
            //     await this.obterDisponibilidadeDeHoteis(true);
            // }
            // else {
                // this.definirRespostaDaDisponibilidadeDeHoteis(result);
                this.definirHoteis(result.hoteis);
                if(!this.informacoesDePaginacao) {
                    this.definirInformacoesDePaginacao(result.informacoesDePaginacao);
                    //console.log('Definiu as informações de paginação? ' + JSON.stringify(this.informacoesDePaginacao));
                    // this.primeiraConsulta = false;
                }

                this.definirAmenidadesDosHoteis(result.amenidadesDosHoteis);
                this.definirAmenidadesDosQuartos(result.amenidadesDosQuartos);

                this.lancarEventoDeHoteisEncontrados();
            // }

        } catch (error) {
            console.error(error);
            this.exibirMensagemDeErroAoCarregarHoteis();
        }

        this.carregandoHoteis = false;
    }

    lancarEventoDeHoteisEncontrados() {
        //console.log('Entrou no método lancarEventoDeHoteisEncontrados');
        // //console.log('GABRIEL >>>> this.respostaDisponibilidade no método lancarEventoDeHoteisEncontrados >>>> ' + JSON.stringify(this.respostaDisponibilidade));

        let hoteis = this.hoteis;
        // //console.log('hoteis no método lancarEventoDeHoteisEncontrados >>>> ' + JSON.stringify(hoteis));

        this.obterClassificacaoMinimaHotel(hoteis);
        //console.log('Ainda tem as informações de paginação? ' + JSON.stringify(this.informacoesDePaginacao));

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
                quartos : this.quartos,
                destino : this.destino,
                dataDeCheckIn : this.dataDeCheckIn,
                dataDeCheckOut : this.dataDeCheckOut
            },
        }));
    }

    efetuarOperacoesDeUltimaPagina() {
        // this.desinscreverNoCanalDeMensagemDoScrollInifito();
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

    definirAmenidadesDosQuartosSelecionadas(amenidadesDosQuartosSelecionadas) {
        this.amenidadesDosQuartosSelecionadas = amenidadesDosQuartosSelecionadas;
    }

    definirRegimesDeAlimentacaoSelecionados(regimesDeAlimentacaoSelecionados) {
        this.regimesDeAlimentacaoSelecionados = regimesDeAlimentacaoSelecionados;
    }

    primeiraPagina() {
        return this.numeroDaPagina == 1;
    }

    // definirIdentificadorDaResposta(identificadorDaResposta) {
    //     this.identificadorDaResposta = identificadorDaResposta;
    // }

    // definirQuantidadeTotalDePaginas(quantidadeTotalDePaginas) {
    //     this.quantidadeTotalDePaginas = quantidadeTotalDePaginas;
    // }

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
        if(this.inscricaoScrollInfinito) {
            //console.log('Inscrição já existe? >>>> ' + JSON.stringify(this.inscricaoScrollInfinito));
            return;
        }
        //console.log('Se inscreveu no canal de mensagem');
        //console.log('Informacoes de paginação no método inscreverNoCanalDeMensagemDoScrollInifito >>> ' + JSON.stringify(this.informacoesDePaginacao));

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
        //console.log('Mensagem recebida do canal >>> ' + JSON.stringify(message));
        //console.log('Informacoes de paginação no método estaProximoAoFimDaPaginaEvent >>> ' + JSON.stringify(this.informacoesDePaginacao));

        // this.definirRespostaDaDisponibilidadeDeHoteis(null);

        if(estaProximoAoFimDaPagina) {
            this.incrementarPagina();
            this.definirAcao(SCROLL);
            this.obterDisponibilidadeDeHoteis(false);
        }

        //console.log('Pagina atual no final do método estaProximoAoFimDaPaginaEvent >>> ' + this.numeroDaPagina);
    }

    desinscreverNoCanalDeMensagemDoScrollInifito() {
        unsubscribe(this.inscricaoScrollInfinito);
        this.inscricaoScrollInfinito = null;
    }

    inscreverNoCanalDeMensagemDeFiltros() {
        if(this.inscricaoFiltrosHoteis) {return;}

        console.log('Se inscreveu no canal de mensagem');

        this.inscricaoFiltrosHoteis = subscribe (
            this.messageContext,
            filtrosHoteisMC,
            (message) => {
                this.selecinouFiltrosEvent(message)
            }
        );
    }

    selecinouFiltrosEvent(message) {
        console.log('Mensagem recebida do canal >>> ' + JSON.stringify(message));

        if(message.alterouCategoria) {return;}

        this.definirHoteis(null);
        this.definirInformacoesDePaginacao(null);
        this.definirPaginaAtual(1);
        this.definirAcao(INICIAR);
        this.definirAmenidadesDosHoteisSelecionadas(message.amenidadesHotelSelecionadas);
        this.definirAmenidadesDosQuartosSelecionadas(message.amenidadesQuartoSelecionadas);
        this.definirRegimesDeAlimentacaoSelecionados(message.regimesDeAlimentacaoSelecionados);
        this.obterDisponibilidadeDeHoteis(false);
    }
}