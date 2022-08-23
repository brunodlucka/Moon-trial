import { LightningElement, api } from 'lwc';
import {
    toastErro,
    toastAviso,
} from 'c/showToast';

import obterDisponibilidadeDeHoteis from '@salesforce/apex/ObterDispHoteisOmnibeesController.executar';

export default class FormularioDePesquisaOmnibees extends LightningElement {
    mensagemDeDestinoObrigatorio = 'Por favor, selecione o destino.';
    mensagemDeDataDeCheckInObrigatoria = 'Por favor, selecione a data de check-in.';
    mensagemDeDataDeCheckOutObrigatoria = 'Por favor, selecione a data de check-out.';
    mensagemDeErroAoCarregarHoteis = 'Desculpe, ocorreu um erro ao carregar os hotéis.';
    @api estruturaVertical = false;

    dataDeCheckIn;
    dataDeCheckOut;
    destino;
    quartos;

    carregandoHoteis = false;

    get codigoDaCidade() {
        if (this.destino.tipoRegistro === 'Cidades') {
            return this.destino.cidadeId;
        } else {
            return null;
        }
    }

    get codigoDoHotel() {
        if (this.destino.tipoRegistro === 'Hoteis') {
            return this.destino.hotelId;
        } else {
            return null;
        }
    }

    destinoEvent(event) {
        this.destino = event.detail.inputDestino;
    }

    converterParaData(string) {
        if (string == null) {
            return null;
        }

        const [ano, mes, dia] = string.split('-');

        if (ano == null || mes == null || dia == null) {
            return null;
        }

        return new Date(ano, mes - 1, dia);
    }

    calendarioEvent(event) {
        this.dataDeCheckIn = this.converterParaData(event.detail.inputEntrada);
        this.dataDeCheckOut = this.converterParaData(event.detail.inputSaida);
    }

    quartosEvent(event) {
        this.quartos = event.detail.listaQuartos.map(quarto => ({
            adultos: quarto.adulto,
            criancas: quarto.criancas.map(crianca => ({
                idade: crianca.idade
            }))
        }));
    }

    validarFormulario() {
        if (this.destino == null) {
            this.exibirMensagemDeDestinoObrigatorio();

            return false;
        }

        if (this.dataDeCheckIn == null) {
            this.exibirMensagemDeDataDeCheckInObrigatoria();

            return false;
        }

        if (this.dataDeCheckOut == null) {
            this.exibirMensagemDeDataDeCheckOutObrigatoria();

            return false;
        }

        return true;
    }

    exibirMensagemDeDestinoObrigatorio() {
        toastAviso(this.mensagemDeDestinoObrigatorio, this);
    }

    exibirMensagemDeDataDeCheckInObrigatoria() {
        toastAviso(this.mensagemDeDataDeCheckInObrigatoria, this);
    }

    exibirMensagemDeDataDeCheckOutObrigatoria() {
        toastAviso(this.mensagemDeDataDeCheckOutObrigatoria, this);
    }

    exibirMensagemDeErroAoCarregarHoteis() {
        toastErro(this.mensagemDeErroAoCarregarHoteis, this);
    }

    lancarEventoDeHoteisEncontrados(hoteis) {
        this.obterClassificacaoMinimaHotel(hoteis);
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

    obterClassificacaoMinimaHotel(hoteis){
        hoteis.forEach(hotel => {
            const min = Math.min(...hotel.valoresTaxaDiaria);
            const index = hotel.valoresTaxaDiaria.indexOf(min);
            hotel.classificacaoMinima = hotel.classificacao[index];
            hotel.ordemClassificação = this.atribuirOrdemDeClassificacaoDoHotel(hotel.classificacaoMinima);
        });
    }

    atribuirOrdemDeClassificacaoDoHotel(classificacaoMinima){
        if(classificacaoMinima == 'Básico Duplo'){
            return 0;
        }
        else if(classificacaoMinima == 'Básico Triplo'){
            return 1;
        }
        else if(classificacaoMinima == 'Completo Duplo'){
            return 2;
        }
        else if(classificacaoMinima == 'Completo Triplo'){
            return 3;
        }
        else if(classificacaoMinima == 'Ideal Duplo'){
            return 4;
        }
        else if(classificacaoMinima == 'Ideal Triplo'){
            return 5;
        }
        else if(classificacaoMinima == 'Exclusivo Duplo'){
            return 6;
        }
        else if(classificacaoMinima == 'Exclusivo Triplo'){
            return 7;
        }
        else if(classificacaoMinima == 'Requinte Duplo'){
            return 8;
        }
        else if(classificacaoMinima == 'Requinte Triplo'){
            return 9;
        }
        else if(classificacaoMinima == 'Plus Duplo'){
            return 10;
        }
        else if(classificacaoMinima == 'Plus Triplo'){
            return 11;
        }
        else if(classificacaoMinima == 'Black Duplo'){
            return 12;
        }
        else if(classificacaoMinima == 'Black Triplo'){
            return 13;
        }
        else if(classificacaoMinima == 'Flex'){
            return 14;
        }
    }

    async obterDisponibilidadeDeHoteis() {
        this.carregandoHoteis = true;

        try {
            const { hoteis } = await obterDisponibilidadeDeHoteis({
                requisicao: {
                    codigoDaCidade: this.codigoDaCidade,
                    codigoDoHotel: this.codigoDoHotel,
                    dataDeCheckIn: this.dataDeCheckIn,
                    dataDeCheckOut: this.dataDeCheckOut,
                    quartos: this.quartos,
                }
            });

            this.lancarEventoDeHoteisEncontrados(hoteis);
        } catch (error) {
            console.error(error);
            this.exibirMensagemDeErroAoCarregarHoteis();
        }

        this.carregandoHoteis = false;
    }

    botaoPesquisarFoiClicado() {
        if (this.validarFormulario()) {
            this.obterDisponibilidadeDeHoteis();
        }
    }
}