import { LightningElement, track, api } from 'lwc';
import imagem_Site from '@salesforce/resourceUrl/ModalInformativo1';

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
<<<<<<< HEAD
            window.open(this.redirectUrl, '_blank');
=======
            window.location.href = this.redirectUrl;
>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65
        }
    }
}