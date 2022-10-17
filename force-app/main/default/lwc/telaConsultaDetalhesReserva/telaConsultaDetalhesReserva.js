import { LightningElement, track, api, wire } from 'lwc';
import telaDeResgateDiariasTitulo from'@salesforce/label/c.telaDeResgateDiariasTitulo';
import telaDeResgateDiariasPalavraAdultos from'@salesforce/label/c.telaDeResgateDiariasPalavraAdultos';
import telaDeResgateDiariasPalavraCriancas from'@salesforce/label/c.telaDeResgateDiariasPalavraCriancas';
import telaDeResgateDiariasPalavraQuartos from'@salesforce/label/c.telaDeResgateDiariasPalavraQuartos';
import telaDeResgateDiariasTabelaColunaAssinatura from '@salesforce/label/c.telaDeResgateDiariasTabelaColunaAssinatura';
import telaDeResgateDiariasTabelaColunaValidadeDiarias from '@salesforce/label/c.telaDeResgateDiariasTabelaColunaValidadeDiarias';
import telaDeResgateDiariasTabelaColunaPlano from '@salesforce/label/c.telaDeResgateDiariasTabelaColunaPlano';
import telaDeDetalhesDaReservaTabelaColunaDiariasUtilizadas from '@salesforce/label/c.telaDeDetalhesDaReservaTabelaColunaDiariasUtilizadas';
import telaDeDetalhesDaReservaNumeroDaReserva from '@salesforce/label/c.telaDeDetalhesDaReservaNumeroDaReserva';
import telaDeDetalhesDaReservaBotaoAlterarReserva from '@salesforce/label/c.telaDeDetalhesDaReservaBotaoAlterarReserva';
import telaDeDetalhesDaReservaBotaoCancelarReserva from '@salesforce/label/c.telaDeDetalhesDaReservaBotaoCancelarReserva';
import telaDeDetalhesDaReservaBotaoVoltarReservas from '@salesforce/label/c.telaDeDetalhesDaReservaBotaoVoltarReservas';
import telaDeDetalhesDaReservaQuartosSelecionados from '@salesforce/label/c.telaDeDetalhesDaReservaQuartosSelecionados';
import telaDeDetalhesDaReservaQuantidadeDeQuartos from '@salesforce/label/c.telaDeDetalhesDaReservaQuantidadeDeQuartos';
import telaDeDetalhesDaReservaHospedes from '@salesforce/label/c.telaDeDetalhesDaReservaHospedes';
import telaDeDetalhesDaReservaNome from '@salesforce/label/c.telaDeDetalhesDaReservaNome';
import nomeArquivoVoucherReserva from'@salesforce/label/c.nomeArquivoVoucherReserva';
import telaDeResgateDiariasMensagemPontosTotais from'@salesforce/label/c.telaDeResgateDiariasMensagemPontosTotais'; 
import obterInformacoesResgate from '@salesforce/apex/DetalhesConsultaReservaController.obter';
import obterDescricaoDeHoteis from '@salesforce/apex/ObterDescricaoHotelOmnibeesController.executar';
import verificarTipoDeCancelamento from '@salesforce/apex/CancelarReservaOmnibeesController.verificarTipoDeCancelamento';
import gerarVoucher from '@salesforce/apex/DetalhesConsultaReservaController.gerarVoucherEmBase64';
import { toastErro, toastAviso, toastSucesso } from 'c/showToast';
import { loadScript } from 'lightning/platformResourceLoader';
import { loadStyle } from 'lightning/platformResourceLoader';
import lightningCalendarCss from '@salesforce/resourceUrl/LightningCalendarOmnibeesOverride';
import downloadjs from '@salesforce/resourceUrl/downloadjs';
import { CurrentPageReference } from 'lightning/navigation';
import SystemModstamp from '@salesforce/schema/Account.SystemModstamp';

import FORM_FACTOR from '@salesforce/client/formFactor';

