import { LightningElement, api } from 'lwc';
import CarecteristicasHotel from '@salesforce/label/c.SecaoCaracteristicaHotel';

export default class TelaDeDetalhesDoHotelOmnibees extends LightningElement {

    @api hotel = {};
    @api informacoesadicionaisdohotel = {};
    @api selecaoquartos = {};
    @api hospedes;
    @api checkin;
    @api checkout;
    @api idDoCaso;
    @api mostrarDetalhesDoHotelOmnibees = false;
    @api pontostotaisquartosselecionados;
    @api quartosescolhidos;
    @api camposParaPreenchimentoAutomaticoPesquisa;

    label = {
        CarecteristicasHotel
    };

    exibirTelaResgateDiariasHandler(event) {
            let objectParam = JSON.parse(event.detail);
            this.mostrarDetalhesDoHotelOmnibees = true;
            this.pontostotaisquartosselecionados = objectParam.totalPontosQuartos;
            this.quartosescolhidos = objectParam.quartosEscolhidos;
    }

    botaoMoverParaSelecaoDeQuartosFoiClicado(event) {
        let moverParaSelecaoDeQuartos = event.detail.moverParaSelecaoDeQuartos;

        if (moverParaSelecaoDeQuartos) {
            const elemento = this.template.querySelector('[data-id="listagemQuartos"]');
            const yOffset = -170; 
            const y = elemento.getBoundingClientRect().top + window.pageYOffset + yOffset;

            window.scrollTo({top: y, behavior: 'smooth'});
        }
    }

    hoteisencontrados(event) {
        this.lancareventosparacontainner(event.detail.hoteis);
    }

    lancareventosparacontainner(hoteis) {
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

    activeSections = ['A'];
    activeSectionsMessage = '';

    handleSectionToggle(event) {
        const openSections = event.detail.openSections;
        console.log('openSections ' + openSections);

        if (openSections.length === 0) {
            this.activeSectionsMessage = 'All sections are closed';
        } else {
            this.activeSectionsMessage =
                'Open sections: ' + openSections.join(', ');
        }
    }
}