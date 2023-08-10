import { api, LightningElement  } from 'lwc';
import FORM_FACTOR from '@salesforce/client/formFactor';
import { converterParaFormatoBrasileiro } from 'c/utils';

import CarecteristicasHotel from '@salesforce/label/c.SecaoCaracteristicaHotel';

export default class PaginaDeListagemDeHoteisOmnibees extends LightningElement {

    @api idDoCaso;
    @api mostrarFiltros = false;

    @api informacoesDePaginacao;
    @api numeroDaPagina;
    @api acao;
    @api amenidadesDosHoteis;
    @api amenidadesDosQuartos;
    @api grupoDeFiltrosSelecionados;

    carregandoQuartos
    quartos = [];
    hotel = {};
    informacoesAdicionaisDoHotel = {};
    exibirListagem = false;
    exibirDetalhesDoHotel = false;

    activeSections = ['A'];
    activeSectionsMessage = '';

    label = {
        CarecteristicasHotel
    };

    _hoteis;
    _camposParaPreenchimentoAutomaticoPesquisa;

    @api
    camposParaPreenchimentoAutomaticoPesquisa;

    @api
    get hoteis() {
        return this._hoteis;
    }

    set hoteis(value) {
        this._hoteis = value;
    }

    get checkin() {
        return converterParaFormatoBrasileiro(this.camposParaPreenchimentoAutomaticoPesquisa.dataDeCheckInAutomaticamente);
    }

    get checkout() {
        return converterParaFormatoBrasileiro(this.camposParaPreenchimentoAutomaticoPesquisa.dataDeCheckOutAutomaticamente);
    }

    get nomeLocal() {
        return this.camposParaPreenchimentoAutomaticoPesquisa.hotelPreenchidoAutomaticamente.nome;
    }

    get isMobile() {
        return FORM_FACTOR === 'Small';
    }

    get exibirListagemDeHoteis() {
        return this.informacoesDePaginacao && !this.exibirDetalhesDoHotel;
    }

    get exibirBotoesDeVoltarEAvancar() {
        return this.hotel.hotelCode;
    }

    connectedCallback() {
        try {
            let dataDeCheckInAutomaticamente = new Date(new Date().getTime()+(30*24*60*60*1000));
            let dataDeCheckOutAutomaticamente = new Date(new Date().getTime()+(37*24*60*60*1000));
            let limiteDeCheckInMinAutomaticamente = new Date();
    
            this.camposParaPreenchimentoAutomaticoPesquisa = {
                hotelPreenchidoAutomaticamente: {
                    cidadeId: '6712713',
                    estadoId: '5906543',
                    paisId: '40',
                    tipoRegistro: 'Cidades',
                    nome: 'Rio De Janeiro'
                },
                hospedesAutomaticamente: [
                    {
                        adulto: 2,  
                        adultos: 2,
                        number: 1,
                        crianca: 0,
                        criancas: []
                    }
                ],
                dataDeCheckInAutomaticamente,
                dataDeCheckOutAutomaticamente,
                limiteDeCheckInMinAutomaticamente,
                site: true,
                renderizou: false
            }
        } catch (erro) {
            toastErro("Erro innesperado", this, erro);
        }
    }

    filtrosOnClick() {
        this.mostrarFiltros = !this.mostrarFiltros;
    }

    quartosEncontrados(event){
        this.quartos = event.detail.quartos;
    }

    hoteisencontrados(event) {
        this.hoteis = event.detail.hoteis;
        this.acao = event.detail.acao;
        this.informacoesDePaginacao = event.detail.informacoesDePaginacao;
        this.hotel = {};
        this.exibirDetalhesDoHotel = false;
        // this.exibirListagem = true;
        // this.camposParaPreenchimentoAutomaticoPesquisa.renderizou = true;
        // this.camposParaPreenchimentoAutomaticoPesquisa.hotelPreenchidoAutomaticamente = event.detail.destino;
        // this.camposParaPreenchimentoAutomaticoPesquisa.dataDeCheckInAutomaticamente = event.detail.dataDeCheckIn;
        // this.camposParaPreenchimentoAutomaticoPesquisa.dataDeCheckOutAutomaticamente = event.detail.dataDeCheckOut;

        // let hospedesAux = [];

        // event.detail.quartos.forEach((reserva, index) => {
        //     let reservaAux = {
        //         adulto: reserva.adultos,
        //         adultos: reserva.adultos,
        //         number: index + 1,
        //         crianca: reserva.criancas.length,
        //         criancas: []
        //     };
            
        //     reserva.criancas.forEach((crianca, index) => {
        //         let criancaAux = {};
        //         criancaAux.numero = crianca.numero;
        //         criancaAux.idade = crianca.idade;
        //         reservaAux.criancas.push(criancaAux);
        //     });

        //     hospedesAux.push(reservaAux);
        // });

        // this.camposParaPreenchimentoAutomaticoPesquisa.hospedesAutomaticamente = hospedesAux;
        

        this.template.querySelector('c-listar-hoteis-omnibees').redefinirAcao(this.acao);
    }

    eventoDeUltimaPaginaHandler(event) {
        const ultimaPagina = event.detail.ultimaPagina;

        if(ultimaPagina) {
            this.template.querySelector('c-listar-hoteis-omnibees').efetuarOperacoesDeUltimaPagina();
        }
    }

    verQuartosDoHotelHandler(event) {
        this.hotel = event.detail.hotel;
        this.informacoesAdicionaisDoHotel = event.detail.informacoesAdicionaisDoHotel;
        this.lancarEventoDeDetalhesDoHotel();
    }

    lancarEventoDeDetalhesDoHotel() {
        this.exibirDetalhesDoHotel = true;

        const hotel = this.hotel;
        const informacoesAdicionaisDoHotel = this.informacoesAdicionaisDoHotel;

        this.dispatchEvent(new CustomEvent('detalhesdohotel', {
            detail: {
                hotel, 
                informacoesAdicionaisDoHotel,
            },
        }));

        if (this.hotel.hotelCode) {
            this.habilitaBotaoVoltar();
        }
    }

    limparFiltros() {
        this.template.querySelector('c-filtro-listagem-de-hoteis').limpar();
    }

    exibirListagemClick() {
        this.exibirListagem = !this.exibirListagem;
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

    handleVoltarClick(event) {
        this.checkBotaoDesabilitado(event);
        this.habilitaBotaoAvancar();
        this.exibirDetalhesDoHotel = false;
    }

    handleAvancarClick(event) {
        this.checkBotaoDesabilitado(event);
        this.habilitaBotaoVoltar();
        this.exibirDetalhesDoHotel = true;
    }

    checkBotaoDesabilitado(event) {
        const botaoClicado = event.target;
        const possuiClasseDisabled = botaoClicado.classList.contains('circle-disabled');

        if (possuiClasseDisabled) {
            return;
        }
    }

    habilitaBotaoVoltar() {
        this.template.querySelectorAll('.botaoVoltar').forEach((botao) => {
            botao.classList.remove('circle-disabled');
        });
        
        this.template.querySelectorAll('.botaoAvancar').forEach((botao) => {
            botao.classList.add('circle-disabled');
        });
    }

    habilitaBotaoAvancar() {
        this.template.querySelectorAll('.botaoVoltar').forEach((botao) => {
            botao.classList.add('circle-disabled');
        });
        
        this.template.querySelectorAll('.botaoAvancar').forEach((botao) => {
            botao.classList.remove('circle-disabled');
        });
    }
}