<<<<<<< HEAD
//import msgAlteracaoDeReservaDataAtualMaiorDataCancelamento from'@salesforce/label/c.msgAlteracaoDeReservaDataAtualMaiorDataCancelamento'; 
=======
import msgAlteracaoDeReservaDataAtualMaiorDataCancelamento from'@salesforce/label/c.msgAlteracaoDeReservaDataAtualMaiorDataCancelamento'; 
>>>>>>> US2392220


//import alteracaoDisponivel from '@salesforce/apex/AlterarReservaOmnibeesController.alteracaoDisponivel';
//import iniciarAlteracao from '@salesforce/apex/AlterarReservaOmnibeesController.iniciarAlteracao';
//import confirmarOuCancelarAlteracao from '@salesforce/apex/AlterarReservaOmnibeesController.confirmarOuCancelarAlteracao';

const ERRO_INESPERADO_MSG = "Ocorreu um erro inesperado.";
const DATA_APPLICATION = "data:application/pdf;base64,";
const TIPO_CONTEUDO = "application/pdf";


export default class TelaConsultaDetalhesReserva extends LightningElement {

    @track loadSpinner = false;
    @track carregouDados = false;
    @track checkIn;
    @track checkOut;
    @track dadosDiaria;
    @track quartosSelecionados = [];
    @track itensDeResgate = [];
    @track hospedes = [];
    @track txtVoucher = 'EXIBIR VOUCHER';
    @track StatusClass = 'defaultStatusClass';
    @track exibirModalDeCancelamento = false;
    @api resgate;
    @api numeroDaReserva;
    @api minhasReservas;
    @api dtAtualMaiorCancelamento;
<<<<<<< HEAD
=======
    @api hotel;
>>>>>>> US2392220

    @track parametrosEntradaAlterarReservas; // Max
    
    @track cancelamentoComMulta = false;
    @track cancelamentoSemMulta = false;
    @track cancelamentoBloqueado = false;
    botaoVoltarVisivel;
    botaoCancelarAlterarVisivel;
    
    @api recordId;
    informacoesQuarto;
    modalAlterarReservaIsOpen = false;
    modalEditarHospedesIsOpen = false;
    modalEditarCheckinCheckout = false;
    editarCheckinCheckout = false;
    telaConsulta = true;
    modo=2;
    
    quantidadeQuartos;
    quantidadeAdultos;
    quantidadeCriancas;
    idadesDasCriancas;
    quantidadeDeDiariasUtilizadas = [];
    planosDasDiarias = [];
    validadeDasDiarias = [];
<<<<<<< HEAD
=======
    erroAlteracao;
>>>>>>> US2392220

    // comentado temporariamente, pode ser utilizado a aba Manutenção da Assinatura no registro de resgate
    // @wire(CurrentPageReference)
    // getStateParameters(currentPageReference) {
    //     if (currentPageReference) {
    //         this.recordId = currentPageReference.state.recordId;
    //     }
    // }

    get isMobile() {
        return FORM_FACTOR === 'Small';
    }

    get urlsDasImagensDoHotel() {
        return this.informacoesQuarto.urlsDasImagensDoHotel;
    }

    get modo1() {
        return 1;
    }

    labels = {
        telaDeResgateDiariasTitulo,
        telaDeResgateDiariasMensagemPontosTotais,
        telaDeResgateDiariasPalavraAdultos,
        telaDeResgateDiariasPalavraCriancas,
        telaDeResgateDiariasPalavraQuartos,
        telaDeDetalhesDaReservaTabelaColunaDiariasUtilizadas,
        telaDeDetalhesDaReservaNumeroDaReserva,
        telaDeDetalhesDaReservaBotaoAlterarReserva,
        telaDeDetalhesDaReservaBotaoCancelarReserva,
        telaDeDetalhesDaReservaBotaoVoltarReservas,
        telaDeDetalhesDaReservaQuartosSelecionados,
        telaDeDetalhesDaReservaQuantidadeDeQuartos,
        telaDeDetalhesDaReservaHospedes,
        telaDeDetalhesDaReservaNome,
        telaDeResgateDiariasTabelaColunaAssinatura,
        telaDeResgateDiariasTabelaColunaValidadeDiarias,
        telaDeResgateDiariasTabelaColunaPlano
    };

