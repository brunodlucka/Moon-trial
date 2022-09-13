import { LightningElement, api, track } from 'lwc';
import {toastErro} from 'c/showToast';
import obterDescricaoDeHoteis from '@salesforce/apex/ObterDescricaoHotelOmnibeesController.executar';
import ExternalId from '@salesforce/schema/Product2.ExternalId';

export default class ListarHoteisOmnibees extends LightningElement {

    
    @api hoteis;
    quartos = [];
    mensagemDeErroQuartos = 'Desculpe, ocorreu um erro ao carregar os quartos.';
    loadSpinner = false;

    @track hoteisFiltrados    = [];
    @track hoteisFiltradosAux = [];
    @track filtroCategoria    = [];
    @track filtroAlimentacao  = [];
    @track quantidadeDeHoteisEncontrados;
    parametros;
    
    @api camposParaPreenchimentoAutomaticoPesquisa;

    @api executar(parametros) {
        this.parametros = parametros;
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
        this.quantidadeDeHoteisEncontrados = this.quantidadeDeHoteis(this.hoteisFiltrados);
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


    preparaFiltro(parametros){
        if (parametros.filter(e => e.objeto === 'categoriaHotel').length > 0) {
            if (parametros.filter(e => e.value === 'limpar').length > 0) {
                this.filtroCategoria = [];
            }else{            
                this.filtroCategoria = parametros;
                return;
            }
        }
        else if(parametros.filter(e => e.objeto === 'regimeAlimentacao').length > 0){
            if (parametros.filter(e => e.value === 'limpar').length > 0) {
                this.filtroAlimentacao = [];
            }else{
                this.filtroAlimentacao = parametros;
                return;
            }
        }

    };

    filtrarParametros() {

        this.loadSpinner = true;
        this.filtrarHotelPorCategoria();
        this.filtrarHotelPorAlimentacao();
        this.hoteisFiltrados = this.hoteisFiltradosAux;
        this.quantidadeDeHoteisEncontrados = this.quantidadeDeHoteis(this.hoteisFiltrados);
        if((this.filtroCategoria.length == 0) &&
            (this.filtroAlimentacao.length == 0)){
            this.hoteisFiltrados = this.hoteis;
        }

        this.loadSpinner = false;
    }

    filtrarHotelPorCategoria(){
        if(this.filtroCategoria.length > 0) {

            this.hoteisFiltradosAux = this.hoteis.filter( hotel => {

                if(hotel.ordemClassificação <= this.filtroCategoria[0].ordemClassificação){
                    return hotel;
                }
            });
        } else{
            this.hoteisFiltradosAux = this.hoteis;
        }
    }

    filtrarHotelPorAlimentacao() {
        if(this.filtroAlimentacao.length > 0){
            // se não tem categoria informada então carrega de hoteis
            if(this.filtroCategoria.length == 0){
                this.hoteisFiltradosAux = this.hoteis;
            }else{
                //se tem categoria informada e tem registros filtrados acima então usa este mesmo array para fazer proximo filtro
                if(this.hoteisFiltradosAux.length > 0){
                    this.hoteisFiltradosAux = this.hoteisFiltradosAux;
                }
            }

            this.hoteisFiltradosAux = this.hoteisFiltradosAux.filter( hotel => {
                let temAlimentacao  = false;
                this.filtroAlimentacao.forEach(alimentacao => {
                    hotel.ratePlans.forEach(plans => {
                        if(plans.regimeAlimentacao == alimentacao.label){
                            temAlimentacao  = true;
                        }
                    })
                });

                if(temAlimentacao==true){
                    return hotel;
                }
            })
        }
    }

    quantidadeDeHoteis(hoteisEncontrados) {
        if(hoteisEncontrados.length>1) {
            return this.hoteisFiltrados.length + ' hotéis encontrados.';
        }
        else if(hoteisEncontrados.length == 1) {
            return this.hoteisFiltrados.length + ' hotel encontrado.';
        }
        else{
            return 'Nenhum hotel foi encontrado.';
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