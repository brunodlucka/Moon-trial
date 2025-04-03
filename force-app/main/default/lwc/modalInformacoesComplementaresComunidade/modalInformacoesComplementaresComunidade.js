import { api, LightningElement, track } from 'lwc';
import labelAmbienteSalesforce from '@salesforce/label/c.Ambiente_Salesforce';
import labelInformacoesComplementares from '@salesforce/label/c.Label_Informacoes_Complementares';
import _labelAtencao from '@salesforce/label/c.Atencao';
import informacoesComplementaresDesatualizadas from '@salesforce/apex/InformacoesComplementaresController.informacoesComplementaresDesatualizadas';
import URL_Site from '@salesforce/label/c.URLNovoSite';
import imagem_Site from '@salesforce/resourceUrl/imagemPopUpSiteComunidade';

export default class ModalInformacoesComplementaresComunidade extends LightningElement {
    
    @track informacoesComplementaresDesatualizadas = false;
    @track labelConteudo = labelInformacoesComplementares;
    @track labelAtencao = _labelAtencao;
    @track linkDadosPessoais = labelAmbienteSalesforce + 'comunidade/s/dados-pessoais';
    @track exibirImagemNovoSite = false;
    @track URLSite = URL_Site;
    @track imagemSite = imagem_Site;
    @api recordId;

    async connectedCallback() {
        this.informacoesComplementaresDesatualizadas = await informacoesComplementaresDesatualizadas();
        
        if (!sessionStorage.getItem('popupExibido') && !this.informacoesComplementaresDesatualizadas) {
            this.exibirImagemNovoSite = !this.informacoesComplementaresDesatualizadas;
            sessionStorage.setItem('popupExibido', 'true');
        }
    }

    
    closeModalOnclick() {
        this.informacoesComplementaresDesatualizadas = false;

        if (!sessionStorage.getItem('popupExibido')){
            this.exibirImagemNovoSite = true;
            sessionStorage.setItem('popupExibido', 'true');
        }

    }

    closeModalNovoSiteOnclick() {
        this.exibirImagemNovoSite = false;
    }
    
}