    connectedCallback() {
        console.log('connectedCallback: ' + this.isCommunity());
        if(this.isCommunity()) {
            this.botaoVoltarVisivel = true;
            this.txtVoucher = 'BAIXAR VOUCHER';
            this.obterInformacoesResgate();
        }
        else {
            this.botaoVoltarVisivel = false;
            this.obterInformacoesResgate();
        }
        Promise.all([
            loadStyle(this, lightningCalendarCss)
        ])
    }

    isCommunity() {return this.numeroDaReserva != undefined;}

    // US 2375937 - Omnibees - Tela de detalhes da reserva - Voucher de reserva - Gabriel Oliveira - 01/09/2022
    visualizarVoucher() {
        if(this.isCommunity()) {
            this.realizarDownloadDoVoucher();
        }
        else {
            this.renderizarVoucherEmNovaAba();
        }
    }

    renderizarVoucherEmNovaAba() {
        var url = '/apex/VoucherReservaPdf?reservaId='+this.resgate.Id;
        window.open(url, '_blank');
    }

    realizarDownloadDoVoucher() {
        this.loadSpinner = true;
        gerarVoucher({numeroDaReserva : this.numeroDaReserva})
        .then(result => {
            if(result == 'excecao') {
                toastErro(ERRO_INESPERADO_MSG, this, null);
                return;
            }
            if(result === null || result === '') {
                toastAviso('Não foi possível gerar o voucher', this);
                return;
            }

            var strFile = DATA_APPLICATION + result;
            window.download(strFile, nomeArquivoVoucherReserva.replace("{numeroDaReserva}", this.numeroDaReserva), TIPO_CONTEUDO);

        }).catch(error => {
            toastErro(ERRO_INESPERADO_MSG, this, error);

        }).finally(() => {
            this.loadSpinner = false;
        });
    }

    renderedCallback() {
        loadScript(this, downloadjs)
        .then(() => {})
        .catch(error => toastErro(ERRO_INESPERADO_MSG, this, error));
    }
    // FIM US 2375937 - Omnibees - Tela de detalhes da reserva - Voucher de reserva - Gabriel Oliveira - 01/09/2022

    obterInformacoesResgate() {
        this.loadSpinner = true;
        console.log('this.recordId ', this.recordId)
        obterInformacoesResgate({resgateId : this.recordId, numeroDaReserva : this.numeroDaReserva})
        .then(result => {
            this.resgate = result.resgate;
<<<<<<< HEAD
            this.dtAtualMaiorCancelamento = result.dataAtualMaiorCancelamento;
=======
            this.dtAtualMaiorCancelamento = result.dtAtualMaiorCancelamento;
>>>>>>> US2392220
            this.checkIn = result.checkIn;
            this.checkOut = result.checkOut;
            this.hospedes = result.hospedes;
            console.log('HOSPEDES ' + JSON.stringify(this.hospedes))
            this.dadosDiaria = result.dadosDiaria;
            this.itensDeResgate = result.itensDeResgate;
            this.quartosSelecionados = result.quartosSelecionados;
<<<<<<< HEAD
            console.log('result ', JSON.parse(JSON.stringify(this.quartosSelecionados)))
=======
            console.log('result ', JSON.parse(JSON.stringify(result)))
>>>>>>> US2392220
            this.obterQuantidadeDeQUartosEHospedes(result);
            this.verificarStatusDaReserva();
            this.verificarStatusDPoliticaCancelamento();
            this.obterDescricaoDeHoteis();
            //this.carregouDados = true;
<<<<<<< HEAD
        }).catch(error => {
            console.log('ERRO:' + error);
=======

            this.hotel = {
                nomeDoHotel: this.resgate.Administracao_Hotelaria__r.Hotel_Omnibees__c,
                enderecoDoHotel: this.resgate.Administracao_Hotelaria__r.Endereco_do_hotel_Omnibees__c
            };
        }).catch(error => {
            console.log('ERRO:' + JSON.stringify(error));
>>>>>>> US2392220

        }).finally(() => {
            this.loadSpinner = false;
        });
    }

