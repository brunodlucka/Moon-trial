import { LightningElement, api, track } from 'lwc';
import {toastErro} from 'c/showToast';
import obterDescricaoDeHoteis from '@salesforce/apex/ObterDescricaoHotelOmnibeesController.executar';
import ExternalId from '@salesforce/schema/Product2.ExternalId';

export default class ListarHoteisOmnibees extends LightningElement {
    @api
    hoteis = [];
    quartos = [];
    mensagemDeErroQuartos = 'Desculpe, ocorreu um erro ao carregar os quartos.';
    loadSpinner = false;

    @track hoteisFiltrados    = [];
    @track filtroCategoria    = [];
    @track filtroAlimentacao  = [];
    @track quantidadeDeHoteisEncontrados;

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

    redefinirQuantidadeDeHoteis() {
        this.setLabelQuantidadeDeHoteisEncontrados(this.hoteisFiltrados.length);
    }

    preparaFiltro(parametros) {
        if (parametros.filter(e => e.objeto === 'categoriaHotel').length > 0) {
            if (parametros.filter(e => e.value === 'limpar').length > 0) {
                this.filtroCategoria = [];
            }else{
                this.filtroCategoria = parametros;
                return;
            }
        }
        else if(parametros.filter(e => e.objeto === 'regimeAlimentacao').length > 0) {
            if (parametros.filter(e => e.value === 'limpar').length > 0) {
                this.filtroAlimentacao = [];
            }else{
                this.filtroAlimentacao = parametros;
                return;
            }
        }
    };

    get temHoteis() {
        return this.hoteis.length > 0;
    }

    get somenteUmHotel() {
        return this.hoteis.length == 1;
    }

    filtrarParametros(){
        let hoteisFiltradosAux = this.hoteis;
        this.loadSpinner = true;
  
        hoteisFiltradosAux = this.filtrarHotelPorCategoria(hoteisFiltradosAux);
        hoteisFiltradosAux = this.filtrarHotelPorAlimentacao(hoteisFiltradosAux);

        this.hoteisFiltrados = hoteisFiltradosAux;
        this.setLabelQuantidadeDeHoteisEncontrados(this.hoteisFiltrados.length);

        if(this.naoTemFiltroSelecionado()){
            this.hoteisFiltrados = this.hoteis;
        }

        this.loadSpinner = false;
    }

    naoTemFiltroSelecionado() {
        return !this.filtroCategoria && !this.filtroAlimentacao;
    }

    filtrarHotelPorCategoria(hoteisFiltradosAux){
        if(this.filtroCategoria.length > 0) {
            hoteisFiltradosAux = hoteisFiltradosAux.filter( hotel => {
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