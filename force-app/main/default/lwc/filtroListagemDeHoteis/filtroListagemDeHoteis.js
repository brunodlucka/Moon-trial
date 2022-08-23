import { LightningElement, api, track } from 'lwc';
import { toastErro, toastAviso } from 'c/showToast';
import obterAssinaturasAtivas from '@salesforce/apex/FiltroHotelController.obterAssinaturasAtivas';

export default class FiltroListagemDeHoteis extends LightningElement {
    categoriasSelecionadas = [];
    categoriaMaxSelecionada = [];
    @track assinaturasAtivas = [];
    @api idDoCaso;
    @track loadSpinner = false;
    regimeAlimentacaoSelecionadas =[];
    @track regimeAlimentacaoChecked = [];

    @track arrayRegimeAlimentacaoDisponivel = [
        { label: 'Café da manhã'       , value: '3' , objeto:'regimeAlimentacao', check: false},
        { label: 'Meia pensão - almoço', value: '12', objeto:'regimeAlimentacao', check: false},
        { label: 'Meia pensão - jantar', value: '12', objeto:'regimeAlimentacao', check: false},
        { label: 'Pensão completa'     , value: '10', objeto:'regimeAlimentacao', check: false},
        { label: 'All inclusive'       , value: '1' , objeto:'regimeAlimentacao', check: false},
    ]

    @track categoriasDisponiveis = [
        { label: 'Básico Duplo', value: 'BASICODUPLO', ordemClassificação: 0, objeto: 'categoriaHotel', check: false},
        { label: 'Básico Triplo', value: 'BASICOTRIPLO', ordemClassificação: 1, objeto: 'categoriaHotel', check: false},
        { label: 'Completo Duplo', value: 'COMPLETODUPLO', ordemClassificação: 2, objeto: 'categoriaHotel', check: false},
        { label: 'Completo Triplo', value: 'COMPLETOTRIPLO', ordemClassificação: 3, objeto: 'categoriaHotel', check: false},
        { label: 'Ideal Duplo', value: 'IDEALDUPLO', ordemClassificação: 4, objeto: 'categoriaHotel', check: false},
        { label: 'Ideal Triplo', value: 'IDEALTRIPLO', ordemClassificação: 5, objeto: 'categoriaHotel', check: false},
        { label: 'Exclusivo Duplo', value: 'EXCLUSIVODUPLO', ordemClassificação: 6, objeto: 'categoriaHotel', check: false},
        { label: 'Exclusivo Triplo', value: 'EXCLUSIVOTRIPLO', ordemClassificação: 7, objeto: 'categoriaHotel', check: false},
        { label: 'Requinte Duplo', value: 'REQUINTEDUPLO', ordemClassificação: 8, objeto: 'categoriaHotel', check: false},
        { label: 'Requinte Triplo', value: 'REQUINTETRIPLO', ordemClassificação: 9, objeto: 'categoriaHotel', check: false},
        { label: 'Plus Duplo', value: 'PLUSDUPLO', ordemClassificação: 10, objeto: 'categoriaHotel', check: false},
        { label: 'Plus Triplo', value: 'PLUSTRIPLO', ordemClassificação: 11, objeto: 'categoriaHotel', check: false},
        { label: 'Black Duplo', value: 'BLACKDUPLO', ordemClassificação: 12, objeto: 'categoriaHotel', check: false},
        { label: 'Black Triplo', value: 'BLACKTRIPLO', ordemClassificação: 13, objeto: 'categoriaHotel', check: false},
        { label: 'Flex ', value: 'FLEX', ordemClassificação: 14, objeto: 'categoriaHotel', check: false},
    ]

    connectedCallback(){
        this.obterAssinaturasAtivas();
        this.regimeAlimentacaoChecked = this.arrayRegimeAlimentacaoDisponivel;
    }

    @api limpar() {
        this.categoriasDisponiveis.forEach( categoria => {
            categoria.check = false;
        })
        this.categoriaMaxSelecionada = [];
        this.categoriasSelecionadas = [];
        console.log('CATEGORIAS LIMPAS : ' + JSON.stringify(this.categoriasDisponiveis));

        this.arrayRegimeAlimentacaoDisponivel.forEach( regimeAlimentacao => {
            regimeAlimentacao.check = false;
        })
        this.regimeAlimentacaoChecked = this.arrayRegimeAlimentacaoDisponivel;
        this.regimeAlimentacaoSelecionadas = [];
        console.log('CATEGORIAS LIMPAS : ' + JSON.stringify(this.regimeAlimentacaoSelecionadas));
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
        //console.log('atribuirAssinaturasAtivasAsCategorias ' + JSON.stringify(this.categoriasDisponiveis));

    }

