import { LightningElement, track, api, wire } from 'lwc';
import { getRecord, getFieldValue } from 'lightning/uiRecordApi';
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
import telaDeDetalhesDaReservaInformativoAlterarHospedes from '@salesforce/label/c.telaDeDetalhesDaReservaInformativoAlterarHospedes';
import telaDeDetalhesDaReservaInformativoAlterarHospedesMobile from '@salesforce/label/c.telaDeDetalhesDaReservaInformativoAlterarHospedesMobile';
import telaDeDetalhesDaReservaNome from '@salesforce/label/c.telaDeDetalhesDaReservaNome';
import nomeArquivoVoucherReserva from'@salesforce/label/c.nomeArquivoVoucherReserva';
import telaDeResgateDiariasMensagemPontosTotais from'@salesforce/label/c.telaDeResgateDiariasMensagemPontosTotais';
import obterInformacoesResgate from '@salesforce/apex/DetalhesConsultaReservaController.obter';
import obterDescricaoDeHoteis from '@salesforce/apex/ObterDescricaoHotelOmnibeesController.executar';
import verificarTipoDeCancelamento from '@salesforce/apex/CancelarReservaOmnibeesController.verificarTipoDeCancelamento';
import gerarVoucher from '@salesforce/apex/DetalhesConsultaReservaController.gerarVoucherEmBase64';
import gerarVoucherDocument from '@salesforce/apex/DetalhesConsultaReservaController.gerarVoucherDocument';
import obterInformativos from '@salesforce/apex/InformativosDaHotelariaUseCase.obterInformativosParaExibir';
import { toastErro, toastAviso, toastSucesso } from 'c/showToast';
import { loadScript } from 'lightning/platformResourceLoader';
import { loadStyle } from 'lightning/platformResourceLoader';
import lightningCalendarCss from '@salesforce/resourceUrl/LightningCalendarOmnibeesOverride';
import downloadjs from '@salesforce/resourceUrl/downloadjs';

import FORM_FACTOR from '@salesforce/client/formFactor';
import LEGADO from '@salesforce/schema/Resgate__c.Legado__c';
const fields = [LEGADO];

import msgAlteracaoDeReservaDataAtualMaiorDataCancelamento from'@salesforce/label/c.msgAlteracaoDeReservaDataAtualMaiorDataCancelamento';

const ERRO_INESPERADO_MSG = "Ocorreu um erro inesperado.";
const DATA_APPLICATION = "data:application/pdf;base64,";
const TIPO_CONTEUDO = "application/pdf";

export default class TelaConsultaDetalhesReserva extends LightningElement {

    mobile = false;
    desktop = false;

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
    @api hotel;

    @track parametrosEntradaAlterarReservas;

    @track cancelamentoComMulta = false;
    @track cancelamentoSemMulta = false;
    @track cancelamentoBloqueado = false;
    @track usuarioComunidade;
    @track informativos = [];
    botaoVoltarVisivel;
    botaoCancelarAlterarVisivel;

    qtdDiariasResgateCancelado;
    valorCreditoComplemento;

    @api recordId;

    @wire(getRecord, { recordId: '$recordId', fields })
    reserva;

    get legado() {
        return getFieldValue(this.reserva.data, LEGADO);
    }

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
    erroAlteracao;

    reservaReembolsavel;
    exibirAlterar;

    listaDeAssinaturasVisivel = true;
    
    isModalOpen = false;
    downloadURL;
    vfPageVoucherUrl;

    get isMobile() {
        return FORM_FACTOR === 'Small';
    }

    get urlsDasImagensDoHotel() {
        return this.informacoesQuarto.urlsDasImagensDoHotel;
    }

    get modo1() {
        return 1;
    }

    get mostrarComplemento() {
        return this.resgate.QuantidadeParcelasComplemento__c && this.resgate.QuantidadeParcelasComplemento__c > 0;
    }

    get formatoParcelamento() {
        return `${this.resgate.QuantidadeParcelasComplemento__c} de R$ ${(this.resgate.ValorComplemento__c / this.resgate.QuantidadeParcelasComplemento__c).toLocaleString('pt-BR', { minimumFractionDigits: 2, maximumFractionDigits: 2 })}`;
    }

