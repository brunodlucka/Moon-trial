import { LightningElement, api, track, wire } from 'lwc';
import { toastErro } from 'c/showToast';
import obterListaDeFiltros from'@salesforce/apex/FiltroHotelController.obter';
import FORM_FACTOR from '@salesforce/client/formFactor';

import { publish, MessageContext } from 'lightning/messageService';
import filtrosHoteisMC from '@salesforce/messageChannel/FiltrosHoteisMessageChannel__c';

const REMOVER_UM_ELEMENTO = 1;

export default class FiltroListagemDeHoteis extends LightningElement {
    @track assinaturasAtivas = [];
    @api idDoCaso;
    @api hoteis =[];
    @track loadSpinner = false;
    exibirFiltros;
    activeSections = ['A', 'B', 'C', 'D'];

    regimesDeAlimentacaoSelecionados =[];
    @track regimesDeAlimentacaoDisponiveis = [];

    categoriaMaxSelecionada = [];
    @track categoriasDisponiveis = [];

    categoriaFoiAlterada = false;

    @track amenidadesHotelSelecionadas = [];
    @track amenidadesQuartoSelecionadas = [];

    amenidadesDosHoteisAExibir;
    amenidadesDosQuartosAExibir;

    @api 
    get amenidadesDosHoteis() {
        return this.amenidadesDosHoteisAExibir;
    }

    @api 
    get amenidadesDosQuartos() {
        return this.amenidadesDosQuartosAExibir;
    }

    set amenidadesDosHoteis(value) {
        this.amenidadesDosHoteisAExibir = value;
    }

    set amenidadesDosQuartos(value) {
        this.amenidadesDosQuartosAExibir = value;
    }

    // Somente mobile
    @api 
    get mostrarfiltros() {
        return this.exibirFiltros;
    }

    set mostrarfiltros(value) {
        this.exibirFiltros = value;
    }
    // Somente mobile

    @wire(MessageContext)
    messageContext;

    connectedCallback() {
        this.verificarTipoDeTela();
        this.carregarFiltros();
    }

    get isMobile() {
        return FORM_FACTOR === 'Small';
    }

    verificarTipoDeTela() {
        if(this.isMobile) {
            this.activeSections = [];
        }
        else{
            this.activeSections ['A', 'B', 'C', 'D'];
        }
    }

    @api
    limpar() {
        this.resetarTodasCheckbox();
        this.amenidadesHotelSelecionadas = [];
        this.amenidadesQuartoSelecionadas = [];
        this.categoriaMaxSelecionada = [];
        this.regimesDeAlimentacaoSelecionados = [];
        this.publicarNoCanalDeMensagem();
    }

    publicarNoCanalDeMensagem() {
        const payload = {
            carregarSpinner: true,
            categoriaFoiAlterada: this.categoriaFoiAlterada,
            categoriasSelecionadas: this.categoriaMaxSelecionada,
            regimesDeAlimentacaoSelecionados: this.regimesDeAlimentacaoSelecionados,
            amenidadesHotelSelecionadas : this.amenidadesHotelSelecionadas,
            amenidadesQuartoSelecionadas : this.amenidadesQuartoSelecionadas,
        };

        publish(this.messageContext, filtrosHoteisMC, payload);
    }

    alterouAmenidadeHotel(event) {
        let posicaoDaAmenidade = this.amenidadesDosHoteisAExibir.findIndex(amenidade => amenidade.codigo === event.target.value);

        if(this.checkBoxNaoFoiSelecionada(posicaoDaAmenidade)) {return;}

        let amenidadeEncontrada = this.amenidadesDosHoteisAExibir[posicaoDaAmenidade];

        if(this.selecionouFiltro(event)){
            this.amenidadesHotelSelecionadas.push(amenidadeEncontrada);
        }
        else {
            if(this.amenidadesHotelSelecionadas.length == 1) {
                this.amenidadesHotelSelecionadas = [];
            }
            else {
                this.amenidadesHotelSelecionadas.splice (
                    this.amenidadesHotelSelecionadas.findIndex(amenidade => amenidade.codigo === amenidadeEncontrada.codigo), 
                    REMOVER_UM_ELEMENTO
                );
            }
        }

        this.publicarNoCanalDeMensagem();
    }