    obterAssinaturasAtivas() {
        this.loadSpinner = true;
        obterAssinaturasAtivas({Id : this.idDoCaso})
        .then(result => {
        this.assinaturasAtivas = result;
            console.log('assinaturasAtivas ' + JSON.stringify(this.assinaturasAtivas));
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
            console.log('atribuirCategoriaFiltrada')
            this.atribuirCategoriaFiltrada(event);
        }
        else {
            var index = this.categoriasSelecionadas.findIndex( i => i.label === event.target.label);
            this.categoriasSelecionadas[index].check = false;

            this.categoriasSelecionadas.splice(index, 1);
        }
        this.filtroCategoriaMaximaSelecionada();
        this.dispararEventoDeFiltroDeCategoriaHotel();

        let posicao = this.categoriaMaxSelecionada.findIndex( i => i.value === 'limpar');
        this.categoriaMaxSelecionada.splice(posicao, 1);   

    }

    filtroCategoriaMaximaSelecionada(){
        const ordem = this.categoriasSelecionadas.map(object => {
            return object.ordemClassificação;
          });
        console.log('ordem ' + JSON.stringify(ordem));
        if (ordem.length == 0){
            this.categoriaMaxSelecionada = [];
            this.categoriaMaxSelecionada.push({ value: 'limpar' , objeto:'categoriaHotel'});            
        }else{
            this.categoriaMaxSelecionada = [];
            const maxOrdem = Math.max(...ordem);
            this.categoriasSelecionadas.filter( categoriaMax => {
                if(categoriaMax.ordemClassificação === maxOrdem){
                    this.categoriaMaxSelecionada.push(categoriaMax);
                }
            })
        }
        console.log('MaxCategoria ' + JSON.stringify(this.categoriaMaxSelecionada));
    }

    selecionouFiltro(event){
        return event.target.checked;
    }

    atribuirCategoriaFiltrada(event){
        this.categoriasDisponiveis.filter( categoria =>{
            if(categoria.label == event.target.label) {
                const index = this.categoriasSelecionadas.findIndex(object => object.label === categoria.label);
                if (this.categoriaNaoFoiSelacionada(index)) {
                    console.log('categoriaNaoFoiSelacionada')
                    categoria.check = true;
                    this.categoriasSelecionadas.push(categoria);
                }
            }
        })
    }

    categoriaNaoFoiSelacionada(index){
        return index === -1;
    }

    dispararEventoDeFiltroDeCategoriaHotel() {
        const eventoDeFiltroDeCategoriaHotel = new CustomEvent('filtrocategoriahotel', {
            detail: {
                categoriasSelecionadas: this.categoriaMaxSelecionada,
                regimeAlimentacaoSelecionadas: this.regimeAlimentacaoSelecionadas,
            }
        });

        this.dispatchEvent(eventoDeFiltroDeCategoriaHotel);
    }


    activeSections = [];
    activeSectionsMessage = '';

    handleSectionToggle(event) {
        const openSections = event.detail.openSections;

        if (openSections.length === 0) {
            this.activeSectionsMessage = 'All sections are closed';
        } else {
            this.activeSectionsMessage =
                'Open sections: ' + openSections.join(', ');
        }
    }

 
    selecionouFiltro(event){
        return event.target.checked;
    }

    alterouRegimeAlimentacao(event) {
        console.log('ENTROU NO alterouRegimeAlimentacao');
        if(this.selecionouFiltro(event)){
            this.adicionaElementoFiltro(event);
        }else{
            this.removeElementoFiltro(event);
        }
        this.dispararEventoDeFiltroDeRegimeAlimentacao();
    }
    
    adicionaElementoFiltro(event){
        this.regimeAlimentacaoChecked = this.arrayRegimeAlimentacaoDisponivel.filter( keyAlimentacao =>{
            if(keyAlimentacao.label == event.target.label) {
                const posicao = this.regimeAlimentacaoSelecionadas.findIndex(object => object.label === keyAlimentacao.label);
                if (posicao === -1) {
                    this.regimeAlimentacaoSelecionadas.push(keyAlimentacao);
                    console.log('adicionaElementoFiltro: ' +  JSON.stringify(this.regimeAlimentacaoSelecionadas));
                }
                keyAlimentacao.check = true;
                return keyAlimentacao;
            }
        })
    }

    removeElementoFiltro(event){
        let posicao = this.regimeAlimentacaoSelecionadas.findIndex( i => i.label === event.target.label);
        this.regimeAlimentacaoSelecionadas.splice(posicao, 1);
        //console.log('removeElementoFiltro: ' + JSON.stringify(this.regimeAlimentacaoSelecionadas));

        this.arrayRegimeAlimentacaoDisponivel.forEach(element => {
            element.check = false;
        });
        this.regimeAlimentacaoChecked = this.arrayRegimeAlimentacaoDisponivel;    
        
        this.regimeAlimentacaoSelecionadas.push({ value: 'limpar' , objeto:'regimeAlimentacao'});
    }

    dispararEventoDeFiltroDeRegimeAlimentacao() {
        const eventoDeFiltroDeRegimeAlimentacao = new CustomEvent('filtroregimealimentacao', {
            detail: {
                regimeAlimentacaoSelecionadas: this.regimeAlimentacaoSelecionadas,
                categoriasSelecionadas: this.categoriaMaxSelecionada,
            }
        });

        this.dispatchEvent(eventoDeFiltroDeRegimeAlimentacao);

        let posicao = this.regimeAlimentacaoSelecionadas.findIndex( i => i.value === 'limpar');
        this.regimeAlimentacaoSelecionadas.splice(posicao, 1);

    }

    activeSections = [];
    activeSectionsMessage = '';

    handleSectionToggle(event) {
        const openSections = event.detail.openSections;

        if (openSections.length === 0) {
            this.activeSectionsMessage = 'All sections are closed';
        } else {
            this.activeSectionsMessage =
                'Open sections: ' + openSections.join(', ');
        }
    }    
}