    get textoReembolsoResgateCancelado() {
        if (this.resgate && !this.resgate.CancelamentoComMulta__c) {
            if (this.qtdDiariasResgateCancelado) {
                if (this.valorCreditoComplemento) {
                    return `Sua reserva foi cancelada dentro do prazo e você recebeu o reembolso de ${this.qtdDiariasResgateCancelado} ${this.qtdDiariasResgateCancelado == 1 ? 'diária' : 'diárias'} e R$ ${this.valorCreditoComplemento.toLocaleString('pt-BR', { minimumFractionDigits: 2, maximumFractionDigits: 2 })}.`;
                }
    
                return `Sua reserva foi cancelada dentro do prazo e você recebeu o reembolso de ${this.qtdDiariasResgateCancelado} ${this.qtdDiariasResgateCancelado == 1 ? 'diária' : 'diárias'}.`;
            }
        }

        return null;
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
        telaDeDetalhesDaReservaInformativoAlterarHospedes,
        telaDeDetalhesDaReservaInformativoAlterarHospedesMobile,
        telaDeDetalhesDaReservaNome,
        telaDeResgateDiariasTabelaColunaAssinatura,
        telaDeResgateDiariasTabelaColunaValidadeDiarias,
        telaDeResgateDiariasTabelaColunaPlano
    };

