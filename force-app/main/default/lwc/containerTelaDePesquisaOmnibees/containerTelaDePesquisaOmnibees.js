import { LightningElement, api, track, wire } from 'lwc';
import { CurrentPageReference } from 'lightning/navigation';

import { publish, subscribe, unsubscribe, MessageContext } from 'lightning/messageService';
import BUSCA_ALTERNATIVA_CHANNEL from '@salesforce/messageChannel/buscaAlternativaChannel__c';

const TELA_INICIAL = 'TELA_INICIAL';
const TELA_LISTAGEM_DE_HOTEIS = 'TELA_LISTAGEM_DE_HOTEIS';
const TELA_DETALHES_DO_HOTEL = 'TELA_DETALHES_DO_HOTEL';
const TELA_RESGATE_DIARIAS =  'TELA_RESGATE_DIARIAS';
const TELA_INFORMAR_HOSPEDES = 'TELA_INFORMAR_HOSPEDES';
export default class ContainerTelaDePesquisaOmnibees extends LightningElement {
    tela = null;
    hoteis = [];
    hospedes = [];
    hotel = {};
    informacoesAdicionaisDoHotel = {};
    datacheckin;
    datacheckout;
    minDataDeCheckIn;
    maxDataDeCheckIn;
    minDataDeCheckOut;
    maxDataDeCheckOut;
    destino;
    pontosTotaisQuartosSelecionados;
    quartosEscolhidos;
    valorTotalReserva;

    grupoDeFiltrosSelecionados = {};

    currentPageReference = null;
    urlParams = {};

    @wire(CurrentPageReference)
    setCurrentPageReference(pageRef) {
        this.currentPageReference = pageRef;
    }

    /*Campos da busca de hoteis/cidades */
    camposParaPreenchimentoAutomaticoPesquisa;

    informacoesDePaginacao;
    numeroDaPagina;
    // ação pode ser 'scroll', para buscar páginas seguintes na pesquisa de hotéis ou 'iniciar', para realizar uma nova busca a partir da primeira pagina
    acao;
    amenidadesDosHoteis;
    amenidadesDosQuartos;

    @wire(MessageContext)
    messageContext;

    informacoesResgateDiarias = {};

    @api
    recordId;

    buscaAlternativa;

    connectedCallback() {
        this.definirTela(TELA_INICIAL);
        if (!this.subscription) {
            this.subscription = subscribe(
                this.messageContext,
                BUSCA_ALTERNATIVA_CHANNEL,
                (message) => this.handleBuscaAlternativa(message)
            );
        }

        this.camposParaPreenchimentoAutomaticoPesquisa = new CamposParaPreenchimentoAutomaticoPesquisa(null);
        this.grupoDeFiltrosSelecionados.hoteis = [];
    }

    handleBuscaAlternativa(value){
        if(value?.to != 'ContainerTela') return;
        
        const payload = { buscaAlternativa: this.buscaAlternativa, source: 'ContainerTela', to: 'listarHoteisOmnibees' };

        publish(this.messageContext, BUSCA_ALTERNATIVA_CHANNEL, payload);
    }

    handleBotaoVoltar(event){
        event.preventDefault();
        this.navegarPara(this.tela);
    }

    navegarPara(telaAtual) {

        if (this.currentPageReference) {
            this.urlParams = this.currentPageReference.state;
            if(this.urlParams.token != undefined && telaAtual == 'TELA_DETALHES_DO_HOTEL'){
                telaAtual = 'TELA_LISTAGEM_DE_HOTEIS';
            }
        }

        switch (telaAtual) {
            case 'TELA_LISTAGEM_DE_HOTEIS':
                this.definirTela(TELA_INICIAL);
                this.limparGrupoDeFiltros();
                break;
            case 'TELA_DETALHES_DO_HOTEL':
                this.hoteis = this.grupoDeFiltrosSelecionados.hoteis;
                this.definirTela(TELA_LISTAGEM_DE_HOTEIS);
                break;
            case 'TELA_RESGATE_DIARIAS':
                this.definirTela(TELA_DETALHES_DO_HOTEL);
                break;
            case 'TELA_INFORMAR_HOSPEDES':
                this.definirTela(TELA_RESGATE_DIARIAS);
                break;
        }
    }

