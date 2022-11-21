import { LightningElement, api, track, wire } from 'lwc';
import { toastErro, toastAviso } from 'c/showToast';
// import obterAssinaturasAtivas from '@salesforce/apex/FiltroHotelController.obterAssinaturasAtivas';
// import obterCategoriasDisponiveis from'@salesforce/apex/FiltroHotelController.obterProdutosMontreal';
import obterListaDeFiltros from'@salesforce/apex/FiltroHotelController.obter';
import FORM_FACTOR from '@salesforce/client/formFactor';

import { publish, MessageContext } from 'lightning/messageService';
import filtrosHoteisMC from '@salesforce/messageChannel/FiltrosHoteisMessageChannel__c';

export default class FiltroListagemDeHoteis extends LightningElement {
    @track assinaturasAtivas = [];
    @api idDoCaso;
    @api hoteis =[];
    @track loadSpinner = false;
    exibirFiltros;
    activeSections = ['A', 'B', 'C', 'D'];

    regimesDeAlimentacaoSelecionados =[];
    @track regimeAlimentacaoChecked = [];
    @track regimesDeAlimentacaoDisponiveis = [];
    @track arrayCategoriasDisponiveis = [];

    @track categoriasAtivasTeste =[];
    categoriasSelecionadas = [];
    categoriaMaxSelecionada = [];
    @track categoriasDisponiveis = [];

    categoriaFoiAlterada = false;

    // @track amenidadesHotelDisponivel = [];
    @track amenidadesHotelSelecionadas = [];
    // @track amenidadesHotelChecked = [];

    // @track amenidadesQuartoDisponivel = [];
    @track amenidadesQuartoSelecionadas = [];
    // @track amenidadesQuartoChecked = [];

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
        // this.obterCategoriasDisponiveis();
        // this.carregarRegimeAlimentacaoDosHoteis();
        // this.montarSetDeAmenidadesQuartoEHotelDisponivel();
        // this.obterAssinaturasAtivas();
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

   /*  @api limpar() {
        this.categoriasDisponiveis.forEach( categoria => {
            categoria.check = false;
        })
        this.categoriaMaxSelecionada = [];
        this.categoriasSelecionadas = [];

        this.regimesDeAlimentacaoDisponiveis.forEach( regimeAlimentacao => {
            regimeAlimentacao.check = false;
        })
        this.regimeAlimentacaoChecked = this.regimesDeAlimentacaoDisponiveis;
        this.regimesDeAlimentacaoSelecionados = [];

        this.amenidadesHotelDisponivel.forEach( amenidadeHotel => {
            amenidadeHotel.check = false;
        })
        this.amenidadesHotelChecked = this.amenidadesHotelDisponivel;
        this.amenidadesHotelSelecionadas = [];

        this.amenidadesQuartoDisponivel.forEach( amenidadeQuarto => {
            amenidadeQuarto.check = false;
        })
        this.amenidadesQuartoChecked = this.amenidadesQuartoDisponivel;
        this.amenidadesQuartoSelecionadas = [];
    } */

    @api
    limpar() {
        this.resetarTodasCheckbox();
        this.amenidadesHotelSelecionadas = [];
        this.amenidadesQuartoSelecionadas = [];
        this.categoriaMaxSelecionada = [];
        this.regimesDeAlimentacaoSelecionados = [];
        this.publicarNoCanalDeMensagem();
    }

    carregarRegimeAlimentacaoDosHoteis(){
        let arrayRegimeAlimentacao =[];
        for(let hotel of this.hoteis) {
          for(let ratePlan of hotel.ratePlans){
            let index = arrayRegimeAlimentacao.findIndex( i => i.label === ratePlan.regimeAlimentacao);
            if(index==-1 && ratePlan.regimeAlimentacao !== ""){
                arrayRegimeAlimentacao.push(this.novoRegimeAlimentacao(ratePlan.regimeAlimentacao, ratePlan.AlimentacaoCode));
            }
          }
        }
        this.regimesDeAlimentacaoDisponiveis = arrayRegimeAlimentacao.sort();
    }

    novoRegimeAlimentacao(RegimeAlimentacao, Codigo) {
        let regimeAlimentacao = { label: RegimeAlimentacao,
                                  value: Codigo ,
                                  objeto:'regimeAlimentacao',
                                  check: false}

        return regimeAlimentacao;
    }

