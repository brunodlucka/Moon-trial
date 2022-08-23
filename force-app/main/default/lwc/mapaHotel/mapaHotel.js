import { LightningElement,track, api} from 'lwc';
import MAPA_ESTATICO from '@salesforce/resourceUrl/MapaFixo';

export default class MapaHotel extends LightningElement {
    mapaEstatico = MAPA_ESTATICO;
    zoomLevel = 15;
    @track isModalOpen = false;

    @api latitude;
    @api longitude;

    get mapMarkers() {
        return [
            {
                location: {
                    Latitude: this.latitude,
                    Longitude: this.longitude,
                }
            },
        ];
    }

    openModal() {
        this.isModalOpen = true;
    }

    closeModal() {
        this.isModalOpen = false;
    }
}