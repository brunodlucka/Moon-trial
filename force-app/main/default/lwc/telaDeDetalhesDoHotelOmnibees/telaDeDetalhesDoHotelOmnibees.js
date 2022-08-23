import { LightningElement, api } from 'lwc';
import { toastErro } from 'c/showToast';

export default class TelaDeDetalhesDoHotelOmnibees extends LightningElement {
    @api hoteis = [];
    @api hotel = {};
    @api informacoesadicionaisdohotel = {};
    @api selecaoquartos = {};
    @api hospedes = {};
    @api checkin;
    @api checkout;
    @api idDoCaso;

    botaoMoverParaSelecaoDeQuartosFoiClicado(event) {
        let moverParaSelecaoDeQuartos = event.detail.moverParaSelecaoDeQuartos;

        if (moverParaSelecaoDeQuartos) {
            /*const elemento = this.template.querySelector('[data-id="listagemQuartos"]');
            const yOffset = -130; 
            const y = elemento.getBoundingClientRect().top + window.pageYOffset + yOffset;

            window.scrollTo({top: y, behavior: 'smooth'});*/

            // id do elemento preto da US
            this.template.querySelector('[data-id="selecionar-Quartos"]').scrollIntoView({
                behavior: "smooth",
                block: "start"
            });

        }
    }

    hoteisencontrados(event) {
        console.log('a tela ouviu');
        console.log('1' + JSON.stringify(event.detail.hoteis));
        console.log('2' + JSON.stringify(event.detail.destino));
        console.log('3' + JSON.stringify(event.detail.quartos));
        console.log('4' + JSON.stringify(event.detail.dataDeCheckIn));
        console.log('5' + JSON.stringify(event.detail.dataDeCheckOut));
        console.log('4(2)' + event.detail.dataDeCheckIn);
        console.log('5(2)' + event.detail.dataDeCheckOut);

        this.lancareventosparacontainner(event.detail.hoteis);
    }

    lancareventosparacontainner(hoteis) {
        console.log('Disparou evento hoteis Encontrados');
        this.dispatchEvent(new CustomEvent('hoteisencontrados', {
            bubbles: true,
            composed: true,
            detail: {
                hoteis,
                quartos: this.quartos,
                destino: this.destino,
                dataDeCheckIn: this.dataDeCheckIn,
                dataDeCheckOut: this.dataDeCheckOut,
            },
        }));
    }
}