    /* montarSetDeAmenidadesQuartoEHotelDisponivel() {
        let setAmHotel =[];
        let setAmQuarto = [];
        for(let hotel of this.hoteis) {
          for(let amenHotel of hotel.amenidadesHotel){
            setAmHotel.push(amenHotel.HotelAmenity);
          }
          for(let amenQuarto of hotel.amenidadesQuarto) {
            setAmQuarto.push(amenQuarto.RoomAmenity);
          }
        }

        setAmHotel = [...new Set(setAmHotel)];
        setAmQuarto = [...new Set(setAmQuarto)];

        this.montarObjetosParaCheckBoxAmenidades(setAmHotel, setAmQuarto);
    } */

    /* montarObjetosParaCheckBoxAmenidades(setAmHotel, setAmQuarto) {
        //codigo a deletar:
        // let amenidadeTeste2 = {};
        // amenidadeTeste2.label = 'Pistoleiro de Estilingue';
        // amenidadeTeste2.value = 'Pistoleiro de Estilingue';
        // amenidadeTeste2.objeto = 'amenidadeQuarto';
        // amenidadeTeste2.check = false;
        // this.amenidadesQuartoDisponivel.push(amenidadeTeste2);
        //fim do codigo a deletar        

        for(let amenHotel of setAmHotel) {
            let amenidade ={};
            amenidade.label = amenHotel;
            amenidade.value = amenHotel;
            amenidade.objeto = 'amenidadeHotel';
            amenidade.check = false;
            this.amenidadesHotelDisponivel.push(amenidade);
        }

        for(let amenQuarto of setAmQuarto) {
            let amenidade ={};
            amenidade.label = amenQuarto;
            amenidade.value = amenQuarto;
            amenidade.objeto = 'amenidadeQuarto';
            amenidade.check = false;
            this.amenidadesQuartoDisponivel.push(amenidade);
        }

        this.amenidadesHotelChecked = this.amenidadesHotelDisponivel;
        this.amenidadesQuartoChecked = this.amenidadesQuartoDisponivel;
    }
 */

    publicarNoCanalDeMensagem() {
        const payload = {
            carregarSpinner: true,
            categoriaFoiAlterada: this.categoriaFoiAlterada,
            categoriasSelecionadas: this.categoriaMaxSelecionada,
            regimesDeAlimentacaoSelecionados: this.regimesDeAlimentacaoSelecionados,
            amenidadesHotelSelecionadas : this.amenidadesHotelSelecionadas,
            amenidadesQuartoSelecionadas : this.amenidadesQuartoSelecionadas,
        };

        console.log('payload >>> ' + JSON.stringify(payload));
        publish(this.messageContext, filtrosHoteisMC, payload);
        console.log('Publicou no canal');
    }

    /* atribuirAmenidadeHotel(event) {
        const item = this.amenidadesHotelSelecionadas.findIndex(object => object.value == 'limpar');
        if(item != -1) {
            this.amenidadesHotelSelecionada[item].splice[item,1];
        }

        this.amenidadesHotelDisponivel.filter( amenidade =>{
            if(amenidade.label == event.target.label) {
                const index = this.amenidadesHotelSelecionadas.findIndex(object => object.label === event.target.label);
                if(this.checkBoxNaoFoiSelecionada(index)) {
                    amenidade.check = true;
                    this.amenidadesHotelSelecionadas.push(amenidade);
                }
            }
        })
    } */


    /* removerAmenidadeHotel(event) {
        let posicao = this.amenidadesHotelSelecionadas.findIndex( i => i.label === event.target.label);
        this.amenidadesHotelSelecionadas.splice(posicao, 1);

        this.amenidadesHotelDisponivel.forEach(element => {
            if(element.label == event.target.label){
                element.check = false;
            }
        });
        this.amenidadesHotelChecked = this.amenidadesHotelDisponivel;

        if(this.amenidadesHotelSelecionadas.length == 0) {
            this.amenidadesHotelSelecionadas.push({ value: 'limpar' , objeto:'amenidadeHotel'});
        }
    } */

