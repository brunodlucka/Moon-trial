import { api, LightningElement, track } from 'lwc';
import labelAmbienteSalesforce from '@salesforce/label/c.Ambiente_Salesforce';
import labelInformacoesComplementares from '@salesforce/label/c.Label_Informacoes_Complementares';
import _labelAtencao from '@salesforce/label/c.Atencao';
import informacoesComplementaresDesatualizadas from '@salesforce/apex/InformacoesComplementaresController.informacoesComplementaresDesatualizadas';

export default class ModalInformacoesComplementaresComunidade extends LightningElement {
    
    @track informacoesComplementaresDesatualizadas = false;
    @track labelConteudo = labelInformacoesComplementares;
    @track labelAtencao = _labelAtencao;
    @track linkDadosPessoais = labelAmbienteSalesforce + 'comunidade/s/dados-pessoais';
    @api recordId;

    async connectedCallback() {
        console.log('------- ModalInformacoesComplementaresComunidade - connectedCallback');
        this.informacoesComplementaresDesatualizadas = await informacoesComplementaresDesatualizadas();
        console.log('------- informacoesComplementaresDesatualizadas '+ this.informacoesComplementaresDesatualizadas);
    }

    
    closeModalOnclick() {
        this.informacoesComplementaresDesatualizadas = false;
    }
    
}