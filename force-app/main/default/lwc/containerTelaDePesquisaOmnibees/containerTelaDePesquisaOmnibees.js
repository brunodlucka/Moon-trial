import { LightningElement, api } from 'lwc';

const TELA_INICIAL = 'TELA_INICIAL';
const TELA_LISTAGEM_DE_HOTEIS = 'TELA_LISTAGEM_DE_HOTEIS';
const TELA_DETALHES_DO_HOTEL = 'TELA_DETALHES_DO_HOTEL';

export default class ContainerTelaDePesquisaOmnibees extends LightningElement {
    tela = null;
    quartos = [];
    hoteis = [];
    hospedes = [];
    hotel = {};
    informacoesAdicionaisDoHotel = {};
    datacheckin;
    datacheckout;
    destino;

    @api
    recordId;

    connectedCallback() {
        console.log('idDoCaso ' + this.recordId);
        this.definirTela(TELA_INICIAL);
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

    hoteisForamEncontrados(event) {
        // Barra o evento disparado no formulário de pesquisa
        // de se propagar para fora do container LWC
        event.stopPropagation();

        this.definirHospedes(event.detail.quartos);
        this.definirHoteis(event.detail.hoteis);
        this.definirTela(TELA_LISTAGEM_DE_HOTEIS);
        this.definirCheckin(event.detail.dataDeCheckIn);
        this.definirCheckout(event.detail.dataDeCheckOut);
        this.definirDestino(event.detail.destino);
    }

    botaoVerQuartosFoiClicado(event) {
        this.definirHotel(event.detail.hotel);
        this.definirInformacoesAdicionaisDoHotel(event.detail.informacoesAdicionaisDoHotel);
        this.definirTela(TELA_DETALHES_DO_HOTEL);
    }

    botaoVerQuartos(event) {
        this.definirQuartos(event.detail.quartos);
        this.definirTela(TELA_DETALHES_DO_HOTEL);
    }

    definirQuartos(quartos) {
        this.quartos = quartos;
    }

    definirHoteis(hoteis) {
        this.hoteis = hoteis;
    }

    definirCheckin(data) {
        this.datacheckin = data;
    }

    definirCheckout(data) {
        this.datacheckout = data;
    }

    definirDestino(destino) {
        this.destino = destino;
    }

    definirHospedes(hospedes) {
        this.hospedes = hospedes;
    }

    definirHotel(hotel) {
        this.hotel = hotel;
    }

    definirInformacoesAdicionaisDoHotel(informacoesAdicionaisDoHotel) {
        this.informacoesAdicionaisDoHotel = informacoesAdicionaisDoHotel;
    }

    definirTela(tela) {
        this.tela = tela;
    }
}