    limparGrupoDeFiltros() {
        this.grupoDeFiltrosSelecionados.hoteis = [];
        this.grupoDeFiltrosSelecionados.categoriasSelecionadas = null;
        this.grupoDeFiltrosSelecionados.amenidadesHotelSelecionadas = null;
        this.grupoDeFiltrosSelecionados.amenidadesQuartoSelecionadas = null;
        this.grupoDeFiltrosSelecionados.regimesDeAlimentacaoSelecionados = null;
    }

    get exibirBotaoVoltar(){
        return this.tela !== TELA_INICIAL;
    }

    get exibirTelaInicial() {
        return this.tela === TELA_INICIAL;
    }

    get exibirTelaDeListagemDeHoteis() {
        return this.tela === TELA_LISTAGEM_DE_HOTEIS;
    }

    get exibirTelaDeDetalhesDoHotel() {
        return this.tela === TELA_DETALHES_DO_HOTEL;
    }

    get exibirTelaDeResgateDiarias(){
        return this.tela === TELA_RESGATE_DIARIAS;
    }

    get exibirTelaInformarHospedes() {
        return this.tela === TELA_INFORMAR_HOSPEDES;
    }

    hoteisForamEncontrados(event) {
        try {
            // Barra o evento disparado no formulário de pesquisa
            // de se propagar para fora do container LWC
            event.stopPropagation();
            
            const detalhesDoEvento = event.detail;

            this.definirCheckin(detalhesDoEvento.dataDeCheckIn);
            this.definirCheckout(detalhesDoEvento.dataDeCheckOut);
            this.definirLimiteMinCheckin(detalhesDoEvento.minDataDeCheckIn);
            this.definirLimiteMaxCheckin(detalhesDoEvento.maxDataDeCheckIn);
            this.definirLimiteMinCheckout(detalhesDoEvento.minDataDeCheckOut);
            this.definirLimiteMaxCheckout(detalhesDoEvento.maxDataDeCheckOut);
            this.definirDestino(detalhesDoEvento.destino);

            this.definirHospedes(detalhesDoEvento.quartos);
            this.definirHoteis(detalhesDoEvento.hoteis);

            this.definirInformacoesDePaginacao(detalhesDoEvento.informacoesDePaginacao);
            this.definirNumeroDaPaginaAtual(detalhesDoEvento.numeroDaPagina);

            this.definirAcao(detalhesDoEvento.acao);
            this.definirAmenidadesDosHoteis(detalhesDoEvento.amenidadesDosHoteis);
            this.definirAmenidadesDosQuartos(detalhesDoEvento.amenidadesDosQuartos);
            this.definirCategoriasSelecionadas(detalhesDoEvento.categoriasSelecionadas);
            this.definirAmenidadesDosHoteisSelecionadas(detalhesDoEvento.amenidadesHotelSelecionadas);
            this.definirAmenidadesDosQuartosSelecionadas(detalhesDoEvento.amenidadesQuartoSelecionadas);
            this.definirRegimesDeAlimentacaoSelecionados(detalhesDoEvento.regimesDeAlimentacaoSelecionados);

            this.definirTela(TELA_LISTAGEM_DE_HOTEIS);

            this.definirBuscaAlternativa(detalhesDoEvento.buscaAlternativa);
        }catch(error){
            console.error(error);
        }
    }

    definirBuscaAlternativa(buscaAlternativa) {

        this.buscaAlternativa = buscaAlternativa;

    }

    botaoVerQuartosFoiClicado(event) {
        this.definirHotel(event.detail.hotel);
        this.definirInformacoesAdicionaisDoHotel(event.detail.informacoesAdicionaisDoHotel);
        this.definirTela(TELA_DETALHES_DO_HOTEL);
    }

    botaoConfirmarQuartosFoiClicado(event){
        this.definirValorTotalDaReserva(event.detail.valorTotalReserva);
        this.definirquartosEscolhidos(event.detail.quartosEscolhidos);
        this.definirTela(TELA_RESGATE_DIARIAS);
    }

