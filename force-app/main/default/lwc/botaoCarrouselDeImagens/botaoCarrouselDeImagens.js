import { LightningElement } from 'lwc';

export default class BotaoCarrouselDeImagens extends LightningElement {
    modalFechado = true;
    fecharModal(){
        this.modalFechado = true;
    }


    abrirModal(){
        console.log(this.modalFechado);
        this.modalFechado = false;
        console.log(this.modalFechado);
    }

}