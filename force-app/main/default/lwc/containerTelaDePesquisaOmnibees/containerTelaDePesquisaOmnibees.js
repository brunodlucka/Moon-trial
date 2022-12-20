import { LightningElement, api, track } from 'lwc';

const TELA_INICIAL = 'TELA_INICIAL';
const TELA_LISTAGEM_DE_HOTEIS = 'TELA_LISTAGEM_DE_HOTEIS';
const TELA_DETALHES_DO_HOTEL = 'TELA_DETALHES_DO_HOTEL';
const TELA_RESGATE_DIARIAS =  'TELA_RESGATE_DIARIAS';

export default class ContainerTelaDePesquisaOmnibees extends LightningElement {
    tela = null;
    @track hoteis = [];
    hospedes = [];
    hotel = {};
    informacoesAdicionaisDoHotel = {};
    datacheckin;
    datacheckout;
    destino;
    pontosTotaisQuartosSelecionados;
    quartosEscolhidos;
    
    /*Campos da busca de hoteis/cidades */
    camposParaPreenchimentoAutomaticoPesquisa;

    informacoesDePaginacao;
    numeroDaPagina;
    // ação pode ser 'scroll', para buscar páginas seguintes na pesquisa de hotéis ou 'iniciar', para realizar uma nova busca a partir da primeira pagina
    acao;
    amenidadesDosHoteis;
    amenidadesDosQuartos;

    @api
    recordId;

    connectedCallback() {
        this.definirTela(TELA_INICIAL);
        this.camposParaPreenchimentoAutomaticoPesquisa = new CamposParaPreenchimentoAutomaticoPesquisa(null);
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

    hoteisForamEncontrados(event) {
        // Barra o evento disparado no formulário de pesquisa
        // de se propagar para fora do container LWC
        event.stopPropagation();

        this.definirCheckin(event.detail.dataDeCheckIn);
        this.definirCheckout(event.detail.dataDeCheckOut);
        this.definirDestino(event.detail.destino);

        this.definirHospedes(event.detail.quartos);
        this.definirHoteis(event.detail.hoteis);

        this.definirInformacoesDePaginacao(event.detail.informacoesDePaginacao);
        this.definirNumeroDaPaginaAtual(event.detail.numeroDaPagina);

        this.definirAcao(event.detail.acao);
        this.definirAmenidadesDosHoteis(event.detail.amenidadesDosHoteis);
        this.definirAmenidadesDosQuartos(event.detail.amenidadesDosQuartos);

        this.definirTela(TELA_LISTAGEM_DE_HOTEIS);
    }

    botaoVerQuartosFoiClicado(event) {
        this.definirHotel(event.detail.hotel);
        this.definirInformacoesAdicionaisDoHotel(event.detail.informacoesAdicionaisDoHotel);
        this.definirTela(TELA_DETALHES_DO_HOTEL);
    }

    botaoConfirmarQuartosFoiClicado(event){
        this.definirPontosTotaisDosQuartosSelecionados(event.detail.pontosTotaisQuartosSelecionados);
        this.definirquartosEscolhidos(event.detail.quartosEscolhidos);
        this.definirTela(TELA_RESGATE_DIARIAS);
    }

    definirPontosTotaisDosQuartosSelecionados(pontosTotaisQuartosSelecionados){
        this.pontosTotaisQuartosSelecionados = pontosTotaisQuartosSelecionados;
    }
    
    definirquartosEscolhidos(quartosEscolhidos) {
        this.quartosEscolhidos = quartosEscolhidos;
    }

    definirCheckin(data) {
        this.datacheckin = data;
        this.camposParaPreenchimentoAutomaticoPesquisa.dataDeEntrada = data;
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

    definirTela(tela) {
        this.tela = tela;
    }
}

class CamposParaPreenchimentoAutomaticoPesquisa {
    constructor(hotelPreenchidoAutomaticamente, dataDeCheckInAutomaticamente, dataDeCheckOutAutomaticamente, hospedesAutomaticamente){
        this.hotelPreenchidoAutomaticamente = hotelPreenchidoAutomaticamente;
        this.dataDeCheckInAutomaticamente = dataDeCheckInAutomaticamente;
        this.dataDeCheckOutAutomaticamente = dataDeCheckOutAutomaticamente;
        this.hospedesAutomaticamente = hospedesAutomaticamente;
    }

    set destino(destino) {
        this.hotelPreenchidoAutomaticamente = destino;
    }

    set dataDeEntrada(dataDeEntrada) {
        this.dataDeCheckInAutomaticamente = dataDeEntrada;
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
                criancaAux.numero = index;
                criancaAux.idade = crianca.idade;
                reservaAux.criancas.push(criancaAux);
            });

            hospedesAux.push(reservaAux);
        });

        this.hospedesAutomaticamente = hospedesAux;
    }

}