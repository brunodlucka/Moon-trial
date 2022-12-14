import { api, LightningElement,  } from 'lwc';
import FORM_FACTOR from '@salesforce/client/formFactor';
import { converterParaFormatoBrasileiro } from 'c/utils';


export default class TelaDeListagemDeHoteisOmnibees extends LightningElement {

    @api idDoCaso;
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
    exibirListagem = true;

    _hoteis;
    _camposParaPreenchimentoAutomaticoPesquisa;

    @api
    camposParaPreenchimentoAutomaticoPesquisa;

    @api
    get hoteis() {
        return this._hoteis;
    }

    set hoteis(value) {
        if(this.isMobile) {
            this.exibirListagem = true;
        }
        this._hoteis = value;
    }

    // @api
    // get camposParaPreenchimentoAutomaticoPesquisa() {
    //     console.log('camposParaPreenchimentoAutomaticoPesquisa no telaDeListagem >>> ' + JSON.stringify(this._camposParaPreenchimentoAutomaticoPesquisa));
    //     return this._camposParaPreenchimentoAutomaticoPesquisa;
    // }

    // set camposParaPreenchimentoAutomaticoPesquisa(value) {
    //     this._camposParaPreenchimentoAutomaticoPesquisa = value;
    // }

    get checkin() {
        console.log('número do mês >>>> ' + this.camposParaPreenchimentoAutomaticoPesquisa.dataDeCheckInAutomaticamente.getMonth() + 1)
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

        // if(this.isMobile) {
        //     this.exibirListagem = true;
        // }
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

    exibirListagemClick() {
        this.exibirListagem = !this.exibirListagem;
    }
}