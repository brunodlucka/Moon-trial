import { LightningElement, api, track } from 'lwc';
import { toastErro, toastAviso } from 'c/showToast';
import obterAssinaturasAtivas from '@salesforce/apex/FiltroHotelController.obterAssinaturasAtivas';
import obterCategoriasDisponiveis from'@salesforce/apex/FiltroHotelController.obterProdutosMontreal';
import FORM_FACTOR from '@salesforce/client/formFactor';

export default class FiltroListagemDeHoteis extends LightningElement {
    @track assinaturasAtivas = [];
    @api idDoCaso;
    @api hoteis =[];
    @track loadSpinner = false;
    @api mostrarfiltros;
    activeSections = ['A', 'B', 'C', 'D'];

    regimeAlimentacaoSelecionadas =[];
    @track regimeAlimentacaoChecked = [];
    @track arrayRegimeAlimentacaoDisponivel = [];
    @track arrayCategoriasDisponiveis = [];

    // @track categoriasAtivasTeste =[];
    categoriasSelecionadas = [];
    categoriaMaxSelecionada = [];
    @track categoriasDisponiveis = [];

    @track amenidadesHotelDisponivel = [];
    @track amenidadesHotelSelecionadas = [];
    @track amenidadesHotelChecked = [];

    @track amenidadesQuartoDisponivel = [];
    @track amenidadesQuartoSelecionadas = [];
    @track amenidadesQuartoChecked = [];

    connectedCallback(){
        this.carregarRegimeAlimentacaoDosHoteis();
        this.montarSetDeAmenidadesQuartoEHotelDisponivel();
        this.obterAssinaturasAtivas();
        this.obterCategoriasDisponiveis();
        this.verificarTipoDeTela();
        this.definirRegimeDeAlimentacao(this.arrayRegimeAlimentacaoDisponivel);
        this.definirCategoriasDisponiveis(this.arrayCategoriasDisponiveis);

        console.log('GABRIEL >>>> Categorias disponíveis >>>> ' + JSON.stringify(this.categoriasDisponiveis));
        console.log('GABRIEL >>>> Regimes de alimentação >>>> ' + JSON.stringify(this.regimeAlimentacaoChecked));
        console.log('GABRIEL >>>> Amenidades do hotel >>>> ' + JSON.stringify(this.amenidadesHotelChecked));
        console.log('GABRIEL >>>> Amenidades dos quartos >>>> ' + JSON.stringify(this.amenidadesQuartoChecked));
    }

    @api recarregar(hoteis) {
        this.limparInformacoes();
        this.definirHoteis(hoteis);
        console.log('GABRIEL >>>> Hoteis no método recarregar do componente de filtros >>>> ' + JSON.stringify(this.hoteis));
        this.carregarRegimeAlimentacaoDosHoteis();
        this.montarSetDeAmenidadesQuartoEHotelDisponivel();
        this.definirRegimeDeAlimentacao(this.arrayRegimeAlimentacaoDisponivel);
        this.definirCategoriasDisponiveis(this.arrayCategoriasDisponiveis);
    }

    @api incrementar(hoteis) {
        this.incrementarHoteis(hoteis);
        console.log('GABRIEL >>>> Hoteis no método incrementar do componente de filtros >>>> ' + JSON.stringify(this.hoteis));
        this.carregarRegimeAlimentacaoDosHoteis();
        this.montarSetDeAmenidadesQuartoEHotelDisponivel();
        this.definirRegimeDeAlimentacao(this.arrayRegimeAlimentacaoDisponivel);
        this.definirCategoriasDisponiveis(this.arrayCategoriasDisponiveis);
    }

    definirHoteis(hoteis) {
        this.hoteis = hoteis;
    }

    incrementarHoteis(hoteis) {
        this.hoteis = [
            ... this.hoteis,
            ... hoteis
        ];
    }

    definirRegimeDeAlimentacao(regimeAlimentacao) {
        this.regimeAlimentacaoChecked = regimeAlimentacao;
    }

    definirCategoriasDisponiveis(categoriasDisponiveis) {
        this.categoriasDisponiveis = categoriasDisponiveis;
    }

