import { LightningElement, api, track, wire } from 'lwc';
import { toastErro } from 'c/showToast';
import obterListaDeFiltros from'@salesforce/apex/FiltroHotelController.obter';
import FORM_FACTOR from '@salesforce/client/formFactor';

import { publish, MessageContext } from 'lightning/messageService';
import filtrosHoteisMC from '@salesforce/messageChannel/FiltrosHoteisMessageChannel__c';

const REMOVER_UM_ELEMENTO = 1;
const LIMITE_EXECUCOES_RENDERED_CALLBACK = 2;

export default class FiltroListagemDeHoteis extends LightningElement {
    @track assinaturasAtivas = [];
    @api idDoCaso;
    @api hoteis =[];
    @track loadSpinner = false;
    exibirFiltros;
    activeSections = ['A', 'B', 'C', 'D'];
    execucoesRenderedCallback = 0;

    regimesDeAlimentacaoSelecionados =[];
    amenidadesHotelSelecionadas = [];
    amenidadesQuartoSelecionadas = [];
    categoriasSelecionadas = [];

    @track regimesDeAlimentacaoDisponiveis = [];
    @track categoriasDisponiveis = [];
    categoriaFoiAlterada = false;

    amenidadesDosHoteisAExibir;
    amenidadesDosQuartosAExibir;

    @api camposParaPreenchimentoAutomaticoPesquisa;

    @api grupoDeFiltrosSelecionados;
    marcouFiltrosSelecionados = false;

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

    get paginaAbertaPeloSite() {
        return this.camposParaPreenchimentoAutomaticoPesquisa && this.camposParaPreenchimentoAutomaticoPesquisa.site;
    }

    connectedCallback() {
        try {
            this.verificarTipoDeTela();
            this.carregarFiltros();
            this.preencherFiltrosSelecionadosPreviamente();
        }catch(error) {
            console.error(error);
        }
    }

    renderedCallback(){
        try {
            if(this.execucoesRenderedCallback < LIMITE_EXECUCOES_RENDERED_CALLBACK) {
                this.preencherCheckBoxes();
                this.execucoesRenderedCallback++;
            }
        } catch (error) {
            console.error(error);
        }
    }

    preencherFiltrosSelecionadosPreviamente() {
        if(this.grupoDeFiltrosSelecionados.regimesDeAlimentacaoSelecionados) {
            this.regimesDeAlimentacaoSelecionados = [...this.grupoDeFiltrosSelecionados.regimesDeAlimentacaoSelecionados];
        }
        
        if(this.grupoDeFiltrosSelecionados.amenidadesHotelSelecionadas) {
            this.amenidadesHotelSelecionadas = [...this.grupoDeFiltrosSelecionados.amenidadesHotelSelecionadas];
        }

        if(this.grupoDeFiltrosSelecionados.amenidadesQuartoSelecionadas) {
            this.amenidadesQuartoSelecionadas = [...this.grupoDeFiltrosSelecionados.amenidadesQuartoSelecionadas];
        }

        if(this.grupoDeFiltrosSelecionados.categoriasSelecionadas) {
            this.categoriasSelecionadas = [...this.grupoDeFiltrosSelecionados.categoriasSelecionadas];
        }
    }

    preencherCheckBoxes(){
        const inputs = this.template.querySelectorAll('lightning-input');
        inputs.forEach(element => {
            if(element.type === 'checkbox' || element.type === 'checkbox-button'){

                if(element.name === 'CategoriaHotel'){
                    this.preencherCheckboxCategoriaHotel(element);
                    return;
                }
                if(element.name === 'RegimeAlimentacao'){
                    this.preencherCheckboxRegimeAlimentacao(element);
                    return;
                }
                if(element.name === 'CaracteristicaHotel'){
                    this.preencherCheckboxCaracteristicasHotel(element);
                    return;
                }
                if(element.name === 'CaracteristicaQuarto'){
                    this.preencherCheckboxCaracteristicasQuarto(element);
                    return;
                }
            }
        });
    }
    
    preencherCheckboxCategoriaHotel(element){
        if(this.grupoDeFiltrosSelecionados.categoriasSelecionadas === undefined) {return;}

        this.grupoDeFiltrosSelecionados.categoriasSelecionadas.forEach(categoria => {
            if(element.value == categoria.codigo){
                element.checked = true;
            }
        })
    }

    preencherCheckboxRegimeAlimentacao(element){
        if(this.grupoDeFiltrosSelecionados.regimesDeAlimentacaoSelecionados === undefined) {return;}

        this.grupoDeFiltrosSelecionados.regimesDeAlimentacaoSelecionados.forEach(codigoDoRegime => {
            if(element.value == codigoDoRegime){
                element.checked = true;
            }
        })
    }