    verificarStatusDaReserva() {
        if(this.resgate.Status__c.includes("Confirmado")){
            this.StatusClass = 'confirmadoStatusClass';
            this.botaoCancelarAlterarVisivel = true;
        }
        else if(this.resgate.Status__c.includes("Cancelado")) {
            this.StatusClass = 'canceladoStatusClass';
            this.botaoCancelarAlterarVisivel = false;
        }
        else if(this.resgate.Status__c.includes("Utilizado")) {
            this.StatusClass = 'utilizadoStatusClass';
            this.botaoCancelarAlterarVisivel = false;
        }
    }

    verificarStatusDPoliticaCancelamento() {
        this.quartosSelecionados.forEach(quarto => {
            quarto.tarifas.forEach(tarifa =>{
                if(tarifa.politicaDeCancelamento.includes('Cancelamento grátis')){
                    tarifa.reembolsavel = true;
                }
                else if(tarifa.politicaDeCancelamento.includes('não reembolsável')){
                    tarifa.naoReembolsavel = true;
                }
            })
        })
    }

    obterDescricaoDeHoteis() {
        obterDescricaoDeHoteis({
            requisicao: {
                codigoDoHotel: this.resgate.Administracao_Hotelaria__r.Id_do_hotel_Omnibees__c,
            }
        })
        .then(result => {
            this.informacoesQuarto = result;
<<<<<<< HEAD
            console.log('this.informacoesQuarto: ' + JSON.stringify(result))
=======
>>>>>>> US2392220
            this.atribuirOcupacaoMaximaDosQuartos();
            this.atribuirIconeOcupacaoMaxima();
            this.atribuirUrlsDasImagensDosQuartos();
            this.obterListaDivididaDeComodidades();
<<<<<<< HEAD
            this.obterImagensDoQuarto();
=======
>>>>>>> US2392220
            this.carregouDados = true
        }).catch(error => {
            console.log('ERRO:' + error);
        }).finally(() => {
            this.loadSpinner = false;
        });
    }

<<<<<<< HEAD
    obterImagensDoQuarto() {
        this.quartosSelecionados.forEach(quartoSelecionado =>{
            this.informacoesQuarto.quartos.forEach(quarto=>{
                if(quarto.idQuarto == quartoSelecionado.IdQuarto) {
                    quartoSelecionado.imagens = quarto.urlImagens;
                }
            })
        })
    }

=======
>>>>>>> US2392220
    obterListaDivididaDeComodidades() {
        this.informacoesQuarto.quartos.forEach(quarto => {
            quarto.comodidadesInicial = quarto.roomAmenities.slice(0, 3);
            quarto.comodidadesVerMais = quarto.roomAmenities.slice(3, quarto.roomAmenities.length - 1);
            quarto.verMais = false;
            quarto.labelVerMais = 'MOSTRAR MAIS';
        });
        this.atribuirListaDivididaDeComodidadesDosQuartos();
    }

    atribuirListaDivididaDeComodidadesDosQuartos() {
        this.quartosSelecionados.forEach(quartoSelecionado=>{
            this.informacoesQuarto.quartos.forEach(quarto=>{
                if(quarto.idQuarto == quartoSelecionado.IdQuarto){
                    quartoSelecionado.comodidadesInicial = quarto.comodidadesInicial;
                    quartoSelecionado.comodidadesVerMais = quarto.comodidadesVerMais;
                    quartoSelecionado.verMais = quarto.verMais;
                    quartoSelecionado.labelVerMais = quarto.labelVerMais;
                }
            })
        })
    }

    atribuirOcupacaoMaximaDosQuartos() {
        this.quartosSelecionados.forEach(quartoSelecionado=>{
            this.informacoesQuarto.quartos.forEach(quarto=>{
                if(quarto.idQuarto == quartoSelecionado.IdQuarto){
                    quartoSelecionado.MaxOccupancy = quarto.maxOccupancy;
                }
            })
        })
    }

