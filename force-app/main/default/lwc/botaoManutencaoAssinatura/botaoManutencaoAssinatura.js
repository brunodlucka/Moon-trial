import { LightningElement, api, track } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';  
import msgRedirecionarTelaManutencaoAssinatura from '@salesforce/label/c.msgRedirecionarTelaManutencaoAssinatura';
import lnkPortalManutencaoAssinatura from '@salesforce/label/c.lnkPortalManutencaoAssinatura';
import isCommunity from '@salesforce/apex/AvisoInadimplenciaController.isCommunity';
import getProtocoloId from '@salesforce/apex/AdicionarDiariaController.getProtocoloId';

export default class BotaoManutencaoAssinatura extends NavigationMixin(LightningElement) {
    ShowModal = false;
    @api recordId;
    @track disableButton;
    protocoloId;

    label = {
        msgRedirecionarTelaManutencaoAssinatura
    };

    openModal() {
        this.ShowModal = true;
    }
  
    closeModal() {
        this.ShowModal = false;
    }

    async redirecionarUsuario(){
        this.disableButton = true;
        this.closeModal();

        let comunidade = await isCommunity();

        if(comunidade){
            this.navegarParaManutencaoDeAssinatura();
        }
        else{
            this.navegarParaProtocolo();
        }
    }

    navegarParaProtocolo(){
        var recIdRedirect = this.recordId;

        getProtocoloId({ 'caseId': this.recordId}).then(result => {
            if(result.length == 18 || result.length == 15){
                recIdRedirect = result;
            }

            this[NavigationMixin.Navigate]({
                type: 'standard__recordPage',
                attributes: {
                    recordId: recIdRedirect,
                    actionName: 'view'
                }
            },
            true // substitui a página atual do browser pela página que está sendo redirecionada
            );
        })
    }

    navegarParaManutencaoDeAssinatura(){
        this[NavigationMixin.Navigate]({
            type: 'comm__namedPage',
            attributes: {
                pageName: lnkPortalManutencaoAssinatura
            }
        });
    }
}