    preencherCheckboxCaracteristicasHotel(element) {
        if(this.grupoDeFiltrosSelecionados.amenidadesHotelSelecionadas === undefined) {return;}

        this.grupoDeFiltrosSelecionados.amenidadesHotelSelecionadas.forEach(amenidade => {
            if(element.value === amenidade.codigo){
                element.checked = true;
            }
        })
    }

    preencherCheckboxCaracteristicasQuarto(element){
        if(this.grupoDeFiltrosSelecionados.amenidadesQuartoSelecionadas === undefined) {return;}
        
        this.grupoDeFiltrosSelecionados.amenidadesQuartoSelecionadas.forEach(amenidade => {
            if(element.value == amenidade.codigo){
                element.checked = true;
            }
        })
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
        this.categoriasSelecionadas = [];
        this.regimesDeAlimentacaoSelecionados = [];
        this.publicarNoCanalDeMensagem();
    }

    publicarNoCanalDeMensagem() {
        const payload = {
            carregarSpinner: true,
            categoriaFoiAlterada: this.categoriaFoiAlterada,
            categoriasSelecionadas: this.categoriasSelecionadas,
            regimesDeAlimentacaoSelecionados: this.regimesDeAlimentacaoSelecionados,
            amenidadesHotelSelecionadas : this.amenidadesHotelSelecionadas,
            amenidadesQuartoSelecionadas : this.amenidadesQuartoSelecionadas,
        };
        publish(this.messageContext, filtrosHoteisMC, payload);
    }

    alterouAmenidadeHotel(event) {
        try {
            let posicaoDaAmenidade = this.amenidadesDosHoteisAExibir.findIndex(amenidade => amenidade.codigo === event.target.value);

            if(this.checkBoxNaoFoiSelecionada(posicaoDaAmenidade)) {return;}

            let amenidadeEncontrada = this.amenidadesDosHoteisAExibir[posicaoDaAmenidade];

            if(this.selecionouFiltro(event)){
                this.amenidadesHotelSelecionadas.push(amenidadeEncontrada);
            }
            else {
                this.amenidadesHotelSelecionadas.splice (
                    this.amenidadesHotelSelecionadas.findIndex(amenidade => amenidade.codigo === amenidadeEncontrada.codigo), 
                    REMOVER_UM_ELEMENTO
                );
            }

            this.publicarNoCanalDeMensagem();

        } catch (error) {
            console.error(error);
        }
    }

    alterouAmenidadeQuarto(event) {
        try {
            let posicaoDaAmenidade = this.amenidadesDosQuartos.findIndex(amenidade => amenidade.codigo === event.target.value);

            if(this.checkBoxNaoFoiSelecionada(posicaoDaAmenidade)) {return;}

            let amenidadeEncontrada = this.amenidadesDosQuartos[posicaoDaAmenidade];

            if(this.selecionouFiltro(event)){
                this.amenidadesQuartoSelecionadas.push(amenidadeEncontrada);
            }
            else {
                this.amenidadesQuartoSelecionadas.splice (
                    this.amenidadesQuartoSelecionadas.findIndex(amenidade => amenidade.codigo === amenidadeEncontrada.codigo), 
                    REMOVER_UM_ELEMENTO
                );
            }

            this.publicarNoCanalDeMensagem();

        } catch (error) {
            console.error(error);
        }
    }

    alterouCategoria(event) {
        try {
            let posicao = this.categoriasDisponiveis.findIndex(categoria => categoria.codigo === event.target.value);

            if(this.checkBoxNaoFoiSelecionada(posicao)) {return;}

            let categoriaEncontrada = this.categoriasDisponiveis[posicao];

            if(this.selecionouFiltro(event)) {
                this.categoriasSelecionadas.push(categoriaEncontrada);
            }
            else {
                this.categoriasSelecionadas.splice (
                    this.categoriasSelecionadas.findIndex(categoria => categoria.codigo === categoriaEncontrada.codigo), 
                    REMOVER_UM_ELEMENTO
                );
            }

            this.categoriaFoiAlterada = true;
            this.publicarNoCanalDeMensagem();
            this.categoriaFoiAlterada = false;

        } catch (error) {
            console.error(error);
        }
    }

    alterouRegimeAlimentacao(event) {
        try {
            let posicao = this.regimesDeAlimentacaoDisponiveis.findIndex(regime => regime.codigo === parseInt(event.target.value));

            if(this.checkBoxNaoFoiSelecionada(posicao)) {return;}

            let regimeEncontrado = this.regimesDeAlimentacaoDisponiveis[posicao];

            if(this.selecionouFiltro(event)) {
                this.regimesDeAlimentacaoSelecionados.push(regimeEncontrado.codigo);
            }
            else {
                this.regimesDeAlimentacaoSelecionados.splice (
                    this.regimesDeAlimentacaoSelecionados.findIndex(codigo => codigo === regimeEncontrado.codigo), 
                    REMOVER_UM_ELEMENTO
                );
            }

            this.publicarNoCanalDeMensagem();

        } catch (error) {
            console.error(error);
        }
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