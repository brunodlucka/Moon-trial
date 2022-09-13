import { api, LightningElement, track } from 'lwc';
import { label  } from 'c/minhasReservasCustomLabels';
import Jigsaw from '@salesforce/schema/Account.Jigsaw';

export default class ListarMinhasReservasOmnibees extends LightningElement {
    @api minhasReservas;
    @track labels = label;
    @track numeroReserva;
    
    handleClick(event) {
        this.numeroReserva = event.target.dataset.reserva;
        console.log('minhasReservas ' + JSON.stringify(this.minhasReservas));
        console.log('Chamar modal!');
        this.dispararEventoDeSelecaoDeReserva();
    }

    dispararEventoDeSelecaoDeReserva() {
        const eventoDeSelecaoDeReserva = new CustomEvent('consultarreserva', {
            detail: {
                numeroReserva: this.numeroReserva
            }
        });

        this.dispatchEvent(eventoDeSelecaoDeReserva);
    }
}