    connectedCallback() {

        console.log('RecordId::: ' + this.recordId);

        this.obterDispositivo();

        this.usuarioComunidade = this.isCommunity();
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

    obterDispositivo() {
        const userAgent = window.navigator.userAgent;
        
        const mobileRegex = /Android|webOS|iPhone|iPad|iPod|BlackBerry|IEMobile|Opera Mini/i;
        
        if (mobileRegex.test(userAgent)) {
            this.mobile = true;
        } else {
            this.desktop = true;
        }
    }

    isCommunity() {return this.numeroDaReserva != undefined;}

    visualizarVoucher() {
        if(this.isCommunity()) {
            this.realizarDownloadDoVoucher();
        }
        else {
            if(this.desktop){
                this.renderizarVoucherEmNovaAba();
            }else{
                this.renderizarVoucher();
            }            
        }
    }

    renderizarVoucherEmNovaAba() {
        var url = '/apex/VoucherReservaPdf?reservaId='+this.resgate.Id;
        window.open(url, '_blank');
    }
    renderizarVoucher() {
        var url = '/apex/VoucherReservaPdf?reservaId='+this.resgate.Id;
        window.location.href = url;
    }

    closeModal() {
        this.isModalOpen = false;
    }

    realizarDownloadDoVoucher() {
        this.loadSpinner = true;

        if(this.desktop){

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
        }else{

            gerarVoucherDocument({ resgateId : this.resgate.Id, numeroDaReserva : this.numeroDaReserva})
            .then(result => {

                this.loadSpinner = false;

                if(result == 'excecao') {
                    toastErro(ERRO_INESPERADO_MSG, this, null);
                    return;
                }
                if(result === null || result === '') {
                    toastAviso('Não foi possível gerar o voucher', this);
                    return;
                }

                this.isModalOpen = true;
                this.downloadURL = result;

            }).catch(error => {
                toastErro(ERRO_INESPERADO_MSG, this, error);

            }).finally(() => {
                this.loadSpinner = false;
            });

        }       
    }

    renderedCallback() {
        loadScript(this, downloadjs)
        .then(() => {})
        .catch(error => toastErro(ERRO_INESPERADO_MSG, this, error));
    }

    obterInformacoesResgate() {
        this.loadSpinner = true;
        obterInformacoesResgate({resgateId : this.recordId, numeroDaReserva : this.numeroDaReserva})
        .then(result => {
            this.resgate = result.resgate;
            this.dtAtualMaiorCancelamento = result.dtAtualMaiorCancelamento;
            this.checkIn = result.checkIn;
            this.checkOut = result.checkOut;
            this.hospedes = result.hospedes;
            this.dadosDiaria = result.dadosDiaria;
            this.itensDeResgate = result.itensDeResgate;
            this.quartosSelecionados = result.quartosSelecionados;
            this.qtdDiariasResgateCancelado = result.qtdDiariasResgateCancelado;
            this.valorCreditoComplemento = result.valorCreditoComplemento;
            this.obterQuantidadeDeQUartosEHospedes(result);
            this.verificarStatusDaReserva();
            this.verificarStatusDPoliticaCancelamento();
            this.atribuirNumeroDosQuartos();
            this.atribuirOcupacaDosQuartos();
            this.atribuirListaIconeDeHospedesPorQuarto();
            this.obterDescricaoDeHoteis();
            this.exibirAlterarReserva();
            this.obterInformativos(this.resgate.Administracao_Hotelaria__r.Id_do_hotel_Omnibees__c);
            this.hotel = {
                nomeDoHotel: this.resgate.Administracao_Hotelaria__r.Hotel_Omnibees__c,
                enderecoDoHotel: this.resgate.Administracao_Hotelaria__r.Endereco_do_hotel_Omnibees__c
            };
        }).catch(error => {
            console.error('Erro:' + JSON.stringify(error));
        }).finally(() => {
            this.loadSpinner = false;
        });
    }

    obterInformativos(hotelCode) {
            // let hotelCode = this.resgate.Administracao_Hotelaria__r.Id_do_hotel_Omnibees__c;
            // console.log('Hotel code::: ' + hotelCode);
            obterInformativos({ hotelCode: hotelCode }
            ).then((result) => {
                this.informativos = result;
            }).catch((error) => {
                toastErro(error.body.message, this, error);
            })
        }

    atribuirNumeroDosQuartos() {
        let n = 1;
        this.quartosSelecionados.forEach(quartoSelecionado=>{
            quartoSelecionado.Numero = n;
            n = n+1;
        })
    }

    atribuirOcupacaDosQuartos() {

        this.quartosSelecionados.forEach(quartoSelecionado=>{
            let adulto = 0;
            let crianca = 0;
            this.hospedes.forEach(hospede=>{
                if(hospede.Quarto__c == quartoSelecionado.Numero) {
                    if( hospede.Tipo__c == 'Adulto'){
                        adulto = adulto + 1;
                        quartoSelecionado.Adulto = adulto;
                        quartoSelecionado.TemCrianca = false;
                    }
                    else if( hospede.Tipo__c == 'Criança') {
                        crianca = crianca + 1;
                        quartoSelecionado.Crianca = crianca;
                        quartoSelecionado.TemCrianca = true;
                    }
                }
            })
        })
    }

    atribuirListaIconeDeHospedesPorQuarto() {
        this.quartosSelecionados.forEach(quartoSelecionado=>{
            let adultoList = [];
            let criancaList = [];
            for(let i = 0; i<quartoSelecionado.Adulto; i++) {
                adultoList.push(i);
            }
            if(quartoSelecionado.TemCrianca){
                for(let j = 0; j<quartoSelecionado.Crianca; j++) {
                    criancaList.push(j);
                }
            }
            quartoSelecionado.listaDeAdultos = adultoList;
            quartoSelecionado.listaDeCriancas = criancaList;
        })
    }

    exibirAlterarReserva(){
        if(this.reservaReembolsavel == false || this.isMenorIgualHoje(this.resgate.Data_Cancelamento_Gratis__c)){            
            this.exibirAlterar = false;
        }else{
            this.exibirAlterar = true;
        }
    }

    verificarStatusDaReserva() {
        if(this.resgate.Status__c.includes("Confirmado")){
            this.StatusClass = 'confirmadoStatusClass';
            this.botaoCancelarAlterarVisivel = true;
        }
        else if(this.resgate.Status__c.includes("Cancelado")) {
            this.StatusClass = 'canceladoStatusClass';
            this.botaoCancelarAlterarVisivel = false;
            this.listaDeAssinaturasVisivel = false;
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

                    this.reservaReembolsavel = true;
                }
                else if(tarifa.politicaDeCancelamento.includes('não reembolsável')){
                    tarifa.naoReembolsavel = true;

                    this.reservaReembolsavel = false;
                }
                if(this.isMenorIgualHoje(this.resgate.Data_Cancelamento_Gratis__c)) {
                    tarifa.politicaDeCancelamento = 'Reserva não reembolsável. Em caso de cancelamento ou alteração, será cobrado o valor integral da sua reserva.';
                    tarifa.naoReembolsavel = true;
                    tarifa.reembolsavel = false;

                    this.reservaReembolsavel = false;
                }
            })
        })
    }

    isMenorIgualHoje(date) {
        const today = new Date();
        const [year, month, day] = date.split('-');
        const inputDate = new Date(year, month - 1, day); // (0 = Janeiro, por isso -1)

        today.setHours(0, 0, 0, 0);
        inputDate.setHours(0, 0, 0, 0);

        return inputDate <= today;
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
            this.atribuirUrlsDasImagensDosQuartos();
            this.obterListaDivididaDeComodidades();
            this.carregouDados = true
        }).catch(error => {
            console.error('Erro:' + error);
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

        if(this.dtAtualMaiorCancelamento){
            this.erroAlteracao = msgAlteracaoDeReservaDataAtualMaiorDataCancelamento;
        }
        this.modalAlterarReservaIsOpen = true;
    }

    async cancelarReservaOnClick() {
        await verificarTipoDeCancelamento({resgateId : this.resgate.Id})

        .then(result => {
            if(result.cancelamentoBloqueado) {
                this.cancelamentoBloqueado = true;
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
        });
        
        this.exibirModalDeCancelamento = true;
    }

    voltaraOnclick() {
        this.dispatchEvent(new CustomEvent('voltartelainicial'));
    }

    fechaModais(event) {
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
}