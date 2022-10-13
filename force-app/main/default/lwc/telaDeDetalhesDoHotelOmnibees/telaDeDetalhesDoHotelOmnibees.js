import { LightningElement, api, track } from 'lwc';
import CarecteristicasHotel from '@salesforce/label/c.SecaoCaracteristicaHotel';
import isCommunity from '@salesforce/apex/AvisoInadimplenciaController.isCommunity';

export default class TelaDeDetalhesDoHotelOmnibees extends LightningElement {

    @api hotel = {};
    @api informacoesadicionaisdohotel = {};
    @api hospedes;
    @api checkin;
    @api checkout;
    @api idDoCaso;
    @track mostrarDetalhesDoHotelOmnibees = false; // US 2392210 - Benedito Reis Junior - 10/08/2022 
    @track pontostotaisquartosselecionados;
    @track quartosescolhidos;   // US 2392213 - Daniel Fehnle 19/08/2022
    @track spinner = false;
    @api camposParaPreenchimentoAutomaticoPesquisa;

    estaNaComunidade;

    label = {
        CarecteristicasHotel
    };

    connectedCallback() {
        this.verificarSeEstaNaComunidade();
    }

    async verificarSeEstaNaComunidade() {
        let estaNaComunidade = await isCommunity();
        this.estaNaComunidade = estaNaComunidade;
    }

    exibirTelaResgateDiariasHandler(event) {
            let objectParam = JSON.parse(event.detail);
            this.mostrarDetalhesDoHotelOmnibees = true;
            this.pontostotaisquartosselecionados = objectParam.totalPontosQuartos;
            this.quartosescolhidos = objectParam.quartosEscolhidos;
            console.log('SPIN ' + objectParam.spinner)
            this.spinner = false;
    }

    botaoMoverParaSelecaoDeQuartosFoiClicado(event) {
        let moverParaSelecaoDeQuartos = event.detail.moverParaSelecaoDeQuartos;

        if (moverParaSelecaoDeQuartos) {
            this.moverParaSelecaoDeQuartos();
        }
    }

    moverParaSelecaoDeQuartos() {
        const elemento = this.template.querySelector('[data-id="listagemQuartos"]');

        if(this.estaNaComunidade) {
            elemento.scrollIntoView({block: "start", behavior: "smooth"});
        }
        else {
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