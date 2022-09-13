import { api, LightningElement,  } from 'lwc';

export default class TelaDeListagemDeHoteisOmnibees extends LightningElement {
    @api hoteis;
    @api idDoCaso;
    @api camposParaPreenchimentoAutomaticoPesquisa;

    carregandoQuartos
    quartos = [];
    hotel = {};
    informacoesAdicionaisDoHotel = {};
    filtroCategoriaHotel = [];
    categoriaMaximaSelecionada = [];
    filtroRegimeAlimentacao =[];
    hoteisPesquisa;
    filtros = [];

    quartosEncontrados(event){
        this.quartos = event.detail.quartos;
    }

    filtroCategoriaHotelEvent(event){
        this.filtroCategoriaHotel = event.detail.categoriasSelecionadas;
        this.filtroRegimeAlimentacao = event.detail.regimeAlimentacaoSelecionadas;
        this.filtros = [...this.filtroCategoriaHotel,
                        ...this.filtroRegimeAlimentacao];

        this.template.querySelector('c-listar-hoteis-omnibees').executar(this.filtros);
    }

   
    filtroRegimeAlimentacaolEvent(event){
        this.filtroRegimeAlimentacao = event.detail.regimeAlimentacaoSelecionadas;
        this.filtroCategoriaHotel = event.detail.categoriasSelecionadas;
        this.filtros = [...this.filtroCategoriaHotel,
            ...this.filtroRegimeAlimentacao];

        this.template.querySelector('c-listar-hoteis-omnibees').executar(this.filtros);
    }

    hoteisencontrados(event) {
        this.hoteisPesquisa = event.detail.hoteis;
        this.lancareventosparacontainner(event.detail);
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
        this.filtroCategoriaHotel = [];
        this.filtroRegimeAlimentacao = [];
        this.template.querySelector('c-filtro-listagem-de-hoteis').limpar();
        this.template.querySelector('c-listar-hoteis-omnibees').limpar();
    }
    
    filtrarHoteis() {
        this.filtros = [...this.filtroCategoriaHotel,
                        ...this.filtroRegimeAlimentacao];
        this.template.querySelector('c-listar-hoteis-omnibees').executar(this.filtros);
    }
}