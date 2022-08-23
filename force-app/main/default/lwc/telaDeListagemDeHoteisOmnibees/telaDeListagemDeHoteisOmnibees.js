import { api, LightningElement,  } from 'lwc';

export default class TelaDeListagemDeHoteisOmnibees extends LightningElement {
    @api hoteis = [];
    @api idDoCaso;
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
        console.log('categoriaSelecionadasPAI ' + JSON.stringify(this.filtros));
    }

   
    filtroRegimeAlimentacaolEvent(event){
        this.filtroRegimeAlimentacao = event.detail.regimeAlimentacaoSelecionadas;
        this.filtroCategoriaHotel = event.detail.categoriasSelecionadas;
        this.filtros = [...this.filtroCategoriaHotel,
            ...this.filtroRegimeAlimentacao];

        this.template.querySelector('c-listar-hoteis-omnibees').executar(this.filtros);
        console.log('regimeAlimentacaoSelecionadasPAI ' + JSON.stringify(this.filtros));
    }

    hoteisencontrados(event) {
        this.hoteisPesquisa = event.detail.hoteis;
        this.template.querySelector('c-listar-hoteis-omnibees').pesquisar(this.hoteisPesquisa);
        console.log('a tela ouviu');
        this.lancareventosparacontainner(event.detail.hoteis);
    }

    lancareventosparacontainner(hoteis) {
        console.log('Disparou evento hoteis Encontrados');
        this.dispatchEvent(new CustomEvent('hoteisencontrados', {
            bubbles: true,
            composed: true,
            detail: {
                hoteis,
                quartos: this.quartos,
                destino: this.destino,
                dataDeCheckIn: this.dataDeCheckIn,
                dataDeCheckOut: this.dataDeCheckOut,
            },
        }));
    }

    hotelEvent(event) {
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
        //this.template.querySelector('c-filtro-regime-alimentacao').limpar();
    }
    
    filtrarHoteis() {
        this.filtros = [...this.filtroCategoriaHotel,
                        ...this.filtroRegimeAlimentacao];

        console.log('FILTROS: ' + JSON.stringify(this.filtros));

        this.template.querySelector('c-listar-hoteis-omnibees').executar(this.filtros);
    }
}