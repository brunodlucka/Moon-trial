import { api, LightningElement, track } from 'lwc';
import { label  } from 'c/minhasReservasCustomLabels';

export default class ListarMinhasReservasOmnibees extends LightningElement {
    @api minhasReservas;
    @track labels = label;
    @track numeroReserva;

    @track registrosPaginados = [];
    @track numeroDaPagina = 1;
    tamanhoPagina = 10;

    get registrosDisponiveis() {
        if (this.minhasReservas && this.minhasReservas.length > 0) {
            this.atualizarRegistrosPaginados();
            return true;
        }
        return false;
    }

    get totalPaginas() {
        return Math.ceil(this.minhasReservas.length / this.tamanhoPagina);
    }

    get anteriorDesabilitado() {
        return this.numeroDaPagina === 1;
    }

    get proximoDesabilitado() {
        return this.numeroDaPagina === this.totalPaginas;
    }
    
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

    atualizarRegistrosPaginados() {
        const inicioIndex = (this.numeroDaPagina - 1) * this.tamanhoPagina;
        const fimIndex = inicioIndex + this.tamanhoPagina;
        this.registrosPaginados = this.minhasReservas.slice(inicioIndex, fimIndex);
    }

    paginaAnterior() {
        if (this.numeroDaPagina > 1) {
            this.numeroDaPagina -= 1;
            this.atualizarRegistrosPaginados();
        }
    }

    proximaPagina() {
        if (this.numeroDaPagina < this.totalPaginas) {
            this.numeroDaPagina += 1;
            this.atualizarRegistrosPaginados();
        }
    }
}