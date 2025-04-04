import { api, LightningElement, track } from 'lwc';
import URL_Site from '@salesforce/label/c.URLNovoSite';
import imagem_Site from '@salesforce/resourceUrl/imagemPopUpSiteComunidade';

export default class ModalNovoSiteComunidade extends LightningElement {

    @track exibirImagemNovoSite = false;
    @track URLSite = URL_Site;
    @track imagemSite = imagem_Site;

    async connectedCallback() {
        if (!sessionStorage.getItem('popupExibido')) {
            this.exibirImagemNovoSite = true;
            sessionStorage.setItem('popupExibido', 'true');
        }
    }

    closeModalNovoSiteOnclick() {
        this.exibirImagemNovoSite = false;
    }

}