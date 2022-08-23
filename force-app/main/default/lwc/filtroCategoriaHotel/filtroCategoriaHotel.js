import { LightningElement } from 'lwc';

export default class FiltroCategoriaHotel extends LightningElement {
    usuarioLogadoComAssinaturaAtiva = true; //se assinaturasAtivas != null // ou transformar em um getter
    values = [];
    categoriasSelecionadas =[];
    assinaturasSelecionadas =[];
    assinaturasAtivas = [ {label: 'Básico', value:'BASICO'}];

    categoriasDisponiveis = [
        { label: 'Básico', value: 'BASICO'},
        { label: 'Completo', value: 'COMPLETO' },
        { label: 'Ideal ', value: 'IDEAL' },
        { label: 'Exclusivo ', value: 'EXCLUSIVO' },
        { label: 'Requinte ', value: 'REQUINTE' },
        { label: 'Plus ', value: 'PLUS' },
        { label: 'Black ', value: 'BLACK' },
        { label: 'Flex ', value: 'FLEX' },
    ]

    get minhasAssinaturasAtivas() {
        return this.assinaturasAtivas;
  }

    get categoriasDeHoteis() {
        return this.categoriasDisponiveis;
    }

    get selectedValues() {
        return this.categoriasSelecionadas.join(',');
    }

    minhaAssinaturaMudou(event) {
        this.assinaturasSelecionadas = event.detail.value;
    }

    alterouCategoria(event) {
        this.categoriasSelecionadas = event.detail.value;
        console.log(JSON.stringify(this.todasCategorias));
    }

    get todasCategorias() {
        return [
            ...this.categoriasSelecionadas, 
            ...this.assinaturasSelecionadas,
        ]
    }
}