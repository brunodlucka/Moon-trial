import { LightningElement, api } from 'lwc';
import { FlowNavigationNextEvent } from 'lightning/flowSupport';

import txtInfoUpgradeManutencaoAssinatura from'@salesforce/label/c.txtInfoUpgradeManutencaoAssinatura';
import txtInfoAdicaoDiariasManutencaoAssinatura from'@salesforce/label/c.txtInfoAdicaoDiariasManutencaoAssinatura';

const UPGRADE = 'UPGRADE';
const ADICIONAR_DIARIAS = 'ADICIONAR_DIARIAS';

export default class ComunidadeManutencaoAssinatura extends LightningElement {
    @api tipoManutencao = '';

    labels = {
        txtInfoUpgradeManutencaoAssinatura,
        txtInfoAdicaoDiariasManutencaoAssinatura
    }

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