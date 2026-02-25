import { LightningElement } from 'lwc';
import OnerTravelCSS from '@salesforce/label/c.OnerTravelCSS';
import OnerTravelJS from '@salesforce/label/c.OnerTravelJS';
import AgenciaViagemTextoDirecionamento from '@salesforce/label/c.AgenciaViagemTextoDirecionamento';
import AgenciaViagemTitulo from '@salesforce/label/c.AgenciaViagemTitulo';
import AgenciaViagemTextoPassagens from '@salesforce/label/c.AgenciaViagemTextoPassagens';
import AgenciaViagemTituloPassagens from '@salesforce/label/c.AgenciaViagemTituloPassagens';
import AgenciaViagemTituloAluguel from '@salesforce/label/c.AgenciaViagemTituloAluguel';
import AgenciaViagemTextoAluguel from '@salesforce/label/c.AgenciaViagemTextoAluguel';
import AgenciaViagemTituloSeguro from '@salesforce/label/c.AgenciaViagemTituloSeguro';
import AgenciaViagemTextoSeguro from '@salesforce/label/c.AgenciaViagemTextoSeguro';
import AgenciaViagemTituloTransfer from '@salesforce/label/c.AgenciaViagemTituloTransfer';
import AgenciaViagemTextoTransfer from '@salesforce/label/c.AgenciaViagemTextoTransfer';
import AgenciaViagemTituloPasseios from '@salesforce/label/c.AgenciaViagemTituloPasseios';
import AgenciaViagemTextoPasseios from '@salesforce/label/c.AgenciaViagemTextoPasseios';
import AgenciaViagemTituloCruzeiros from '@salesforce/label/c.AgenciaViagemTituloCruzeiros';
import AgenciaViagemTextoCruzeiros from '@salesforce/label/c.AgenciaViagemTextoCruzeiros';
import AgenciaViagemVivaDestino from '@salesforce/label/c.AgenciaViagemVivaDestino';
import AgenciaViagemTituloRoteiro from '@salesforce/label/c.AgenciaViagemTituloRoteiro';
import AgenciaViagemTextoRoteiro from '@salesforce/label/c.AgenciaViagemTextoRoteiro';
import AgenciaViagemFaleComEspecialista from '@salesforce/label/c.AgenciaViagemFaleComEspecialista';
import AgenciaViagemURLWhatsAgencia from '@salesforce/label/c.AgenciaViagemURLWhatsAgencia';
import IconeAviaoSVG from '@salesforce/resourceUrl/IconeAviaoSVG';
import IconeCarroSVG from '@salesforce/resourceUrl/IconeCarroSVG';
import IconeSeguroSVG from '@salesforce/resourceUrl/IconeSeguroSVG';
import IconeTransferSVG from '@salesforce/resourceUrl/IconeTransferSVG';
import IconePasseiosSVG from '@salesforce/resourceUrl/IconePasseiosSVG';
import IconeCruzeiroSVG from '@salesforce/resourceUrl/IconeCruzeiroSVG';
import { loadStyle } from 'lightning/platformResourceLoader';
import FontFacePoppins from '@salesforce/resourceUrl/FontFacePoppins';

export default class AgenciaDeViagens extends LightningElement {
    loaded = false;
    _observer;

    // Data Bindings
    textoDirecionamento = AgenciaViagemTextoDirecionamento;
    textoVivaDestino = AgenciaViagemVivaDestino;
    tituloRoteiro = AgenciaViagemTituloRoteiro;
    textoRoteiro = AgenciaViagemTextoRoteiro;
    textoFaleComEspecialista = AgenciaViagemFaleComEspecialista;
    tituloPassagens = AgenciaViagemTituloPassagens;
    textoPassagens = AgenciaViagemTextoPassagens;
    tituloAluguel = AgenciaViagemTituloAluguel;
    textoAluguel = AgenciaViagemTextoAluguel;
    tituloSeguro = AgenciaViagemTituloSeguro;
    textoSeguro = AgenciaViagemTextoSeguro;
    tituloTransfer = AgenciaViagemTituloTransfer;
    textoTransfer = AgenciaViagemTextoTransfer;
    tituloPasseios = AgenciaViagemTituloPasseios;
    textoPasseios = AgenciaViagemTextoPasseios;
    tituloCruzeiros = AgenciaViagemTituloCruzeiros;
    textoCruzeiros = AgenciaViagemTextoCruzeiros;

    iconeAviao = IconeAviaoSVG;
    iconeCarro = IconeCarroSVG;
    iconeSeguro = IconeSeguroSVG;
    iconeTransfer = IconeTransferSVG;
    iconePasseios = IconePasseiosSVG;
    iconeCruzeiro = IconeCruzeiroSVG;

    connectedCallback() {
    }

    renderedCallback() {
        if (this.loaded) return;
        this.loaded = true;

        loadStyle(this, FontFacePoppins + '/fonts.css').catch(e => console.error('Font Load Fail', e));

        const script = document.createElement('script');
        script.src = OnerTravelJS;
        script.type = 'text/javascript';
        script.async = true;
        script.onload = () => {
            // Create element by string name to avoid "No MODULE found" error
            const widget = document.createElement('befly-widget');
            widget.setAttribute('language', 'pt-br');
            widget.setAttribute('new-tab', 'true');
            
            // Set primary colors
            widget.style.setProperty('--primary', '#E62638');
            widget.style.setProperty('--primary-green', '#E62638');
            widget.style.setProperty('--success', '#E62638');

            const container = this.template.querySelector('.widget-container');
            if(container) {
                container.appendChild(widget);
                this.startEnforcement(widget);
            }
        };

        const style = document.createElement('style');
        style.innerText = `
        [role="tab"][aria-posinset="3"] {
            display: none !important;
        }
        `;
        this.template.appendChild(style);

        this.template.appendChild(script);
    }

    startEnforcement(widget) {
        const forceRed = () => {
            const root = widget.shadowRoot || widget;
            // Target specific classes found in the HAR log for the calendar
            const elements = root.querySelectorAll('.btn-success, .btn-primary, .apply, .day.selected, td.selected, .active');
            elements.forEach(el => {
                el.style.setProperty('background-color', '#E62638', 'important');
                el.style.setProperty('background', '#E62638', 'important');
                el.style.setProperty('border-color', '#E62638', 'important');
                el.style.setProperty('color', '#ffffff', 'important');
            });
        };

        this._observer = new MutationObserver(forceRed);
        this._observer.observe(widget.shadowRoot || widget, {
            childList: true,
            subtree: true,
            attributes: true
        });
        forceRed();
    }

    disconnectedCallback() {
        if (this._observer) this._observer.disconnect();
    }

    handleClick() {
        window.open(AgenciaViagemURLWhatsAgencia, '_blank');
    }
}