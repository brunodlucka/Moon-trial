import { LightningElement, api } from 'lwc';
import { FlowNavigationNextEvent } from 'lightning/flowSupport';

import txtInfoUpgradeManutencaoAssinatura from'@salesforce/label/c.txtInfoUpgradeManutencaoAssinatura';
import txtInfoAdicaoDiariasManutencaoAssinatura from'@salesforce/label/c.txtInfoAdicaoDiariasManutencaoAssinatura';
import txtInfoAdicionarDiariasAjustarPlano from'@salesforce/label/c.txtInfoAdicionarDiariasAjustarPlano';

const UPGRADE = 'UPGRADE';
const ADICIONAR_DIARIAS = 'ADICIONAR_DIARIAS';
const NOVO_PLANO = 'NOVO_PLANO';

export default class ComunidadeManutencaoAssinatura extends LightningElement {
    @api tipoManutencao = '';

    labels = {
        txtInfoUpgradeManutencaoAssinatura,
        txtInfoAdicaoDiariasManutencaoAssinatura,
        txtInfoAdicionarDiariasAjustarPlano
    }

    upgradeClickHandler() {
        this.tipoManutencao = UPGRADE;
        this.handleGoNext();
    }

    novoPlanoClickHandler(){
        this.tipoManutencao = NOVO_PLANO;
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