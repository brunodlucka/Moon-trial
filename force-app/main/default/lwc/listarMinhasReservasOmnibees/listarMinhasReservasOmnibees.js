import { api, LightningElement, track } from 'lwc';
import { label  } from 'c/minhasReservasCustomLabels';

export default class ListarMinhasReservasOmnibees extends LightningElement {
    @api minhasReservas;
    @track labels = label;
    @track numeroReserva;
    
    handleClick(event) {
        this.numeroReserva = event.target.dataset.reserva;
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