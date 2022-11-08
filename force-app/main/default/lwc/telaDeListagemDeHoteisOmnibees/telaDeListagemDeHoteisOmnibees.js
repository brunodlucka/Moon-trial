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
    @api amenidadesDoHotel;
    @api amenidadesDosQuartos;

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

    connectedCallback() {
        console.log('Informações de paginação foram preenchidas no connectedCallback da telaDeListagemDeHoteisOmnibees >>>> ' + JSON.stringify(this.informacoesDePaginacao));
        console.log('Número da pagina foi preenchido no connectedCallback da telaDeListagemDeHoteisOmnibees >>>> ' + this.numeroDaPagina);
        console.log('Acao foi preenchido no connectedCallback da telaDeListagemDeHoteisOmnibees >>>> ' + this.acao);
        console.log('Amenidades do hotel no connectedCallback da telaDeListagemDeHoteisOmnibees >>>> ' + JSON.stringify(this.amenidadesDoHotel));
        console.log('Amenidades dos quartos no connectedCallback da telaDeListagemDeHoteisOmnibees >>>> ' + JSON.stringify(this.amenidadesDosQuartos));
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

    // comentado temporariamente
  /*   filtroCategoriaHotelListener(event){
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
    } */

    hoteisencontrados(event) {
        this.hoteis = event.detail.hoteis;
        // console.log('hoteisPesquisa na telaDeListagemDeHoteisOmnibees >>>> ' + JSON.stringify(this.hoteisPesquisa));
        // console.log('hoteis na telaDeListagemDeHoteisOmnibees >>>> ' + JSON.stringify(this.hoteis));

        this.acao = event.detail.acao;
        const componenteListarHoteis = this.template.querySelector('c-listar-hoteis-omnibees');
        // const componenteDeFiltros = this.template.querySelector('c-filtro-listagem-de-hoteis');

        console.log('Encontrou o evento no telaDeListagemDeHoteisOmnibees >>>> ' + JSON.stringify(event.detail));

        componenteListarHoteis.redefinirAcao(this.acao);

        // if(acao == 'iniciar') {
        //     console.log('Entrou no if de recarregar');
        //     componenteListarHoteis.recarregar(this.hoteis);
        //     // componenteDeFiltros.recarregar(this.hoteis);
        // }
        // else if(acao == 'scroll') {
        //     console.log('Entrou no if de scroll');
        //     componenteListarHoteis.incrementar(this.hoteis);
        //     // componenteDeFiltros.incrementar(this.hoteis);
        // }

        // comentado temporariamente, verificar necessidade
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

    // está sendo usado??
    // limparFiltros() {
    //     this.filtroCategoriaHotel = [];
    //     this.filtroRegimeAlimentacao = [];
    //     this.filtroAmenidadesHotel =[];
    //     this.filtroAmenidadesQuarto=[];
    //     this.template.querySelector('c-filtro-listagem-de-hoteis').limpar();
    //     this.template.querySelector('c-listar-hoteis-omnibees').limpar();
    // }

    // filtrarHoteis() {
    //     this.filtros = [...this.filtroCategoriaHotel,
    //                     ...this.filtroRegimeAlimentacao,
    //                     ...this.filtroAmenidadesHotel,
    //                     ...this.filtroAmenidadesQuarto];
    //     this.template.querySelector('c-listar-hoteis-omnibees').executar(this.filtros);
    // }
}