    alterouAmenidadeHotel(event) {
        let posicaoDaAmenidade = this.amenidadesDosHoteisAExibir.findIndex(amenidade => amenidade.codigo == event.target.value);

        if(this.checkBoxNaoFoiSelecionada(posicaoDaAmenidade)) {return;}

        console.log('posicaoDaAmenidade >>>> ' + posicaoDaAmenidade);

        let amenidadeEncontrada = this.amenidadesDosHoteisAExibir[posicaoDaAmenidade];
        console.log('amenidadeEncontrada >>>> ' + JSON.stringify(amenidadeEncontrada));

        if(this.selecionouFiltro(event)){
            // this.atribuirAmenidadeHotel(amenidadeEncontrada);
            this.amenidadesHotelSelecionadas.push(amenidadeEncontrada);
            console.log('amenidades selecionadas após adicionar >>>> ' + JSON.stringify(this.amenidadesHotelSelecionadas));
        }
        else {
            // this.removerAmenidadeHotel(amenidadeEncontrada, posicaoDaAmenidade);
            console.log('amenidades selecionadas antes de remover >>>> ' + JSON.stringify(this.amenidadesHotelSelecionadas));
            if(this.amenidadesHotelSelecionadas.length == 1) {
                this.amenidadesHotelSelecionadas = [];
            }
            else {
                this.amenidadesHotelSelecionadas.splice (
                    this.amenidadesHotelSelecionadas.findIndex(amenidade => amenidade.codigo == amenidadeEncontrada.codigo), 
                    1
                );
            }

            console.log('amenidades selecionadas após remover >>>> ' + JSON.stringify(this.amenidadesHotelSelecionadas));
        }

        // this.dispararEventoDeFiltroDeHotel();
        this.publicarNoCanalDeMensagem();

        // let posicao = this.amenidadesHotelSelecionadas.findIndex( i => i.value === 'limpar');
        // if(posicao != -1) {
        //     this.amenidadesHotelSelecionadas.splice(posicao, 1);
        // }
    }

    alterouAmenidadeQuarto(event) {
        let posicaoDaAmenidade = this.amenidadesDosQuartos.findIndex(amenidade => amenidade.codigo == event.target.value);

        if(this.checkBoxNaoFoiSelecionada(posicaoDaAmenidade)) {
            return;
        }

        console.log('posicaoDaAmenidade >>>> ' + posicaoDaAmenidade);

        let amenidadeEncontrada = this.amenidadesDosQuartos[posicaoDaAmenidade];
        console.log('amenidadeEncontrada >>>> ' + JSON.stringify(amenidadeEncontrada));

        if(this.selecionouFiltro(event)){
            console.log('amenidadeEncontrada após atualizar>>>> ' + JSON.stringify(amenidadeEncontrada));

            // this.atribuirAmenidadeHotel(amenidadeEncontrada);
            this.amenidadesQuartoSelecionadas.push(amenidadeEncontrada);
            console.log('amenidades selecionadas após adicionar >>>> ' + JSON.stringify(this.amenidadesQuartoSelecionadas));
        }
        else {
            if(this.amenidadesHotelSelecionadas.length == 1) {
                this.amenidadesHotelSelecionadas = [];
            }
            // this.removerAmenidadeHotel(amenidadeEncontrada, posicaoDaAmenidade);
            this.amenidadesQuartoSelecionadas.splice(
                this.amenidadesQuartoSelecionadas.findIndex(amenidade => amenidade.codigo == amenidadeEncontrada.codigo), 
                1
            );
            console.log('amenidades selecionadas após remover >>>> ' + JSON.stringify(this.amenidadesQuartoSelecionadas));
        }

        // this.dispararEventoDeFiltroDeHotel();
        this.publicarNoCanalDeMensagem();

        // let posicao = this.amenidadesQuartoSelecionadas.findIndex( i => i.value === 'limpar');
        // if(posicao != -1) {
        //     this.amenidadesQuartoSelecionadas.splice (posicao, 1);
        // }
    }

