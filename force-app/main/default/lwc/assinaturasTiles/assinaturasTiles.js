import { LightningElement, api, track } from 'lwc';
import { FlowNavigationBackEvent, FlowNavigationNextEvent } from 'lightning/flowSupport';

export default class AssinaturasTiles extends LightningElement {
    @api recList;
    @api assinaturaSelecionada;

    @track assinaturasList = [];

    get desabilitarBotaoAvancar() {
        return !this.assinaturaSelecionada;
    }

    get ocultarBotaoAnterior() {
        return window.location.pathname.includes('/upgrade-plano');
    }

    connectedCallback() {
        this.assinaturasList = this.recList.map((item) => {
            let dataInicioParts = item.SBQQ__StartDate__c.split('-');
            let dataFimParts = item.SBQQ__EndDate__c.split('-');

            let dataInicio = dataInicioParts[2] + '/' + dataInicioParts[1] + '/' + dataInicioParts[0];
            let dataFim = dataFimParts[2] + '/' + dataFimParts[1] + '/' + dataFimParts[0];

            return {
                ...item,
                dataInicio,
                dataFim
            }
        });
    }

    tileSelectHandler(event) {
        let tileSelecionada = this.template.querySelector('.bordaSelecao');
        if (tileSelecionada) {
            tileSelecionada.classList.remove('bordaSelecao');
        }

        if (event.target.classList.contains('cardTile')) {
            event.target.classList.add('bordaSelecao');
            this.atualizarObjetoAssinaturaSelecionada(event.target.dataset.id);
        } else {
            this.localizarDivPai(event.target.parentElement);
        }
    }

    localizarDivPai(element) {
        if (element.classList.contains('cardTile')) {
            element.classList.add('bordaSelecao');
            this.atualizarObjetoAssinaturaSelecionada(element.getAttribute("data-id"));      
        } else {
            if (element.parentElement) {
                this.localizarDivPai(element.parentElement);
            }
        }
    }

    atualizarObjetoAssinaturaSelecionada(idAssinaturaSelecionada) {
        this.assinaturaSelecionada = this.recList.filter((item) => item.Id == idAssinaturaSelecionada)[0];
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