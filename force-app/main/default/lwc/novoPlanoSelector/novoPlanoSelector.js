import { LightningElement, api, track } from 'lwc';
import { FlowNavigationBackEvent, FlowNavigationNextEvent } from 'lightning/flowSupport';

export default class NovoPlanoSelector extends LightningElement {
    @api recList;
    @api novoPlanoSelecionado;
    @api assinaturaSelecionada;

    get desabilitarBotaoAvancar() {
        return !this.novoPlanoSelecionado;
    }

    connectedCallback() {
        console.log('entrou no LWC....');
        console.log(JSON.stringify(this.recList));
    }

    tileSelectHandler(event) {
        let tileSelecionada = this.template.querySelector('.bordaSelecao');
        if (tileSelecionada) {
            tileSelecionada.classList.remove('bordaSelecao');
        }

        if (event.target.classList.contains('my-card')) {
            event.target.classList.add('bordaSelecao');
            this.atualizarObjetoNovoPlanoSelecionado(event.target.dataset.id);
        } else {
            this.localizarDivPai(event.target.parentElement);
        }
    }

    localizarDivPai(element) {
        if (element.classList.contains('my-card')) {
            element.classList.add('bordaSelecao');
            this.atualizarObjetoNovoPlanoSelecionado(element.getAttribute("data-id"));      
        } else {
            if (element.parentElement) {
                this.localizarDivPai(element.parentElement);
            }
        }
    }

    atualizarObjetoNovoPlanoSelecionado(idNovoPlanoSelecionado) {
        this.novoPlanoSelecionado = this.recList.filter((item) => item.Id == idNovoPlanoSelecionado)[0];
    }

    anteriorClickHandler() {
        const voltarEvent = new FlowNavigationBackEvent();
        this.dispatchEvent(voltarEvent);
    }

    avancarClickHandler() {
        const avancarEvent = new FlowNavigationNextEvent();
        this.dispatchEvent(avancarEvent);
    }    
}