    atribuirUrlsDasImagensDosQuartos() {
        this.quartosSelecionados.forEach(quartoSelecionado => {
            quartoSelecionado.urlsDasImagensDoQuarto = [];
            this.informacoesQuarto.quartos.forEach(quarto => {
                if(quarto.idQuarto == quartoSelecionado.IdQuarto) {
                    quartoSelecionado.urlsDasImagensDoQuarto = quarto.urlImagens;
                }
            })
        })
    }

    atribuirIconeOcupacaoMaxima() {
        this.quartosSelecionados.forEach(quarto => {
            quarto.ocupacaoMaxima = [];
            for (let i = 0; i < quarto.MaxOccupancy; i++) {
                quarto.ocupacaoMaxima.push(i);
            }
        });
    }

    obterQuantidadeDeQUartosEHospedes(result) {
        this.quantidadeQuartos = result.itensDeResgate.length;
        let adulto = 0;
        let  crianca = 0;
        const idadesDasCriancas = [];

        result.hospedes.forEach(hospede => {
            if( hospede.Tipo__c == 'Adulto'){
                adulto = adulto + 1;
            }
            else if( hospede.Tipo__c == 'Criança') {
                crianca = crianca + 1;
                idadesDasCriancas.push(hospede.Idade__c);
            }
        });

        this.quantidadeAdultos = adulto;
        this.quantidadeCriancas = crianca;
        this.idadesDasCriancas = idadesDasCriancas;
    }

    async alterarReservaOnclick() {
        this.parametrosEntradaAlterarReservas = {
            codigoDoHotel: this.resgate.Administracao_Hotelaria__r.Id_do_hotel_Omnibees__c,
<<<<<<< HEAD
            dataDeCheckIn: this.checkIn, //ok
            dataDeCheckOut: this.checkOut, //ok
            numeroDaReserva: this.numeroDaReserva,
            numeroDaReservaNoResgate : this.resgate.Numero_da_reserva__c,
            hospedes: this.hospedes, //ok
            quartos: this.quartosSelecionados, //ok
            _recordId: this.recordId, //ok
            dadosDiaria: this.dadosDiaria, //ok
            resgate: this.resgate, //ok
            itensDeResgate: this.itensDeResgate, //ok
        }

        // this.AlteracaoViavel = resultGetBookings.AlteracaoViavel;
        // this.CustoAlteracao = resultGetBookings.CustoAlteracao;
        // this.RoomRates = resultGetBookings.RoomRates;
        if(this.dtAtualMaiorCancelamento)
        {
            this.erroAlterarData = msgAlteracaoDeReservaDataAtualMaiorDataCancelamento;
            this.modalEditarCheckinCheckout = true;
            return;
        }
        this.modalAlterarReservaIsOpen = true;
        
=======
            dataDeCheckIn: this.checkIn,
            dataDeCheckOut: this.checkOut,
            numeroDaReserva: this.numeroDaReserva,
            numeroDaReservaNoResgate : this.resgate.Numero_da_reserva__c,
            hospedes: this.hospedes,
            quartos: this.quartosSelecionados,
            _recordId: this.recordId,
            dadosDiaria: this.dadosDiaria,
            resgate: this.resgate,
            itensDeResgate: this.itensDeResgate,
            idConta: this.resgate.Conta__c,
        }