    limparInformacoes() {
        this.hoteis = [];

        this.categoriasSelecionadas = [];
        this.categoriaMaxSelecionada = [];
        this.categoriasDisponiveis = [];

        this.regimeAlimentacaoSelecionadas = [];
        this.arrayRegimeAlimentacaoDisponivel = [];
        this.regimeAlimentacaoChecked = [];

        this.amenidadesHotelDisponivel = [];
        this.amenidadesHotelSelecionadas = [];
        this.amenidadesHotelChecked = [];
        this.amenidadesQuartoChecked = [];

        this.amenidadesQuartoDisponivel = [];
        this.amenidadesQuartoSelecionadas = [];
        this.amenidadesQuartoChecked = [];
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

    @api limpar() {
        this.categoriasDisponiveis.forEach( categoria => {
            categoria.check = false;
        })
        this.categoriaMaxSelecionada = [];
        this.categoriasSelecionadas = [];

        this.arrayRegimeAlimentacaoDisponivel.forEach( regimeAlimentacao => {
            regimeAlimentacao.check = false;
        })
        this.regimeAlimentacaoChecked = this.arrayRegimeAlimentacaoDisponivel;
        this.regimeAlimentacaoSelecionadas = [];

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
        this.arrayRegimeAlimentacaoDisponivel = arrayRegimeAlimentacao.sort();
    }

    novoRegimeAlimentacao(RegimeAlimentacao, Codigo) {
        let regimeAlimentacao = { label: RegimeAlimentacao,
                                  value: Codigo ,
                                  objeto:'regimeAlimentacao',
                                  check: false}

        return regimeAlimentacao;
    }

    montarSetDeAmenidadesQuartoEHotelDisponivel() {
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
    }

    montarObjetosParaCheckBoxAmenidades(setAmHotel, setAmQuarto) {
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

    alterouAmenidadeHotel(event) {
        if(this.selecionouFiltro(event)){
            this.atribuirAmenidadeHotel(event);
        }
        else {
            this.removerAmenidadeHotel(event);
        }
        this.dispararEventoDeFiltroDeHotel();

        let posicao = this.amenidadesHotelSelecionadas.findIndex( i => i.value === 'limpar');
        if(posicao != -1) {
            this.amenidadesHotelSelecionadas.splice(posicao, 1);
        }
    }

    atribuirAmenidadeHotel(event) {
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
    }

    removerAmenidadeHotel(event) {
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
    }

    alterouAmenidadeQuarto(event) {
        if(this.selecionouFiltro(event)){
            this.atribuirAmenidadeQuarto(event);
        }
        else {
            this.removerAmenidadeQuarto(event);
        }
        this.dispararEventoDeFiltroDeHotel();

        let posicao = this.amenidadesQuartoSelecionadas.findIndex( i => i.value === 'limpar');
        if(posicao != -1) {
            this.amenidadesQuartoSelecionadas.splice(posicao, 1);
        }
    }

    atribuirAmenidadeQuarto(event) {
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
    }

    removerAmenidadeQuarto(event) {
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
    }

    obterAssinaturasAtivas() {
        this.loadSpinner = true;
        obterAssinaturasAtivas({Id : this.idDoCaso})
        .then(result => {
        this.assinaturasAtivas = result;
            this.atribuirAssinaturasAtivasAsCategorias();
        })
        .catch(error => {
            toastErro('Erro inesperado', this, error);
        });
    }

    atribuirAssinaturasAtivasAsCategorias(){
        this.categoriasDisponiveis.forEach( categoria => {
            categoria.assinatura = [];
            this.assinaturasAtivas.forEach( assinatura =>{
                if(assinatura.SBQQ__ProductName__c == categoria.label){
                    categoria.assinatura.push(assinatura.Name);
                }
            })
            categoria.assinatura = categoria.assinatura.join(', ');
        })
    }

    obterAssinaturasAtivas() {
        this.loadSpinner = true;
        obterAssinaturasAtivas({Id : this.idDoCaso})
        .then(result => {
        this.assinaturasAtivas = result;
            this.atribuirAssinaturasAtivasAsCategorias();
        })
        .catch(error => {
            toastErro('Erro inesperado', this, error);
        }).finally(() => {
            this.loadSpinner = false;
        });
    }

    alterouCategoria(event) {
        if(this.selecionouFiltro(event)){
            this.atribuirCategoriaFiltrada(event);
        }
        else {
            var index = this.categoriasSelecionadas.findIndex( i => i.label === event.target.label);
            this.categoriasSelecionadas[index].check = false;

            this.categoriasSelecionadas.splice(index, 1);
        }
        this.filtroCategoriaMaximaSelecionada();
        this.dispararEventoDeFiltroDeHotel();

        let posicao = this.categoriaMaxSelecionada.findIndex( i => i.value === 'limpar');
        if(posicao != -1) {
            this.categoriaMaxSelecionada.splice(posicao, 1);
        }
    }

    filtroCategoriaMaximaSelecionada(){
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
    }

    atribuirCategoriaFiltrada(event){
        this.categoriasDisponiveis.filter( categoria =>{
            if(categoria.label == event.target.label) {
                const index = this.categoriasSelecionadas.findIndex(object => object.label === categoria.label);
                if (this.checkBoxNaoFoiSelecionada(index)) {
                    categoria.check = true;
                    this.categoriasSelecionadas.push(categoria);
                }
            }
        })
    }

    alterouRegimeAlimentacao(event) {
        if(this.selecionouFiltro(event)){
            this.adicionaElementoFiltro(event);
        }else{
            this.removeElementoFiltro(event);
        }
        this.dispararEventoDeFiltroDeHotel();

        let posicao = this.regimeAlimentacaoSelecionadas.findIndex( i => i.value === 'limpar');
        if(posicao != -1) {
            this.regimeAlimentacaoSelecionadas.splice(posicao, 1);
        }
    }

    adicionaElementoFiltro(event){
        this.regimeAlimentacaoChecked = this.arrayRegimeAlimentacaoDisponivel.filter( keyAlimentacao =>{
            if(keyAlimentacao.label == event.target.label) {
                const posicao = this.regimeAlimentacaoSelecionadas.findIndex(object => object.label === keyAlimentacao.label);
                if (posicao === -1) {
                    if(keyAlimentacao.label=='Pensão completa'){keyAlimentacao.label='Pensão Completa';}
                    this.regimeAlimentacaoSelecionadas.push(keyAlimentacao);
                }
                keyAlimentacao.check = true;
                return keyAlimentacao;
            }
        })
    }

    removeElementoFiltro(event){
        let posicao = this.regimeAlimentacaoSelecionadas.findIndex( i => i.label === event.target.label);
        this.regimeAlimentacaoSelecionadas.splice(posicao, 1);

        this.arrayRegimeAlimentacaoDisponivel.forEach(element => {
            element.check = false;
        });
        this.regimeAlimentacaoChecked = this.arrayRegimeAlimentacaoDisponivel;
        this.regimeAlimentacaoSelecionadas.push({ value: 'limpar' , objeto:'regimeAlimentacao'});
    }

    obterCategoriasDisponiveis(){
        obterCategoriasDisponiveis().then(result => {
        this.montarObjetosParaCheckBoxCategoria(result);
        })
        .catch(error => {
            toastErro('Erro inesperado', this, error);
        }).finally(() => {
            this.loadSpinner = false;
        });
    }

    montarObjetosParaCheckBoxCategoria(result) {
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

    }

    categoriaFlex(ultimaOrdem) {
        return {label: 'Flex ', value: 'FLEX', ordemClassificação: (ultimaOrdem+1), objeto: 'categoriaHotel', check: false};
    }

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
                regimeAlimentacaoSelecionadas: this.regimeAlimentacaoSelecionadas,
                amenidadesHotelSelecionadas : this.amenidadesHotelSelecionadas,
                amenidadesQuartoSelecionadas : this.amenidadesQuartoSelecionadas,
            }
        });
        this.dispatchEvent(eventoDeFiltroDeCategoriaHotel);
    }
}