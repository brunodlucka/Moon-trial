import { LightningElement, track } from 'lwc';
import imagem_informativo from '@salesforce/resourceUrl/imagemPopUpInformativoUrgente';

export default class ModalDeInformativoUrgente extends LightningElement {

    @track exibirImagemInformativoUrgente = true;
    @track imagemInformativo = imagem_informativo;

    closeModalInformativoUrgenteOnclick() {
        this.exibirImagemInformativoUrgente = false;
    }

}