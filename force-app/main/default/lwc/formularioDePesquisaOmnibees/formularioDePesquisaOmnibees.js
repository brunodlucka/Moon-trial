import { LightningElement, api, track } from 'lwc';
import {
    toastErro,
    toastAviso,
} from 'c/showToast';

import obterDisponibilidadeDeHoteis from '@salesforce/apex/ObterDispHoteisOmnibeesController.executar';

const CONTRATO_INATIVO_OU_CANCELADO = 'Não foi possível dar andamento em sua consulta, pois o seu contrato se encontra Inativo ou Cancelado.'


export default class FormularioDePesquisaOmnibees extends LightningElement {
    mensagemDeDestinoObrigatorio = 'Por favor, selecione o destino.';
    mensagemDeDataDeCheckInObrigatoria = 'Por favor, selecione a data de check-in.';
    mensagemDeDataDeCheckOutObrigatoria = 'Por favor, selecione a data de check-out.';
    mensagemDeErroAoCarregarHoteis = 'Desculpe, ocorreu um erro ao carregar os hotéis.';
    mensagemDeErroDeIdadeDaCriancaObrigatoria = 'Por favor, indique a idade das crianças.';
    @api estruturaVertical = false;
    @api recordId;
    @api camposParaPreenchimentoAutomaticoPesquisa;

    dataDeCheckIn;
    dataDeCheckOut;
    destino;
    quartos;

    carregandoHoteis = false;

    connectedCallback() {
        this.camposAutomatico();
    }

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
        console.log('Evento Destino' +JSON.stringify(this.destino));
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

        // this.dataDeCheckIn = event.detail.inputEntrada;
        // this.dataDeCheckOut = event.detail.inputSaida;
    }

    quartosEvent(event) {
        this.quartos = event.detail.listaQuartos.map(quarto => ({
            adultos: quarto.adulto,
            criancas: quarto.criancas.map(crianca => ({
                idade: crianca.idade
            }))
        }));
        console.log('Evento Quarto' + this.quartos);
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
        for(let hospede of this.quartos){
            for(let crianca of hospede.criancas) {
                if(!crianca.idade) {
                    this.exibirMensagemDeIdadeDaCriancaObrigatoria();

                    return false;
                }
            }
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

    exibirMensagemDeIdadeDaCriancaObrigatoria(){
        toastAviso(this.mensagemDeErroDeIdadeDaCriancaObrigatoria, this);
    }

    lancarEventoDeHoteisEncontrados(hoteis) {
        this.obterClassificacaoMinimaHotel(hoteis);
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
            return 1;
        }
        else if(classificacaoMinima == 'Básico Triplo'){
            return 2;
        }
        else if(classificacaoMinima == 'Completo Duplo'){
            return 3;
        }
        else if(classificacaoMinima == 'Completo Triplo'){
            return 4;
        }
        else if(classificacaoMinima == 'Ideal Duplo'){
            return 5;
        }
        else if(classificacaoMinima == 'Ideal Triplo'){
            return 6;
        }
        else if(classificacaoMinima == 'Exclusivo Duplo'){
            return 7;
        }
        else if(classificacaoMinima == 'Exclusivo Triplo'){
            return 8;
        }
        else if(classificacaoMinima == 'Requinte Duplo'){
            return 9;
        }
        else if(classificacaoMinima == 'Requinte Triplo'){
            return 10;
        }
        else if(classificacaoMinima == 'Plus Duplo'){
            return 11;
        }
        else if(classificacaoMinima == 'Plus Triplo'){
            return 11;
        }
        else if(classificacaoMinima == 'Black Duplo'){
            return 13;
        }
        else if(classificacaoMinima == 'Black Triplo'){
            return 14;
        }
        else if(classificacaoMinima == 'Flex'){
            return 15;
        }
    }

    async obterDisponibilidadeDeHoteis() {
        this.carregandoHoteis = true;
        console.log('this.recordId FORMULARIO ' + this.recordId); 
        try {
             var result  = await obterDisponibilidadeDeHoteis({
                requisicao: {
                    codigoDaCidade: this.codigoDaCidade,
                    codigoDoHotel: this.codigoDoHotel,
                    dataDeCheckIn: this.dataDeCheckIn,
                    dataDeCheckOut: this.dataDeCheckOut,
                    quartos: this.quartos,
                },
                idCaso : this.recordId
            });
            console.log('result ' + JSON.stringify(result));
            if(result.erro) {
                toastErro(CONTRATO_INATIVO_OU_CANCELADO, this);
            }

            this.lancarEventoDeHoteisEncontrados(result.hoteis);
        } catch (error) {
            console.error(error);
            this.exibirMensagemDeErroAoCarregarHoteis();
        }

        this.carregandoHoteis = false;
    }

    camposAutomatico() {
        if(this.camposParaPreenchimentoAutomaticoPesquisa){
            console.log("entrou no IF222 " +JSON.stringify(this.camposParaPreenchimentoAutomaticoPesquisa));

            this.destino = this.camposParaPreenchimentoAutomaticoPesquisa.hotelPreenchidoAutomaticamente;
            this.dataDeCheckIn = this.camposParaPreenchimentoAutomaticoPesquisa.dataDeCheckInAutomaticamente;
            this.dataDeCheckOut = this.camposParaPreenchimentoAutomaticoPesquisa.dataDeCheckOutAutomaticamente;
            this.quartos = this.camposParaPreenchimentoAutomaticoPesquisa.hospedesAutomaticamente;
        }
    }

    botaoPesquisarFoiClicado() {
        if (this.validarFormulario()) {
            this.obterDisponibilidadeDeHoteis();
        }
    }
}