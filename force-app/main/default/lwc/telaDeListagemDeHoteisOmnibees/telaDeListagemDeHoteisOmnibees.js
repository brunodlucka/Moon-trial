import { api, LightningElement,  } from 'lwc';
import FORM_FACTOR from '@salesforce/client/formFactor';

export default class TelaDeListagemDeHoteisOmnibees extends LightningElement {

    @api hoteis;
    @api idDoCaso;
    @api camposParaPreenchimentoAutomaticoPesquisa;
    @api mostrarFiltros = false;

    carregandoQuartos
    quartos = [];
    hotel = {};
    informacoesAdicionaisDoHotel = {};
    filtroCategoriaHotel = [];
    categoriaMaximaSelecionada = [];
    filtroRegimeAlimentacao =[];
    // hoteisPesquisa;
    filtros = [];
    filtroAmenidadesHotel =[];//bruno
    filtroAmenidadesQuarto =[];//bruno

    get isMobile() {
        return FORM_FACTOR === 'Small';
    }

    filtosOnClick() {
        console.log('camposParaPreenchimentoAutomaticoPesquisa ' + JSON.stringify(this.camposParaPreenchimentoAutomaticoPesquisa) )
        if(this.mostrarFiltros==false) {
            this.mostrarFiltros = true
        }
        else {
            this.mostrarFiltros = false;
        }
    }

    quartosEncontrados(event){
        this.quartos = event.detail.quartos;
    }

    filtroCategoriaHotelListener(event){
        this.filtroCategoriaHotel = event.detail.categoriasSelecionadas;
        this.filtroRegimeAlimentacao = event.detail.regimeAlimentacaoSelecionadas;
        this.filtroAmenidadesHotel = event.detail.amenidadesHotelSelecionadas;
        this.filtroAmenidadesQuarto = event.detail.amenidadesQuartoSelecionadas;
        this.filtros = [...this.filtroCategoriaHotel,
                        ...this.filtroRegimeAlimentacao,
                        ...this.filtroAmenidadesHotel,
                        ...this.filtroAmenidadesQuarto];
        this.template.querySelector('c-listar-hoteis-omnibees').executar(this.filtros);
        console.log('this.filtros ' + JSON.stringify(this.filtros));
    }

    hoteisencontrados(event) {
        this.hoteis = event.detail.hoteis;
        // console.log('hoteisPesquisa na telaDeListagemDeHoteisOmnibees >>>> ' + JSON.stringify(this.hoteisPesquisa));
        // console.log('hoteis na telaDeListagemDeHoteisOmnibees >>>> ' + JSON.stringify(this.hoteis));

        const acao = event.detail.acao;
        const componenteListarHoteis = this.template.querySelector('c-listar-hoteis-omnibees');

        if(acao == 'iniciar') {
            componenteListarHoteis.recarregar(this.hoteis);
        }
        else if(acao == 'scroll') {
            componenteListarHoteis.incrementar(this.hoteis);
        }

        // this.template.querySelector('c-filtro-listagem-de-hoteis').recarregar(this.hoteis);

        // comentado temporariamente, verificar necessidade
        // this.lancareventosparacontainner(event.detail);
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
        this.filtroCategoriaHotel = [];
        this.filtroRegimeAlimentacao = [];
        this.filtroAmenidadesHotel =[];
        this.filtroAmenidadesQuarto=[];
        this.template.querySelector('c-filtro-listagem-de-hoteis').limpar();
        this.template.querySelector('c-listar-hoteis-omnibees').limpar();
    }

    filtrarHoteis() {
        this.filtros = [...this.filtroCategoriaHotel,
                        ...this.filtroRegimeAlimentacao,
                        ...this.filtroAmenidadesHotel,
                        ...this.filtroAmenidadesQuarto];
        this.template.querySelector('c-listar-hoteis-omnibees').executar(this.filtros);
    }
}