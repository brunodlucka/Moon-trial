import { api, LightningElement,  } from 'lwc';
import FORM_FACTOR from '@salesforce/client/formFactor';

export default class TelaDeListagemDeHoteisOmnibees extends LightningElement {

    @api hoteis;
    @api idDoCaso;
    @api camposParaPreenchimentoAutomaticoPesquisa;
    @api mostrarFiltros = false;

    @api informacoesDePaginacao;
    @api numeroDaPagina;
    @api acao;
    @api amenidadesDosHoteis;
    @api amenidadesDosQuartos;

    carregandoQuartos
    quartos = [];
    hotel = {};
    informacoesAdicionaisDoHotel = {};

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

        this.template.querySelector('c-listar-hoteis-omnibees').redefinirAcao(this.acao);

        this.lancareventosparacontainner(event.detail);
    }

    eventoDeUltimaPaginaHandler(event) {
        const ultimaPagina = event.detail.ultimaPagina;

        if(ultimaPagina) {
            this.template.querySelector('c-listar-hoteis-omnibees').efetuarOperacoesDeUltimaPagina();
        }
    }

    lancareventosparacontainner(detail) {
        this.dispatchEvent(new CustomEvent('hoteisencontrados', {
            bubbles: true,
            composed: true,
            detail: detail
            },
        ));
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
            bubbles: true,
            composed: true,
            detail: {
                hotel, 
                informacoesAdicionaisDoHotel,
            },
        }));
    }

    limparFiltros() {
        this.template.querySelector('c-filtro-listagem-de-hoteis').limpar();
    }
}