    alterouAmenidadeQuarto(event) {
        let posicaoDaAmenidade = this.amenidadesDosQuartos.findIndex(amenidade => amenidade.codigo === event.target.value);

        if(this.checkBoxNaoFoiSelecionada(posicaoDaAmenidade)) {return;}

        let amenidadeEncontrada = this.amenidadesDosQuartos[posicaoDaAmenidade];

        if(this.selecionouFiltro(event)){
            this.amenidadesQuartoSelecionadas.push(amenidadeEncontrada);
        }
        else {
            if(this.amenidadesHotelSelecionadas.length == 1) {
                this.amenidadesHotelSelecionadas = [];
            }
            this.amenidadesQuartoSelecionadas.splice (
                this.amenidadesQuartoSelecionadas.findIndex(amenidade => amenidade.codigo === amenidadeEncontrada.codigo), 
                REMOVER_UM_ELEMENTO
            );
        }

        this.publicarNoCanalDeMensagem();
    }

    alterouCategoria(event) {
        let posicao = this.categoriasDisponiveis.findIndex(categoria => categoria.codigo === event.target.value);

        if(this.checkBoxNaoFoiSelecionada(posicao)) {return;}

        let categoriaEncontrada = this.categoriasDisponiveis[posicao];

        if(this.selecionouFiltro(event)) {
            this.categoriaMaxSelecionada.push(categoriaEncontrada);
        }
        else {
            if(this.categoriaMaxSelecionada.length == 1) {
                this.categoriaMaxSelecionada = [];
            }
            else {
                this.amenidadesHotelSelecionadas.splice (
                    this.categoriaMaxSelecionada.findIndex(categoria => categoria.codigo === categoriaEncontrada.codigo), 
                    REMOVER_UM_ELEMENTO
                );
            }
        }

        this.categoriaFoiAlterada = true;
        this.publicarNoCanalDeMensagem();
        this.categoriaFoiAlterada = false;
    }

    alterouRegimeAlimentacao(event) {
        let posicao = this.regimesDeAlimentacaoDisponiveis.findIndex(regime => regime.codigo === parseInt(event.target.value));

        if(this.checkBoxNaoFoiSelecionada(posicao)) {return;}

        let regimeEncontrado = this.regimesDeAlimentacaoDisponiveis[posicao];

        if(this.selecionouFiltro(event)) {
            this.regimesDeAlimentacaoSelecionados.push(regimeEncontrado.codigo);
        }
        else {
            if(this.regimesDeAlimentacaoSelecionados.length == 1) {
                this.regimesDeAlimentacaoSelecionados = [];
            }
            else {
                this.regimesDeAlimentacaoSelecionados.splice (
                    this.regimesDeAlimentacaoSelecionados.findIndex(codigo => codigo === regimeEncontrado.codigo), 
                    REMOVER_UM_ELEMENTO
                );
            }
        }

        this.publicarNoCanalDeMensagem();
    }

    resetarTodasCheckbox(){
        this.template.querySelectorAll('lightning-input').forEach(element => {
            if(element.type === 'checkbox' || element.type === 'checkbox-button'){
                element.checked = false;
            }
            else {
              element.value = null;
            }
        });
    }

    carregarFiltros() {
        obterListaDeFiltros({id : this.idDoCaso})
        .then(result => {
            this.regimesDeAlimentacaoDisponiveis = result.regimesDeAlimentacao;
            this.categoriasDisponiveis = result.produtos;
            this.assinaturasAtivas = result.assinaturas;

            this.atribuirAssinaturasAtivasAsCategorias();
        })
        .catch(error => {
            toastErro('Erro inesperado', this, error);
        })
        .finally(() => {
            this.loadSpinner = false;
        });
    }

    atribuirAssinaturasAtivasAsCategorias(){
        this.categoriasDisponiveis.forEach( categoria => {
            categoria.assinatura = [];
            this.assinaturasAtivas.forEach( assinatura =>{
                if(assinatura.nomeDoProduto == categoria.nome){
                    categoria.assinatura.push(assinatura.nome);
                }
            })
            categoria.assinatura = categoria.assinatura.join(', ');
        });
    }

    selecionouFiltro(event){
        return event.target.checked;
    }

    checkBoxNaoFoiSelecionada(index){
        return index === -1;
    }
}