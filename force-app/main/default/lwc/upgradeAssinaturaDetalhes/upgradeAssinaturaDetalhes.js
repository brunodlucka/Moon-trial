import { LightningElement, api } from 'lwc';

export default class UpgradeAssinaturaDetalhes extends LightningElement {
    @api upgradeAssinaturaModel;
    @api assinaturaSelecionada;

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

    connectedCallback() {
        console.log('entrou no LWC...');
        console.log(JSON.stringify(this.upgradeAssinaturaModel));
    }
}