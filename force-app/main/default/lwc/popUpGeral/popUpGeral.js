import { LightningElement, track, api } from 'lwc';
import imagem_Site from '@salesforce/resourceUrl/ModalInformativo2';

export default class ModalNovoSiteComunidade extends LightningElement {
    @track exibirImagemNovoSite = false;
    @track imagemSite = imagem_Site;

    @api startDate;       
    @api expirationDate;  
    @api redirectUrl;     

    connectedCallback() {
        const hoje = new Date();
        const inicio = this.startDate ? new Date(this.startDate) : null;
        const expira = this.expirationDate ? new Date(this.expirationDate) : null;

        let dentroPeriodo = true;

        if (inicio && hoje < inicio) {
            dentroPeriodo = false;
        }
        if (expira && hoje > expira) {
            dentroPeriodo = false;
        }

        if (dentroPeriodo && !sessionStorage.getItem('popupExibido')) {
            this.exibirImagemNovoSite = true;
            sessionStorage.setItem('popupExibido', 'true');
        }
    }

    closeModalNovoSiteOnclick(event) {
        if (event) event.stopPropagation();
        this.exibirImagemNovoSite = false;
    }

    redirecionarSite(event) {
        if (event) event.stopPropagation();
        if (this.redirectUrl) {
            window.open(this.redirectUrl, '_blank');
        }
    }
}