        if(this.dtAtualMaiorCancelamento)
        {
            this.erroAlteracao = msgAlteracaoDeReservaDataAtualMaiorDataCancelamento;
        }
        this.modalAlterarReservaIsOpen = true;
>>>>>>> US2392220
    }

    cancelarReservaOnClick() {
        this.verificarTipoCancelamento()
        this.exibirModalDeCancelamento = true;
    }

    voltaraOnclick() {
        this.dispatchEvent(new CustomEvent('voltartelainicial'));
    }

    verificarTipoCancelamento() {
        // this.loadSpinner = true;
        verificarTipoDeCancelamento({resgateId : this.resgate.Id})

        .then(result => {
            if(result.cancelamentoBloqueado) {
                this.cancelamentoBloqueado = true;
                // this.loadSpinner = false;
                return;
            }

            if(result.cancelamentoComMulta) {
                this.cancelamentoComMulta = true;
            }
            else {
                this.cancelamentoSemMulta = true;
            }
        })

        .catch(error => {
            toastErro(ERRO_INESPERADO_MSG, this, error);
        })

        .finally(() => {
            // this.loadSpinner = false;
        });
    }
    
    fechaModais(event) {
        console.log(event.detail);
        this.modalAlterarReservaIsOpen = event.detail.modalAlterarReservaIsOpen;
        this.modalEditarHospedesIsOpen = event.detail.modalEditarHospedesIsOpen;
        this.editarCheckinCheckout = event.detail.modalEditarData;
    }

    fecharModalDeCancelamento(event) {
        event.stopPropagation();
        this.exibirModalDeCancelamento = event.detail.showModalCancelarReserva;

        if(event.detail.cancelamentoConfirmado) {
            this.obterInformacoesResgate();
        }
    }

    verTodos(event) {
        const roomId = event.target.dataset.recordRoomid;

        for (const quarto of this.quartosSelecionados) {
            if (quarto.IdQuarto == roomId && quarto.verMais == true) {
                quarto.verMais = false;
                quarto.labelVerMais = 'MOSTRAR MAIS';
            }
            else if (quarto.IdQuarto == roomId && quarto.verMais == false) {
                quarto.verMais = true;
                quarto.labelVerMais = 'MOSTRAR MENOS';
            }
        }

    }
<<<<<<< HEAD

    // Alterar Data Checkin Checkout
    dataCheckIn;
    dataCheckOut;
    AlteracaoViavel;
    CustoAlteracao;
    erroAlterarData;
    sucessoAlteracao;
    telaPagamento;
    telaFinal;

    hotel;
    informacoesAdicionaisDoHotel;
    pontosTotaisQuartos = 0;
    diferencaDePontos = 0;
    quartosEscolhidos = [];
    erroNaoPodeAlterarData;

    get tituloTela(){
        if(this.editarCheckinCheckout) {
            return 'Alterar Data de Checkin e Checkout';
        }

        return this.labels.telaDeResgateDiariasTitulo;
    }

    get hospedesDosQuartos() {
        let quartos = [];

        for(let hospede of this.hospedes) {
            let quartoIndex = hospede.Quarto__c - 1;
            let quarto = {
                adultos: 0, 
                criancas: []
            } 

            if(quartos[quartoIndex]) {
                quarto = quartos[quartoIndex]
            }

            if(hospede.Tipo__c == 'Adulto') {
                quarto.adultos = quarto.adultos + 1;
            }
            else {
                quarto.criancas.push({
                    idade : hospede.Idade__c
                })
            }

            quartos[quartoIndex] = quarto;
        }

        return quartos;
    }

    get hospedesNomeados() {
        let quartos = [];

        for(let hospede of this.hospedes) {
            let quartoIndex = hospede.Quarto__c - 1;
            let quarto = {
                adultos: [], 
                criancas: []
            } 

            if(quartos[quartoIndex]) {
                quarto = quartos[quartoIndex]
            }

            if(hospede.Tipo__c == 'Adulto') {
                quarto.adultos.push({
                    nome: hospede.Name,
                    principal: hospede.principal__c,
                });
            }
            else {
                quarto.criancas.push({
                    nome: hospede.Name,
                    idade : hospede.Idade__c
                })
            }

            quartos[quartoIndex] = quarto;
        }

        return quartos;
    }

    get mostrarBotoesTelaConsulta() {
        if(this.editarCheckinCheckout || !this.telaConsulta) {
            return false;
        }

        return true;
    }

    alterarReservaEvent() {
        console.log('alterar reserva')
        try {
            this.telaPagamento = false;
            this.sucessoAlteracao = true;;
            this.telaFinal = true;
        } catch (error) {
            this.sucessoAlteracao = false;
            this.erroAlterarData = false;
            
        }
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
=======
>>>>>>> US2392220
}