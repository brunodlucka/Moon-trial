import { LightningElement, api, track } from 'lwc';
import {toastErro} from 'c/showToast';
import obterDescricaoDeHoteis from '@salesforce/apex/ObterDescricaoHotelOmnibeesController.executar';
import ExternalId from '@salesforce/schema/Product2.ExternalId';
import FORM_FACTOR from '@salesforce/client/formFactor';


export default class ListarHoteisOmnibees extends LightningElement {
    @api hoteis;
    quartos = [];
    mensagemDeErroQuartos = 'Desculpe, ocorreu um erro ao carregar os quartos.';
    loadSpinner = false;

    @track hoteisFiltrados    = [];
    @track filtroCategoria    = [];
    @track filtroAlimentacao  = [];
    @track filtroAmenidadeHotel = [];
    @track filtroAmenidadeQuarto = [];
    @track quantidadeDeHoteisEncontrados;

    @api camposParaPreenchimentoAutomaticoPesquisa;

    @api executar(parametros) {
        this.preparaFiltro(parametros);
        this.filtrarParametros();
    }

    @api pesquisar(parametros) {
        this.hoteisFiltrados = parametros;
        this.redefinirQuantidadeDeHoteis();
    }

    @api limpar() {
        this.filtroAlimentacao = [];
        this.filtroCategoria = [];
        this.hoteisFiltrados = this.hoteis;
        this.redefinirQuantidadeDeHoteis();
    }

    connectedCallback(){
        this.hoteisFiltrados = this.hoteis;
        this.redefinirQuantidadeDeHoteis();
    }

    renderedCallback(){
        this.hoteisFiltrados = this.hoteis;
        this.redefinirQuantidadeDeHoteis();
    }

    redefinirQuantidadeDeHoteis() {
        this.setLabelQuantidadeDeHoteisEncontrados(this.hoteisFiltrados.length);
    }

    get temHoteis() {
        return this.hoteis.length > 0;
    }

    get somenteUmHotel() {
        return this.hoteis.length == 1;
    }

    get hoteisValidos() {
        if(!this.hoteis|| this.hoteis.length == 0) {
            return [];
        }
        this.hoteisFiltrados = this.hoteis;
        
        if(this.parametros) {
            this.preparaFiltro(this.parametros);
            this.filtrarParametros();
        }
        
        return this.hoteisFiltrados;
    }

    get isMobile() {
        return FORM_FACTOR === 'Small';
    }

    preparaFiltro(parametros){

        if(parametros.filter(e => e.objeto === 'categoriaHotel').length > 0) {
            let categoriaHotel = parametros.filter(e => e.objeto === 'categoriaHotel');

            if (categoriaHotel.filter(e => e.value === 'limpar').length > 0) {
                this.filtroCategoria = [];
            }else{
                this.filtroCategoria = categoriaHotel; 
            }
        }

        if(parametros.filter(e => e.objeto === 'regimeAlimentacao').length > 0){
            let regimeAlimentacao = parametros.filter(e => e.objeto === 'regimeAlimentacao');
            if (regimeAlimentacao.filter(e => e.value === 'limpar').length > 0) {
                this.filtroAlimentacao = [];
            }else{
                this.filtroAlimentacao = regimeAlimentacao;
            }
        }

        if(parametros.filter(e => e.objeto === 'amenidadeHotel').length > 0){
            let amenidadeHotel = parametros.filter(e => e.objeto === 'amenidadeHotel');

            if (amenidadeHotel.filter(e => e.value === 'limpar').length > 0) {
                this.filtroAmenidadeHotel = [];
            }else{
                this.filtroAmenidadeHotel = amenidadeHotel;
            }
        }
        if(parametros.filter(e => e.objeto === 'amenidadeQuarto').length > 0) {
            let amenidadeQuarto = parametros.filter(e => e.objeto === 'amenidadeQuarto');

            if (amenidadeQuarto.filter(e => e.value === 'limpar').length > 0) { 
                this.filtroAmenidadeQuarto = [];
            }else{
                this.filtroAmenidadeQuarto = amenidadeQuarto; 
            }
        }
    };

    filtrarParametros(){
        let hoteisFiltradosAux = this.hoteis;
        this.loadSpinner = true;

        hoteisFiltradosAux = this.filtrarHotelPorCategoria(hoteisFiltradosAux);
        hoteisFiltradosAux = this.filtrarHotelPorAlimentacao(hoteisFiltradosAux);
        hoteisFiltradosAux = this.filtrarHotelPorAmenidadeHotel(hoteisFiltradosAux);
        hoteisFiltradosAux = this.filtrarHotelPorAmenidadeQuarto(hoteisFiltradosAux);

        this.hoteisFiltrados = hoteisFiltradosAux;
        this.setLabelQuantidadeDeHoteisEncontrados(this.hoteisFiltrados.length);

        if(this.naoTemFiltroSelecionado()){
            this.hoteisFiltrados = this.hoteis;
        }

        this.loadSpinner = false;
        if(!this.isMobile) {
            this.rolarParaOTopoDaPagina();
        }
    }

