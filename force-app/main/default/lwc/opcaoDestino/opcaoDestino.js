import { api, LightningElement } from 'lwc';

export default class OpcaoDestino extends LightningElement {
    @api destino;

    get isHotel(){
        return this.destino.tipoRegistro === 'Hotéis' ? true : false;
    }

    get isCidade(){
        return this.destino.tipoRegistro === 'Cidades' ? true : false;
    }
}