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
    pontostotaisquartosselecionados;
    quartosescolhidos;
    @api camposParaPreenchimentoAutomaticoPesquisa;
    activeSections = ['A'];
    activeSectionsMessage = '';
    estaNaComunidade;

    label = {
        CarecteristicasHotel
    };

    connectedCallback() {
        console.log('debug LB detalhes do hotel...');
        console.log(JSON.stringify(this.hotel));
        this.verificarSeEstaNaComunidade();
    }

    async verificarSeEstaNaComunidade() {
        let estaNaComunidade = await isCommunity();
        this.estaNaComunidade = estaNaComunidade;
    }

    exibirTelaResgateDiariasHandler(event) {
            let objectParam = JSON.parse(event.detail);
            this.pontostotaisquartosselecionados = objectParam.totalPontosQuartos;
            this.quartosescolhidos = objectParam.quartosEscolhidos;
            this.enviarEventoProContainer();
    }

    enviarEventoProContainer(){
        this.dispatchEvent(new CustomEvent('exibirtelaresgatediarias', {
            detail: {
                pontosTotaisQuartosSelecionados: this.pontostotaisquartosselecionados,
                quartosEscolhidos: this.quartosescolhidos
            },
        }))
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

    handleSectionToggle(event) {
        const openSections = event.detail.openSections;
        if (openSections.length === 0) {
            this.activeSectionsMessage = 'All sections are closed';
        } else {
            this.activeSectionsMessage =
                'Open sections: ' + openSections.join(', ');
        }
    }
}