    botaoInformarHospedesFoiClicado(event){
        this.definirAssinaturasAtivas(event.detail.assinaturasAtivas);
        this.definirQtdDiarias(event.detail.qtdDiarias);
        this.definirQtdAssinaturas(event.detail.qtdAssinaturas);
        this.definirquartosEscolhidos(event.detail.quartosEscolhidos);
        this.definirCheckInFormatado(event.detail.checkinFormatado);
        this.definirCheckOutFormatado(event.detail.checkoutFormatado);
        this.definirQtdAdulto(event.detail.qtdAdulto);
        this.definirQtdCrianca(event.detail.qtdCrianca);
        this.definirQtdQuartos(event.detail.qtdQuartos);
        this.definirHorarioEntrada(event.detail.horarioEntrada);
        this.definirHorarioSaida(event.detail.horarioSaida);
        this.definirQtdParcelasComplemento(event.detail.qtdParcelasComplemento);
        this.definirValorTotalComplemento(event.detail.valorTotalComplemento);
        this.definirDataProximoVencimento(event.detail.dtProximoVencimento);
        this.definirTela(TELA_INFORMAR_HOSPEDES);
    }

    botaoVoltarParaTelaDeResgateDiariasFoiClicado() {
        this.definirTela(TELA_RESGATE_DIARIAS);
    }

    definirAssinaturasAtivas(assinaturas) {
        this.informacoesResgateDiarias.assinaturasAtivas = assinaturas;
    }

    definirQtdDiarias(qtd) {
        this.informacoesResgateDiarias.qtdDiarias = qtd;
    }

    definirQtdAssinaturas(qtd) {
        this.informacoesResgateDiarias.qtdAssinaturas = qtd;
    }

    definirCheckInFormatado(data) {
        this.informacoesResgateDiarias.checkinFormatado = data;
    }

    definirCheckOutFormatado(data) {
        this.informacoesResgateDiarias.checkoutFormatado = data;
    }

    definirQtdAdulto(qtd) {
        this.informacoesResgateDiarias.qtdAdulto = qtd;
    }

    definirQtdCrianca(qtd) {
        this.informacoesResgateDiarias.qtdCrianca = qtd;
    }

    definirQtdQuartos(qtd) {
        this.informacoesResgateDiarias.qtdQuartos = qtd;
    }

    definirHorarioEntrada(hora) {
        this.informacoesResgateDiarias.horarioEntrada = hora;
    }

    definirHorarioSaida(hora) {
        this.informacoesResgateDiarias.horarioSaida = hora;
    }

    definirQtdParcelasComplemento(qtd) {
        this.informacoesResgateDiarias.qtdParcelasComplemento = qtd;
    }

    definirValorTotalComplemento(valor) {
        this.informacoesResgateDiarias.valorTotalComplemento = valor;
    }

    definirDataProximoVencimento(data) {
        this.informacoesResgateDiarias.dtProximoVencimento = data;
    }

    definirValorTotalDaReserva(valorTotalReserva){
        this.valorTotalReserva = valorTotalReserva;
    }
    
    definirquartosEscolhidos(quartosEscolhidos) {
        this.quartosEscolhidos = quartosEscolhidos;
    }

    definirCheckin(data) {
        this.datacheckin = data;
        this.camposParaPreenchimentoAutomaticoPesquisa.dataDeEntrada = data;
    }

    definirLimiteMinCheckin(data) {
        this.minDataDeCheckIn = data;
        this.camposParaPreenchimentoAutomaticoPesquisa.limiteDeCheckInMinAutomaticamente = data;
    }

    definirLimiteMaxCheckin(data) {
        this.maxDataDeCheckIn = data;
        this.camposParaPreenchimentoAutomaticoPesquisa.limiteDeCheckInMaxAutomaticamente = data;
    }

    definirLimiteMinCheckout(data) {
        this.minDataDeCheckOut = data;
        this.camposParaPreenchimentoAutomaticoPesquisa.limiteDeCheckOutMinAutomaticamente = data;
    }