    alterouCategoria(event) {
        console.log('categorias disponíveis >>>> ' + JSON.stringify(this.categoriasDisponiveis));
        console.log('event.target.value >>>> ' + event.target.value);
        let posicao = this.categoriasDisponiveis.findIndex(categoria => categoria.codigo == event.target.value);
        console.log('posição >>>> ' + posicao);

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
                    this.categoriaMaxSelecionada.findIndex(categoria => categoria.codigo == categoriaEncontrada.codigo), 
                    1
                );
            }
        }

        this.publicarNoCanalDeMensagem();
    }

    alterouRegimeAlimentacao(event) {
        let posicao = this.regimesDeAlimentacaoDisponiveis.findIndex(regime => regime.codigo == event.target.value);
        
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
                    this.regimesDeAlimentacaoSelecionados.findIndex(codigo => codigo == regimeEncontrado.codigo), 
                    1
                );
            }
        }

        console.log('Regimes de alimentação selecionados >>>> ' + this.regimesDeAlimentacaoSelecionados);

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

    /* atribuirAmenidadeQuarto(event) {
        const item = this.amenidadesQuartoSelecionadas.findIndex(object => object.value == 'limpar');
        if(item != -1) {
            this.amenidadesQuartoSelecionadas[item].splice[item,1];
        }

        this.amenidadesQuartoDisponivel.filter( amenidade =>{
            if(amenidade.label == event.target.label) {
                const index = this.amenidadesQuartoSelecionadas.findIndex(object => object.label === event.target.label);
                if(this.checkBoxNaoFoiSelecionada(index)) {
                    amenidade.check = true;
                    this.amenidadesQuartoSelecionadas.push(amenidade);
                }
            }
        })
    } */


    /* removerAmenidadeQuarto(event) {
        let posicao = this.amenidadesQuartoSelecionadas.findIndex( i => i.label === event.target.label);
        this.amenidadesQuartoSelecionadas.splice(posicao, 1);

        this.amenidadesQuartoDisponivel.forEach(element => {
            if(element.label == event.target.label){
                element.check = false;
            }
        });
        this.amenidadesQuartoChecked = this.amenidadesQuartoDisponivel;

        if(this.amenidadesQuartoSelecionadas.length == 0) {
            this.amenidadesQuartoSelecionadas.push({ value: 'limpar' , objeto:'amenidadeQuarto'});
        }
    } */

    /* obterAssinaturasAtivas() {
        this.loadSpinner = true;
        obterAssinaturasAtivas({Id : this.idDoCaso})
        .then(result => {
        this.assinaturasAtivas = result;
            this.atribuirAssinaturasAtivasAsCategorias();
        })
        .catch(error => {
            toastErro('Erro inesperado', this, error);
        });
    } */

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

        console.log('Array de categorias disponíveis com as assinaturas>>> ' + JSON.stringify(this.categoriasDisponiveis));
    }

    obterAssinaturasAtivas() {
        this.loadSpinner = true;
        obterAssinaturasAtivas({Id : this.idDoCaso})
        .then(result => {
            this.assinaturasAtivas = result;
            console.log('Assinaturas ativas >>>> ' + JSON.stringify(this.assinaturasAtivas));
            this.atribuirAssinaturasAtivasAsCategorias();
        })
        .catch(error => {
            toastErro('Erro inesperado', this, error);
        }).finally(() => {
            this.loadSpinner = false;
        });
    }

    /* alterouCategoria(event) {
        if(this.selecionouFiltro(event)){
            this.atribuirCategoriaFiltrada(event);
        }
        else {
            var index = this.categoriasSelecionadas.findIndex( i => i.label === event.target.label);
            this.categoriasSelecionadas[index].check = false;

            this.categoriasSelecionadas.splice(index, 1);
        }
        this.filtroCategoriaMaximaSelecionada();
        // this.dispararEventoDeFiltroDeHotel();
        this.categoriaFoiAlterada = true;
        this.publicarNoCanalDeMensagem();
        
        let posicao = this.categoriaMaxSelecionada.findIndex( i => i.value === 'limpar');
        if(posicao != -1) {
            this.categoriaMaxSelecionada.splice(posicao, 1);
        }

        this.categoriaFoiAlterada = false;
    } */

    /* filtroCategoriaMaximaSelecionada(){
        console.log('Gabriel >>>> Entrou no método');
        const ordem = this.categoriasSelecionadas.map(object => {
            return object.ordemClassificação;
          });
        if (ordem.length == 0){
            this.categoriaMaxSelecionada = [];
            this.categoriaMaxSelecionada.push({ value: 'limpar' , objeto:'categoriaHotel'});
        }else{
            this.categoriaMaxSelecionada = [];
            let maxOrdem = Math.max(...ordem);
            console.log('maxOrdem ' + maxOrdem);
            this.categoriasSelecionadas.filter( categoriaMax => {
                if(categoriaMax.ordemClassificação == maxOrdem){
                    this.categoriaMaxSelecionada.push(categoriaMax);
                    console.log('this.categoriaMaxSelecionada ' + JSON.stringify(this.categoriaMaxSelecionada));
                }
            })
        }
    } */

   /*  atribuirCategoriaFiltrada(event){
        this.categoriasDisponiveis.filter( categoria =>{
            if(categoria.label == event.target.label) {
                const index = this.categoriasSelecionadas.findIndex(object => object.label === categoria.label);
                if (this.checkBoxNaoFoiSelecionada(index)) {
                    categoria.check = true;
                    this.categoriasSelecionadas.push(categoria);
                }
            }
        })
    } */

    /* alterouRegimeAlimentacao(event) {
        if(this.selecionouFiltro(event)){
            this.adicionaElementoFiltro(event);
        }else{
            this.removeElementoFiltro(event);
        }
        this.dispararEventoDeFiltroDeHotel();

        let posicao = this.regimesDeAlimentacaoSelecionados.findIndex( i => i.value === 'limpar');
        if(posicao != -1) {
            this.regimesDeAlimentacaoSelecionados.splice(posicao, 1);
        }
    } */

    adicionaElementoFiltro(event){
        this.regimeAlimentacaoChecked = this.regimesDeAlimentacaoDisponiveis.filter( keyAlimentacao =>{
            if(keyAlimentacao.label == event.target.label) {
                const posicao = this.regimesDeAlimentacaoSelecionados.findIndex(object => object.label === keyAlimentacao.label);
                if (posicao === -1) {
                    if(keyAlimentacao.label=='Pensão completa'){keyAlimentacao.label='Pensão Completa';}
                    this.regimesDeAlimentacaoSelecionados.push(keyAlimentacao);
                }
                keyAlimentacao.check = true;
                return keyAlimentacao;
            }
        })
    }

    removeElementoFiltro(event){
        let posicao = this.regimesDeAlimentacaoSelecionados.findIndex( i => i.label === event.target.label);
        this.regimesDeAlimentacaoSelecionados.splice(posicao, 1);

        this.regimesDeAlimentacaoDisponiveis.forEach(element => {
            element.check = false;
        });
        this.regimeAlimentacaoChecked = this.regimesDeAlimentacaoDisponiveis;
        this.regimesDeAlimentacaoSelecionados.push({ value: 'limpar' , objeto:'regimeAlimentacao'});
    }

    carregarFiltros() {
        obterListaDeFiltros({id : this.idDoCaso})
        .then(result => {
            this.regimesDeAlimentacaoDisponiveis = result.regimesDeAlimentacao;
            this.categoriasDisponiveis = result.produtos;
            this.assinaturasAtivas = result.assinaturas;

            console.log('regimesDeAlimentacaoDisponiveis >>>> ' + JSON.stringify(this.regimesDeAlimentacaoDisponiveis));

            this.atribuirAssinaturasAtivasAsCategorias();
        })
        .catch(error => {
            toastErro('Erro inesperado', this, error);
        })
        .finally(() => {
            this.loadSpinner = false;
        });
    }

    /* obterCategoriasDisponiveis(){
        obterCategoriasDisponiveis()
        .then(result => {
            // this.montarObjetosParaCheckBoxCategoria(result); //passei a lógica pro backend
            this.categoriasDisponiveis = result;
            console.log('Array de categorias disponíveis >>> ' + JSON.stringify(this.categoriasDisponiveis));
        })
        .catch(error => {
            toastErro('Erro inesperado', this, error);
        })
        .finally(() => {
            this.loadSpinner = false;
        });
    } */

    /* montarObjetosParaCheckBoxCategoria(result) {
        let ultimaOrdem = 0;
        for(let categoriaProduto of result) {
            let categoria = {};
            categoria.label = categoriaProduto.Name;
            categoria.value = categoriaProduto.ProductCode-1;
            categoria.ordemClassificação = categoriaProduto.SBQQ__SortOrder__c;
            categoria.objeto = 'categoriaHotel';
            categoria.check = false;

            ultimaOrdem +=1;
            this.arrayCategoriasDisponiveis.push(categoria);
        }

        this.arrayCategoriasDisponiveis.push(this.categoriaFlex(ultimaOrdem));

    } */

    /* categoriaFlex(ultimaOrdem) {
        return {label: 'Flex ', value: 'FLEX', ordemClassificação: (ultimaOrdem+1), objeto: 'categoriaHotel', check: false};
    } */

    selecionouFiltro(event){
        return event.target.checked;
    }

    checkBoxNaoFoiSelecionada(index){
        return index === -1;
    }

    dispararEventoDeFiltroDeHotel() {
        const eventoDeFiltroDeCategoriaHotel = new CustomEvent('filtrosselecionados', {
            detail: {
                categoriasSelecionadas: this.categoriaMaxSelecionada,
                regimesDeAlimentacaoSelecionados: this.regimesDeAlimentacaoSelecionados,
                amenidadesHotelSelecionadas : this.amenidadesHotelSelecionadas,
                amenidadesQuartoSelecionadas : this.amenidadesQuartoSelecionadas,
            }
        });
        this.dispatchEvent(eventoDeFiltroDeCategoriaHotel);
    }
}