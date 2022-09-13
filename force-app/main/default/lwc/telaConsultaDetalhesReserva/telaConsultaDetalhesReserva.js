import { LightningElement, track, api, wire } from 'lwc';
import telaDeResgateDiariasTitulo from'@salesforce/label/c.telaDeResgateDiariasTitulo';
import telaDeResgateDiariasPalavraAdultos from'@salesforce/label/c.telaDeResgateDiariasPalavraAdultos';
import telaDeResgateDiariasPalavraCriancas from'@salesforce/label/c.telaDeResgateDiariasPalavraCriancas';
import telaDeResgateDiariasPalavraQuartos from'@salesforce/label/c.telaDeResgateDiariasPalavraQuartos';
import nomeArquivoVoucherReserva from'@salesforce/label/c.nomeArquivoVoucherReserva';
import obterInformacoesResgate from '@salesforce/apex/DetalhesConsultaReservaController.obter';
import obterDescricaoDeHoteis from '@salesforce/apex/ObterDescricaoHotelOmnibeesController.executar';
//import verificarTipoDeCancelamento from '@salesforce/apex/CancelarReservaOmnibeesController.verificarTipoDeCancelamento';
import gerarVoucher from '@salesforce/apex/DetalhesConsultaReservaController.gerarVoucherEmBase64';
import { toastErro, toastAviso, toastSucesso } from 'c/showToast';
import { loadScript } from 'lightning/platformResourceLoader';
import { loadStyle } from 'lightning/platformResourceLoader';
import lightningCalendarCss from '@salesforce/resourceUrl/LightningCalendarOmnibeesOverride';
import downloadjs from '@salesforce/resourceUrl/downloadjs';
import { CurrentPageReference } from 'lightning/navigation';
import SystemModstamp from '@salesforce/schema/Account.SystemModstamp';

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

    @track cancelamentoComMulta = false;
    @track cancelamentoSemMulta = false;
    @track cancelamentoBloqueado = false;
    botaoVoltarVisivel;
    
    @api recordId;
    informacoesQuarto;
    modalAlterarReservaIsOpen = false;
    modalEditarHospedesIsOpen = false;
    telaConsulta = true;
    modo=1;
    
    quantidadeQuartos;
    quantidadeAdultos;
    quantidadeCriancas;
    quantidadeDeDiariasUtilizadas = [];
    planosDasDiarias = [];
    validadeDasDiarias = [];

    @wire(CurrentPageReference)
    getStateParameters(currentPageReference) {
        if (currentPageReference) {
            this.recordId = currentPageReference.state.recordId;
        }
    }

    labels = {
        telaDeResgateDiariasTitulo,
        telaDeResgateDiariasPalavraAdultos,
        telaDeResgateDiariasPalavraCriancas,
        telaDeResgateDiariasPalavraQuartos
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
        obterInformacoesResgate({resgateId : this.recordId, numeroDaReserva : this.numeroDaReserva})
        .then(result => {
            this.resgate = result.resgate;
            this.checkIn = result.checkIn;
            this.checkOut = result.checkOut;
            this.hospedes = result.hospedes;
            console.log('HOSPEDES ' + JSON.stringify(this.hospedes))
            this.dadosDiaria = result.dadosDiaria;
            this.itensDeResgate = result.itensDeResgate;
            this.quartosSelecionados = result.quartosSelecionados;
            
            this.obterQuantidadeDeQUartosEHospedes(result);
            this.verificarStatusDaReserva();
            this.verificarStatusDPoliticaCancelamento();
            this.obterDescricaoDeHoteis();
            //this.carregouDados = true;
        }).catch(error => {
            console.log('ERRO:' + error);
        });
    }

    verificarStatusDaReserva() {
        if(this.resgate.Status__c.includes("Confirmado")){
            this.StatusClass = 'confirmadoStatusClass';
        }
        else if(this.resgate.Status__c.includes("Cancelado")) {
            this.StatusClass = 'canceladoStatusClass';
        }
        else if(this.resgate.Status__c.includes("Utilizado")) {
            this.StatusClass = 'utilizadoStatusClass';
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
            this.atribuirOcupacaoMaximaDosQuartos();
            this.atribuirIconeOcupacaoMaxima();
            this.obterListaDivididaDeComodidades();
            this.carregouDados = true
        }).catch(error => {
            console.log('ERRO:' + error);
        }).finally(() => {
            this.loadSpinner = false;
        });
    }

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

        result.hospedes.forEach(hospede => {
            if( hospede.Tipo__c == 'Adulto'){
                adulto = adulto + 1;
            }
            else if( hospede.Tipo__c == 'Criança') {
                crianca = crianca + 1;
            }
        });

        this.quantidadeAdultos = adulto;
        this.quantidadeCriancas = crianca;

    }

    alterarReservaOnclick() {
        this.modalAlterarReservaIsOpen = true;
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
            console.log('Retorno >>>> ' + JSON.stringify(result));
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
            toastErro('Erro inesperado', this, error);
        })

        .finally(() => {
            // this.loadSpinner = false;
        });
    }

    /* verificarTipoCancelamento() {
        let hoje = new Date();
        let dataCheckIn = this.transformarDataFormatoStringParaFormatoData(this.checkIn);
        let dataCancelamentoSemMulta = this.addDays(dataCheckIn,-1);

        if(hoje >= dataCheckIn) {
            this.cancelamentoBloqueado = true;
            return;
        }

        if(dataCancelamentoSemMulta >= hoje) {
            this.cancelamentoSemMulta = true;
        }
        else {
            this.cancelamentoComMulta = true;
        }

        // if(hoje < dataCheckIn) {
        //     if(dataCancelamentoSemMulta >= hoje) {
        //         console.log('CANCELAMENTO SEM MULTA');
        //         this.cancelamentoSemMulta = true;
        //     }
        //     else {
        //         console.log('CANCELAMENTO COM MULTA');
        //         this.cancelamentoComMulta = true;
        //     }

        // }else {
        //     console.log('CANCELAMENTO PROIBIDO');
        //     this.cancelamentoBloqueado = true;
        // }
    } */

    transformarDataFormatoStringParaFormatoData(dataString) {
        let dataFormatoString = dataString.toString();
        let [dia, mes, ano] = dataFormatoString.split('/').map(Number);
        let data = new Date(ano,mes-1,dia);
        return data;
    }

    addDays(date, days)  {
        const copy = new Date(Number(date))
        copy.setDate(date.getDate() + days)
        return copy
    }

    handleModalClose(event) {
        console.log(event.detail);
        this.modalAlterarReservaIsOpen = event.detail.modalAlterarReservaIsOpen;
        this.modalEditarHospedesIsOpen = event.detail.modalEditarHospedesIsOpen;
    }

    closeModalEditHospede(event) {
        this.modalEditarHospedesIsOpen = event.detail;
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
}