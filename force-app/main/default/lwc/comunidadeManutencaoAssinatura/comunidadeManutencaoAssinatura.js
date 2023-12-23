import { LightningElement, api } from 'lwc';
import { FlowNavigationNextEvent } from 'lightning/flowSupport';

const UPGRADE = 'UPGRADE';
const ADICIONAR_DIARIAS = 'ADICIONAR_DIARIAS';

export default class ComunidadeManutencaoAssinatura extends LightningElement {
    @api tipoManutencao = '';

    upgradeClickHandler() {
        this.tipoManutencao = UPGRADE;
        this.handleGoNext();
    }

    adicionarDiariasClickHandler() {
        this.tipoManutencao = ADICIONAR_DIARIAS;
        this.handleGoNext();
    }

    handleGoNext() {
        const navigateNextEvent = new FlowNavigationNextEvent();
        this.dispatchEvent(navigateNextEvent);
    }    
}