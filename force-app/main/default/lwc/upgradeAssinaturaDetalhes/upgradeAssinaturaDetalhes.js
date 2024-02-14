import { LightningElement, api } from 'lwc';

import txtCabecalho1UpgradeDetalhes from'@salesforce/label/c.txtCabecalho1UpgradeDetalhes';
import txtCabecalho2UpgradeDetalhes from'@salesforce/label/c.txtCabecalho2UpgradeDetalhes';
import txtCabecalho3UpgradeDetalhes from'@salesforce/label/c.txtCabecalho3UpgradeDetalhes';
import txtToolTipCabecalho1UpgradeDetalhes from'@salesforce/label/c.txtToolTipCabecalho1UpgradeDetalhes';
import txtToolTipCabecalho2UpgradeDetalhes from'@salesforce/label/c.txtToolTipCabecalho2UpgradeDetalhes';
import txtTooltipCabecalho3UpgradeDetalhes from'@salesforce/label/c.txtTooltipCabecalho3UpgradeDetalhes';
import txtRodapeAtencaoUpgradeDetalhes from'@salesforce/label/c.txtRodapeAtencaoUpgradeDetalhes';

export default class UpgradeAssinaturaDetalhes extends LightningElement {
    @api upgradeAssinaturaModel;
    @api assinaturaSelecionada;

    labels = {
        txtCabecalho1UpgradeDetalhes,
        txtCabecalho2UpgradeDetalhes,
        txtCabecalho3UpgradeDetalhes,
        txtToolTipCabecalho1UpgradeDetalhes,
        txtToolTipCabecalho2UpgradeDetalhes,
        txtTooltipCabecalho3UpgradeDetalhes,
        txtRodapeAtencaoUpgradeDetalhes
    }

    get mostrarCredito() {
        return this.upgradeAssinaturaModel.credito;
    }

    get ciclos() {
        return this.upgradeAssinaturaModel.cicloAtual + ' / ' + this.upgradeAssinaturaModel.totalCiclos;
    }

    get ciclosNovoPlano() {
        let totalCiclosNovoPlano = this.upgradeAssinaturaModel.totalCiclos - this.upgradeAssinaturaModel.cicloAtual;
        return '0 / ' + totalCiclosNovoPlano;
    }

    get dataValidade() {
        let dateParts = this.assinaturaSelecionada.SBQQ__EndDate__c.split('-');
        return dateParts[2] + '/' + dateParts[1] + '/' + dateParts[0];
    }

    get diariasRestantesContratadasDoPlanoAtual() {
        return this.assinaturaSelecionada.SBQQ__Quantity__c - this.assinaturaSelecionada.DiariasNaoUtilizadas__c;
    }

    get quantidadeDiariasRenovacao() {
        return this.assinaturaSelecionada.SBQQ__RenewalQuantity__c ? this.assinaturaSelecionada.SBQQ__RenewalQuantity__c : this.assinaturaSelecionada.SBQQ__Quantity__c;
    }
}