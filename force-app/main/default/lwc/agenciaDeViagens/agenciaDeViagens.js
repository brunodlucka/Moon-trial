import { LightningElement } from 'lwc';
import OnerTravelCSS from '@salesforce/label/c.OnerTravelCSS';
import OnerTravelJS from '@salesforce/label/c.OnerTravelJS';

export default class AgenciaDeViagens extends LightningElement {

    renderedCallback() {
        if (this.loaded) return;
        this.loaded = true;

        const link = document.createElement('link');
        link.rel = 'stylesheet';
        link.href = OnerTravelCSS;

        const script = document.createElement('script');
        script.src = OnerTravelJS;
        script.type = 'text/javascript';
        script.async = true;

        script.onload = () => {
            const widget = document.createElement('befly-widget');
            widget.setAttribute('language', 'pt-br');
            widget.setAttribute('new-tab', 'true');

            this.template.querySelector('.widget-container')
                .appendChild(widget);
        };

        this.template.appendChild(link);
        this.template.appendChild(script);
    }
}