    rolarParaOTopoDaPagina() {
        this.template.querySelector('[data-id="topoDaPagina"]').scrollIntoView({
            block: 'start',
            behavior: 'smooth'
        });
    }

    filtrarHotelPorAmenidadeHotel(hoteisFiltradosAux) {
        if(this.filtroAmenidadeHotel.length > 0 ) {//possui filtros ativos
            hoteisFiltradosAux = hoteisFiltradosAux.filter( hotel => {
                let contador = 0;

                hotel.amenidadesHotel.forEach( amenidadeHotelDoHotel => {
                    this.filtroAmenidadeHotel.forEach( filtro =>{
                        if(filtro.label == amenidadeHotelDoHotel.HotelAmenity){
                            contador++;
                        }
                    })
                });
                if(contador == this.filtroAmenidadeHotel.length){//Verifica se hotel possui as amenidades selecionadas no filtro
                    return hotel;
                }
            });
        }
        return hoteisFiltradosAux;
    }

    filtrarHotelPorAmenidadeQuarto(hoteisFiltradosAux) {

        if(this.filtroAmenidadeQuarto.length > 0 ) {
            hoteisFiltradosAux = hoteisFiltradosAux.filter( hotel => {
                let contador = 0;

                hotel.amenidadesQuarto.forEach( amenidadeQuartoDoHotel => {
                    this.filtroAmenidadeQuarto.forEach( filtro => {
                        if(filtro.label == amenidadeQuartoDoHotel.RoomAmenity){
                            contador++;
                        }
                    })
                });
                if(contador == this.filtroAmenidadeQuarto.length){//Verifica se hotel possui as amenidades selecionadas no filtro
                    return hotel;
                }
            });
        }
        return hoteisFiltradosAux;
    }

    naoTemFiltroSelecionado() {
        return !this.filtroCategoria && !this.filtroAlimentacao && !this.filtroAmenidadeHotel && !this.filtroAmenidadeQuarto;
    }

    filtrarHotelPorCategoria(hoteisFiltradosAux){
        if(this.filtroCategoria.length > 0) {
            hoteisFiltradosAux = hoteisFiltradosAux.filter( hotel => {
                console.log('hotel.ordemClassificação ' + hotel.ordemClassificação)
                console.log('this.filtroCategoria[0].ordemClassificação ' + this.filtroCategoria[0].ordemClassificação)
                if(hotel.ordemClassificação <= this.filtroCategoria[0].ordemClassificação){
                    return hotel;
                }
            });
        }
        return hoteisFiltradosAux;
    }

    filtrarHotelPorAlimentacao(hoteisFiltradosAux) {
        if(this.filtroAlimentacao.length > 0) {
            hoteisFiltradosAux = hoteisFiltradosAux.filter( hotel => {
                let temAlimentacao  = false;
                this.filtroAlimentacao.forEach(alimentacao => {
                    hotel.ratePlans.forEach(plans => {
                        if(plans.regimeAlimentacao == alimentacao.label){
                            temAlimentacao  = true;
                        }
                    })
                });

                if(temAlimentacao){
                    return hotel;
                }
            })
        }
        return hoteisFiltradosAux;
    }

    setLabelQuantidadeDeHoteisEncontrados(totalHoteisEncontrados) {
        if(totalHoteisEncontrados > 1) {
            this.quantidadeDeHoteisEncontrados = totalHoteisEncontrados + ' hotéis encontrados.';
        }
        else if(totalHoteisEncontrados == 1) {
            this.quantidadeDeHoteisEncontrados = totalHoteisEncontrados + ' hotel encontrado.';
        }
        else{
            this.quantidadeDeHoteisEncontrados = 'Nenhum hotel foi encontrado.';
        }
    }

    handleClick(event) {
        this.loadSpinner = true;
        let hotelIndex = event.target.dataset.indiceDoHotel;
        let hotel = this.hoteis[hotelIndex];

        this.obterDescricaoDeHoteis(hotel);
    }

    async obterDescricaoDeHoteis(hotel) {
        const hotelCode = hotel.hotelCode;

        try {
            const informacoesAdicionaisDoHotel = await obterDescricaoDeHoteis({
                requisicao: {
                    codigoDoHotel: hotelCode,
                }
            });

            this.quartos = informacoesAdicionaisDoHotel.quartos;
            this.lancarEventoDeDetalhesDoHotel(hotel, informacoesAdicionaisDoHotel);
            this.loadSpinner = false;

        } catch (error) {
            console.error(error);
            this.exibirMensagemDeErroAoCarregarQuartos();
        }
    }

    lancarEventoDeDetalhesDoHotel(hotel, informacoesAdicionaisDoHotel) {
        this.dispatchEvent(new CustomEvent('detalhesdohotel', {
            bubbles: true,
            composed: true,
            detail: {
                hotel, 
                informacoesAdicionaisDoHotel,
            },
        }));
    }

    exibirMensagemDeErroAoCarregarQuartos() {
        toastErro(this.mensagemDeErroQuartos, this);
    }
}