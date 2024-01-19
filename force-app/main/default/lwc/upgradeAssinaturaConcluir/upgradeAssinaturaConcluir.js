import { LightningElement, api } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';  
import txtUpgradePlanoConcluidoAnaliseCredito from'@salesforce/label/c.txtUpgradePlanoConcluidoAnaliseCredito';
import txtUpgradePlanoConcluidoFechadoGanho from'@salesforce/label/c.txtUpgradePlanoConcluidoFechadoGanho';
import txtUpgradePlanoConcluidoErro from'@salesforce/label/c.txtUpgradePlanoConcluidoErro';

export default class UpgradeAssinaturaConcluir extends NavigationMixin(LightningElement) {
    @api retornoApi;

    get classeTexto() {
        return this.retornoApi == 'ERRO' ? 'text-align: center; color: red;' : 'text-align: center;'
    }

    get mensagemTexto() {
        switch (this.retornoApi) {
            case 'FECHADO_GANHO':
                return txtUpgradePlanoConcluidoFechadoGanho;
            case 'ANALISE_CREDITO':
                return txtUpgradePlanoConcluidoAnaliseCredito;
            default:
                return txtUpgradePlanoConcluidoErro;
        }
    }

    concluirClickHandler() {
        this[NavigationMixin.Navigate]({
            type: 'standard__namedPage',
            attributes: {
                pageName: 'home'
            },
        });
    }
}