import { LightningElement } from 'lwc';

export default class BotaoCarrouselDeImagens extends LightningElement {
    modalFechado = true;
    fecharModal(){
        this.modalFechado = true;
    }

    abrirModal(){
        this.modalFechado = false;
    }

}