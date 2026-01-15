import { LightningElement, api, wire } from 'lwc';
import { toastErro, toastAviso } from 'c/showToast';
import { obterDataHojeYYYYMMDD, obterDataAmanhaYYYYMMDD } from 'c/dateUtils';

import obterDisponibilidadeDeHoteis from '@salesforce/apex/ObterDispHoteisOmnibeesController.executar';
import obterDadosConsulta from '@salesforce/apex/CarrinhoDeReservaDadosUseCase.obterDadosDeConsulta';
import obterDatasAlternativas from '@salesforce/apex/DatasAlternativasHelper.obterDatasAlternativas';

import { publish, subscribe, unsubscribe, MessageContext } from 'lightning/messageService';
import scrollInfinitoMC from '@salesforce/messageChannel/ScrollInfinitoMessageChannel__c';
import filtrosHoteisMC from '@salesforce/messageChannel/FiltrosHoteisMessageChannel__c';
import BUSCA_ALTERNATIVA_CHANNEL from '@salesforce/messageChannel/buscaAlternativaChannel__c';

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
    mensagemDeCarregamento = 'Aguarde, carregando hotéis...';
    mensagemDeErroDeQuantidadeDeHospedesObrigatoria = msgInformeQtdHospedesFiltroPesquisaOmnibees;
    @api estruturaVertical = false;
    @api recordId;
    @api camposParaPreenchimentoAutomaticoPesquisa;
    mostrarEstrutura = true;

    dataDeCheckIn;
    dataDeCheckOut;
    minDataDeCheckIn;
    maxDataDeCheckIn;
    minDataDeCheckOut;
    maxDataDeCheckOut;
    destino;
    quartos;

    buscaAlternativa;
    dataDeCheckInAlternativoUm;
    dataDeCheckOutAlternativoUm;
    dataDeCheckInAlternativoDois;
    dataDeCheckOutAlternativoDois;

    carregandoHoteis = false;

    hoteis = [];
    hoteisBuscaAlternativaUm = [];
    hoteisBuscaAlternativaDois = [];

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

    amenidadesDosHoteisBuscaAlternativaUm;
    amenidadesDosQuartosBuscaAlternativaUm;
    categoriasSelecionadasBuscaAlternativaUm;
    amenidadesDosHoteisSelecionadasBuscaAlternativaUm;
    amenidadesDosQuartosSelecionadasBuscaAlternativaUm;
    regimesDeAlimentacaoSelecionadosBuscaAlternativaUm;

    amenidadesDosHoteisBuscaAlternativaDois;
    amenidadesDosQuartosBuscaAlternativaDois;
    categoriasSelecionadasBuscaAlternativaDois;
    amenidadesDosHoteisSelecionadasBuscaAlternativaDois;
    amenidadesDosQuartosSelecionadasBuscaAlternativaDois;
    regimesDeAlimentacaoSelecionadosBuscaAlternativaDois;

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
    exibirTelaDeDetalhesDoHotel = false;
    hotelToSet;
    informacoesAdicionaisDoHotelToSet;

    @api carrinho = false;

    @wire(CurrentPageReference)
    setCurrentPageReference(pageRef) {
        this.currentPageReference = pageRef;
    }

    connectedCallback() {
        this.camposAutomatico();
        this.inscreverNoCanalDeMensagemDoScrollInifito();
        this.inscreverNoCanalDeMensagemDeFiltros();

        if (!this.subscription) {
            this.subscription = subscribe(
                this.messageContext,
                BUSCA_ALTERNATIVA_CHANNEL,
                (message) => this.handleBuscaAlternativa(message)
            );
        }

        if (this.camposParaPreenchimentoAutomaticoPesquisa && 
            this.camposParaPreenchimentoAutomaticoPesquisa.site && 
            !this.camposParaPreenchimentoAutomaticoPesquisa.renderizou) {
                this.botaoPesquisarFoiClicado();
        }
        if(this.carrinho){
            this.mostrarEstrutura = false;
            this.handleCarrinho();
        }
    }

    handleBuscaAlternativa(message){

        if(message?.to != 'FormularioDePesquisa') return;

        if(message && message.buscaAlternativa && message.buscaAlternativa.checkIn && message.buscaAlternativa.checkOut){

            this.camposParaPreenchimentoAutomaticoPesquisa.dataDeCheckInAutomaticamente = message.buscaAlternativa.checkIn;
            this.camposParaPreenchimentoAutomaticoPesquisa.dataDeCheckOutAutomaticamente = message.buscaAlternativa.checkOut;

            this.realizarBuscaAlternativa(message.buscaAlternativa);
        }
    }

    async realizarBuscaAlternativa(periodoAlternativo){

        this.carregandoHoteis = true;

        let codigoDoHotel = this.siteCodigoDoHotel ? this.siteCodigoDoHotel : this.codigoDoHotel;
        let identificadorDaRespostaAux = !this.informacoesDePaginacao ? null : this.informacoesDePaginacao.identificadorDaResposta;

        try {
            if(codigoDoHotel){
                this.mensagemDeCarregamento = 'Buscando data alternativa selecionada...'

                if(periodoAlternativo?.checkIn && periodoAlternativo?.checkOut){

                    var resultAlternativo;

                    resultAlternativo  = await obterDisponibilidadeDeHoteis({
                        requisicao: {
                            codigoDaCidade: this.codigoDaCidade,
                            codigoDoHotel: codigoDoHotel,
                            dataDeCheckIn: periodoAlternativo.checkIn,
                            dataDeCheckOut: periodoAlternativo.checkOut,
                            quartos: this.quartos,
                            numeroDaPagina: this.numeroDaPagina,
                            identificadorDaResposta: identificadorDaRespostaAux,
                            amenidadesDosHoteis: this.amenidadesDosHoteisSelecionadas,
                            amenidadesDosQuartos: this.amenidadesDosQuartosSelecionadas,
                            regimesDeAlimentacao: this.regimesDeAlimentacaoSelecionados
                        },
                        idCaso : this.recordId
                    });

                    this.definirHoteis(resultAlternativo.hoteis);

                    if(!this.informacoesDePaginacao) {
                        this.definirInformacoesDePaginacao(resultAlternativo.informacoesDePaginacao);
                    }

                    this.definirAmenidadesDosHoteis(resultAlternativo.amenidadesDosHoteis);
                    this.definirAmenidadesDosQuartos(resultAlternativo.amenidadesDosQuartos);

                    const payload = { limparBuscaAlternativa: true, source: 'formularioDePesquisaOmnibees', to: 'listarHoteisOmnibees' };
                    publish(this.messageContext, BUSCA_ALTERNATIVA_CHANNEL, payload);

                    this.lancarEventoDeHoteisEncontrados();

                }
            }
        } catch (error) {
            console.error(error);
            this.exibirMensagemDeErroAoCarregarHoteis();
        }finally{
            this.carregandoHoteis = false;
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


    handleCarrinho(){
        this.mensagemDeCarregamento = 'Aguarde, carregando carrinho e disponibilidade...';

        if (this.currentPageReference) {
            this.urlParams = this.currentPageReference.state;
            this.tokenSite = this.urlParams.token;
        }

        if(this.tokenSite != undefined){

            obterDadosConsulta({ token: this.tokenSite })
            .then(result => {
                this.siteCodigoDoHotel = result.codigoHotel;
                this.dataDeCheckIn = result.checkIn;
                this.dataDeCheckOut = result.checkOut;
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

    calendarioEvent(event) {
        this.dataDeCheckIn = event.detail.inputEntrada;
        this.dataDeCheckOut = event.detail.inputSaida;
        this.minDataDeCheckIn = event.detail.minchekin;
        this.maxDataDeCheckIn = event.detail.maxcheckin;
        this.minDataDeCheckOut = event.detail.mincheckout;
        this.maxDataDeCheckOut = event.detail.maxcheckout;
    }

    quartosEvent(event) {
        this.quartos = event.detail.listaQuartos.map((quarto, index) => ({
            adultos: quarto.adulto,
            criancas: quarto.criancas.map(crianca => ({
                idade: crianca.idade,
                numero: crianca.numero
            })),
            rph: index
        }));
    }

    validarFormulario() {

        if(this.tokenSite != undefined) return true;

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
        if(classificacaoMinima == 'Tranquilidade Duplo'){
            return 1;
        }
        else if(classificacaoMinima == 'Tranquilidade Família'){
            return 2;
        }
        else if(classificacaoMinima == 'Conforto Duplo'){
            return 3;
        }
        else if(classificacaoMinima == 'Conforto Família'){
            return 4;
        }
        else if(classificacaoMinima.toLowerCase().includes('premium')){
            return 5;
        }
        else if(classificacaoMinima.toLowerCase().includes('black')){
            return 6;
        }
        else if(classificacaoMinima == 'Flex'){
            return 7;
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
        } else {
            this.dataDeCheckIn = obterDataHojeYYYYMMDD();
            this.dataDeCheckOut = obterDataAmanhaYYYYMMDD();
        }
    }

    botaoPesquisarFoiClicado() {

        console.log('<<<<< botaoPesquisarFoiClicado >>>>>');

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
        console.log('<<<<< obterDisponibilidadeDeHoteis >>>>>');

        try {

            this.dataDeCheckInAlternativoUm = null;
            this.dataDeCheckOutAlternativoUm = null;
            this.dataDeCheckInAlternativoDois = null;
            this.dataDeCheckOutAlternativoDois = null;

            if(this.ultrapassouAUltimaPagina()) {
                this.efetuarOperacoesDeUltimaPagina();
                return;
            }

            let identificadorDaRespostaAux = !this.informacoesDePaginacao ? null : this.informacoesDePaginacao.identificadorDaResposta;
            let codigoDoHotel = this.siteCodigoDoHotel ? this.siteCodigoDoHotel : this.codigoDoHotel;

            var result;

            if(this.tokenSite != undefined){
                result  = await obterDisponibilidadeDeHoteis({
                    requisicao: {
                        codigoDaCidade: null,
                        codigoDoHotel: codigoDoHotel,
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
            }else{
                result  = await obterDisponibilidadeDeHoteis({
                    requisicao: {
                        codigoDaCidade: this.codigoDaCidade,
                        codigoDoHotel: codigoDoHotel,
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
            
            if(result.erro) {
                toastErro(result.erro, this);
                this.carregandoHoteis = false;
                return;
            }

            console.log('[formularioDePesquisaOmnibees] result.hoteis --> ' + result.hoteis);
            console.log('[listarHoteisOmnibees] result.hoteis[0] --> ' + result.hoteis[0]);
            console.log('[listarHoteisOmnibees] result.hoteis[0].hotelBloqueado --> ' + result.hoteis[0].hotelBloqueado);
            
            if(this.destino.tipoRegistro === 'Hoteis' && !this.tokenSite &&
                ((result.hoteis.length === 1 && result.hoteis[0].hotelBloqueado) || (result.hoteis.length === 0))){

                this.mensagemDeCarregamento = 'Buscando datas alternativas...'
                
                var datasAlternativas = await obterDatasAlternativas({ dataCheckIn: this.dataDeCheckIn, dataCheckOut: this.dataDeCheckOut });

                obterDatasAlternativas({ dataCheckIn: this.dataDeCheckIn, dataCheckOut: this.dataDeCheckOut })
                .then(result => {
                    datasAlternativas = result;
                })
                .catch(error => {
                    console.error(error);
                });


                if(datasAlternativas){

                    var resultAlternativoUm;
                    var resultAlternativoDois;

                    if(datasAlternativas.dataCheckinAlternativoUm && datasAlternativas.dataCheckOutAlternativoUm){

                        resultAlternativoUm  = await obterDisponibilidadeDeHoteis({
                            requisicao: {
                                codigoDaCidade: this.codigoDaCidade,
                                codigoDoHotel: codigoDoHotel,
                                dataDeCheckIn: datasAlternativas.dataCheckinAlternativoUm,
                                dataDeCheckOut: datasAlternativas.dataCheckOutAlternativoUm,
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

                    if(datasAlternativas.dataCheckinAlternativoDois && datasAlternativas.dataCheckOutAlternativoDois){

                        resultAlternativoDois  = await obterDisponibilidadeDeHoteis({
                            requisicao: {
                                codigoDaCidade: this.codigoDaCidade,
                                codigoDoHotel: codigoDoHotel,
                                dataDeCheckIn: datasAlternativas.dataCheckinAlternativoDois,
                                dataDeCheckOut: datasAlternativas.dataCheckOutAlternativoDois,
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

                    this.buscaAlternativa = true;

                    if(resultAlternativoUm && !resultAlternativoUm.erro && resultAlternativoUm.hoteis.length > 0 && !resultAlternativoUm.hoteis[0].hotelBloqueado){
                        result = resultAlternativoUm;
                        this.dataDeCheckInAlternativoUm = datasAlternativas.dataCheckinAlternativoUm;
                        this.dataDeCheckOutAlternativoUm = datasAlternativas.dataCheckOutAlternativoUm;
                    }
                    if(resultAlternativoDois && !resultAlternativoDois.erro && resultAlternativoDois.hoteis.length > 0 && !resultAlternativoDois.hoteis[0].hotelBloqueado){
                        result = resultAlternativoDois;
                        this.dataDeCheckInAlternativoDois = datasAlternativas.dataCheckinAlternativoDois;
                        this.dataDeCheckOutAlternativoDois = datasAlternativas.dataCheckOutAlternativoDois;
                    }

                    const payload = { buscaAlternativa: {dataDeCheckInAlternativoUm : this.dataDeCheckInAlternativoUm,
                                                        dataDeCheckOutAlternativoUm : this.dataDeCheckOutAlternativoUm,
                                                        dataDeCheckInAlternativoDois : this.dataDeCheckInAlternativoDois,
                                                        dataDeCheckOutAlternativoDois : this.dataDeCheckOutAlternativoDois}, source: 'formularioDePesquisaOmnibees', to: 'listarHoteisOmnibees' };
                    publish(this.messageContext, BUSCA_ALTERNATIVA_CHANNEL, payload);

                }
            }else{
                const payload = { limparBuscaAlternativa: true, source: 'formularioDePesquisaOmnibees', to: 'listarHoteisOmnibees' };
                publish(this.messageContext, BUSCA_ALTERNATIVA_CHANNEL, payload);
            }

            this.definirHoteis(result.hoteis);

            if(!this.informacoesDePaginacao) {
                this.definirInformacoesDePaginacao(result.informacoesDePaginacao);
            }

            this.definirAmenidadesDosHoteis(result.amenidadesDosHoteis);
            this.definirAmenidadesDosQuartos(result.amenidadesDosQuartos);
            this.lancarEventoDeHoteisEncontrados();

            if(this.tokenSite != undefined){
                this.dispatchEvent(new CustomEvent('verquartos', {
                    detail: {},
                }));
            }
            

        } catch (error) {
            console.error(error);
            this.exibirMensagemDeErroAoCarregarHoteis();

        } finally {
            this.carregandoHoteis = false;
            this.mensagemDeCarregamento = 'Aguarde, carregando hotéis...';
        }
    }

    lancarEventoDeHoteisEncontrados() {

        let hoteis = this.hoteis;

        this.obterClassificacaoMinimaHotel(hoteis);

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
                maxDataDeCheckOut : this.maxDataDeCheckOut,
                carrinho : this.carrinho,
                buscaAlternativa : {dataDeCheckInAlternativoUm : this.dataDeCheckInAlternativoUm,
                                    dataDeCheckOutAlternativoUm : this.dataDeCheckOutAlternativoUm,
                                    dataDeCheckInAlternativoDois : this.dataDeCheckInAlternativoDois,
                                    dataDeCheckOutAlternativoDois : this.dataDeCheckOutAlternativoDois}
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
        this.hoteis = hoteis;
    }

    definirHoteisBuscaAlternativaUm(hoteis) {
        this.hoteisBuscaAlternativaUm = hoteis;
    }

    definirHoteisBuscaAlternativaDois(hoteis) {
        this.hoteisBuscaAlternativaDois = hoteis;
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

    definirAmenidadesDosHoteisBuscaAlternativaUm(amenidadesDosHoteis) {
        this.amenidadesDosHoteisBuscaAlternativaUm = amenidadesDosHoteis;
    }

    definirAmenidadesDosHoteisBuscaAlternativaDois(amenidadesDosHoteis) {
        this.amenidadesDosHoteisBuscaAlternativaDois = amenidadesDosHoteis;
    }

    definirAmenidadesDosQuartos(amenidadesDosQuartos) {
        this.amenidadesDosQuartos = amenidadesDosQuartos;
    }

    definirAmenidadesDosQuartosBuscaAlternativaUm(amenidadesDosQuartos) {
        this.amenidadesDosQuartosBuscaAlternativaUm = amenidadesDosQuartos;
    }

    definirAmenidadesDosQuartosBuscaAlternativaDois(amenidadesDosQuartos) {
        this.amenidadesDosQuartosBuscaAlternativaDois = amenidadesDosQuartos;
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