import { LightningElement, api } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';  

import isCommunity from '@salesforce/apex/AvisoInadimplenciaController.isCommunity';
import consultarInadimplencia from '@salesforce/apex/AvisoInadimplenciaController.consultarInadimplencia';
import obterIdContratoPai from '@salesforce/apex/AvisoInadimplenciaController.obterIdContratoPai';

import txtIndicativoInadimplencia from '@salesforce/label/c.txtIndicativoInadimplencia';
import txtIndicativoInadimplenciaLink from '@salesforce/label/c.txtIndicativoInadimplenciaLink';

export default class AvisoInadimplencia extends NavigationMixin(LightningElement) {
    labels = {
        txtIndicativoInadimplencia,
        txtIndicativoInadimplenciaLink
    }

    @api
    recordId;

    possuiFaturasEmAberto = false;

    async connectedCallback(){
        //alterei
        this.possuiFaturasEmAberto = await consultarInadimplencia({'recordId' : this.recordId});
    }

    async redirecionarUsuario(){
        let comunidade = await isCommunity();
        if(comunidade){
            this.navegarParaConsultarFaturas();
        }
        else{
            this.navegarParaContratoPai();
        }
    }

    async navegarParaContratoPai(){
        let idContratoPai = await obterIdContratoPai({'recordId' : this.recordId});
        this[NavigationMixin.Navigate]({
			type: 'standard__recordPage',
			attributes: {
				recordId: idContratoPai,
				actionName: 'view'
			}
		});
    }

    navegarParaConsultarFaturas(){
        this[NavigationMixin.Navigate]({
            type: 'comm__namedPage',
            attributes: {
                pageName: 'consultar-faturas'
            }
        });
    } 
}