    definirLimiteMaxCheckout(data) {
        this.maxDataDeCheckOut = data;
        this.camposParaPreenchimentoAutomaticoPesquisa.limiteDeCheckOutMaxAutomaticamente = data;
    }

    definirCheckout(data) {
        this.datacheckout = data;
        this.camposParaPreenchimentoAutomaticoPesquisa.dataDeSaida = data;
    }

    definirDestino(destino) {
        this.destino = destino;
        this.camposParaPreenchimentoAutomaticoPesquisa.destino = destino;
    }

    definirHospedes(hospedes) {
        this.hospedes = hospedes;
        this.camposParaPreenchimentoAutomaticoPesquisa.hospedes = hospedes;
    }

    definirHotel(hotel) {
        this.hotel = hotel;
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

    definirInformacoesAdicionaisDoHotel(informacoesAdicionaisDoHotel) {
        this.informacoesAdicionaisDoHotel = informacoesAdicionaisDoHotel;
    }

    definirInformacoesDePaginacao(informacoesDePaginacao) {
        this.informacoesDePaginacao = informacoesDePaginacao;
    }

    definirNumeroDaPaginaAtual(numeroDaPagina) {
        this.numeroDaPagina = numeroDaPagina;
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
}

class CamposParaPreenchimentoAutomaticoPesquisa {
    constructor(hotelPreenchidoAutomaticamente, dataDeCheckInAutomaticamente, dataDeCheckOutAutomaticamente, hospedesAutomaticamente,
        limiteDeCheckInMinAutomaticamente, limiteDeCheckInMaxAutomaticamente, limiteDeCheckOutMinAutomaticamente, limiteDeCheckOutMaxAutomaticamente){
        this.hotelPreenchidoAutomaticamente = hotelPreenchidoAutomaticamente;
        this.dataDeCheckInAutomaticamente = dataDeCheckInAutomaticamente;
        this.dataDeCheckOutAutomaticamente = dataDeCheckOutAutomaticamente;
        this.hospedesAutomaticamente = hospedesAutomaticamente;
        this.limiteDeCheckInMinAutomaticamente = limiteDeCheckInMinAutomaticamente;
        this.limiteDeCheckInMaxAutomaticamente = limiteDeCheckInMaxAutomaticamente;
        this.limiteDeCheckOutMinAutomaticamente = limiteDeCheckOutMinAutomaticamente;
        this.limiteDeCheckOutMaxAutomaticamente= limiteDeCheckOutMaxAutomaticamente;
    }

    set destino(destino) {
        this.hotelPreenchidoAutomaticamente = destino;
    }

    set dataDeEntrada(dataDeEntrada) {
        this.dataDeCheckInAutomaticamente = dataDeEntrada;
    }

    set limiteMinCheckin(data) {
        this.limiteDeCheckInMinAutomaticamente = data;
    }

    set limiteMaxCheckin(data) {
        this.limiteDeCheckInMaxAutomaticamente = data;
    }

    set limiteMinCheckout(data) {
        this.limiteDeCheckOutMinAutomaticamente = data;
    }

    set limiteMaxCheckout(data) {
        this.limiteDeCheckOutMaxAutomaticamente = data;
    }

    set dataDeSaida(dataDeSaida) {
        this.dataDeCheckOutAutomaticamente = dataDeSaida;
    }

    set hospedes(hospedes) {
        
        let hospedesAux = [];

        if(!hospedes) {
            this.hospedesAutomaticamente = hospedesAux;
            return;
        }

        hospedes.forEach((reserva, index) => {
            let reservaAux = {
                adulto: reserva.adultos,
                adultos: reserva.adultos,
                number: index + 1,
                crianca: reserva.criancas.length,
                criancas: []
            };
            
            reserva.criancas.forEach((crianca, index) => {
                let criancaAux = {};
                criancaAux.numero = crianca.numero;
                criancaAux.idade = crianca.idade;
                reservaAux.criancas.push(criancaAux);
            });

            hospedesAux.push(reservaAux);
        });

        this.hospedesAutomaticamente = hospedesAux;
    }

}