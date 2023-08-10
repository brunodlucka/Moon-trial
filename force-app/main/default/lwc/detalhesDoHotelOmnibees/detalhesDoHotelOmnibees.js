import { LightningElement, api } from 'lwc';
import { toastErro } from 'c/showToast';

export default class DetalhesDoHotelOmnibees extends LightningElement {
    @api hotel = {};
    @api informacoesadicionaisdohotel = {};
    @api imagemhotel = []

    @api mostrarDetalhesDoHotelOmnibees = false; //US 2392210 - Benedito Reis Junior - 10/08/2022

    horarioCheckInFormatado;
    horarioCheckOutFormatado;
    @api moverParaSelecaoDeQuartos = false;
    modo=1;

    @api camposParaPreenchimentoAutomaticoPesquisa;

    get obterStyleDoTopoDaPagina() {
        return this.camposParaPreenchimentoAutomaticoPesquisa && this.camposParaPreenchimentoAutomaticoPesquisa.site ? 'padding-top: 20px;' : '';
    }

    get paginaAbertaPeloSite() {
        return this.camposParaPreenchimentoAutomaticoPesquisa && this.camposParaPreenchimentoAutomaticoPesquisa.site;
    }

    connectedCallback() {
        try {
            this.horarioCheckInFormatado = this.formatarHoraEmPtBr(this.informacoesadicionaisdohotel.horario.horarioDeCheckIn);
            this.horarioCheckOutFormatado = this.formatarHoraEmPtBr(this.informacoesadicionaisdohotel.horario.horarioDeCheckOut);
            this.informacoesadicionaisdohotel.urlsDasImagensDoHotel.forEach(imagem => {
                this.imagemhotel.push(imagem);
            });
            
        } catch (erro) {
            toastErro("Erro innesperado", this, erro);
        }

        this.rolarParaOTopoDaPagina();
    }

    rolarParaOTopoDaPagina() {
        window.scrollTo({top: 0,behavior: 'smooth'});
    }

    handleSelecionarQuartosClick() {
        this.moverParaSelecaoDeQuartos = true;
        this.enviarEventoParaOPai();
    }

    enviarEventoParaOPai() {
        const moverParaSelecaoDeQuartos = this.moverParaSelecaoDeQuartos;
        const newEvent = new CustomEvent('moverparaselecaodequartos',{
            detail: { moverParaSelecaoDeQuartos }
        });
        this.dispatchEvent(newEvent);
    }

    formatarHoraEmPtBr(hora) {
        const splitTime = hora.split(" ");
        const splitTime2 = splitTime[0].split(':');
        const abreviacao = splitTime[1];

        let horaSemMinutos = splitTime2[0];
        let intHoraSemMinutos = parseInt(horaSemMinutos);
        let minutos = splitTime2[1];

        let horaFormatada;

        if(this.estaAntesDoMeioDia(abreviacao)) {
            if(intHoraSemMinutos == 12) {
                horaFormatada = '00' + ':' + minutos;
                return horaFormatada;
            }
            horaFormatada = horaSemMinutos + ':' + minutos;
            return horaFormatada;
        }

        if(intHoraSemMinutos == 12) {
            horaFormatada = intHoraSemMinutos + ':' + minutos;
            return horaFormatada;
        }
        horaFormatada = (intHoraSemMinutos + 12) + ':' + minutos;
        return horaFormatada;
    }

    estaAntesDoMeioDia(abreviacao) {return abreviacao.indexOf('AM') != -1;}

    get hotelLink() {
        return 'https://www.google.com/maps/search/?api=1&query=' + this.hotel.latitude + '%2C' + this.hotel.longitude;        
    }

    handleFacaSuaAssinaturaClick() {
        const novaAbaUrl = 'https://www.viagensmontreal.com/faca-parte';
        window.open(novaAbaUrl, '_blank');        
    }
}