import { LightningElement, track, api } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';  

import criarProtocoloECaso from '@salesforce/apex/ConfirmarReservaController.criarProtocoloECaso';
import reservaEmProcessamento from '@salesforce/apex/ConfirmarReservaController.reservaEmProcessamento';
import validacaoReserva from '@salesforce/apex/ConfirmarReservaController.validacaoReserva';
import obterPorIdCasoAndCheckinAndCheckout from '@salesforce/apex/ConfirmarReservaController.obterPorIdCasoAndCheckinAndCheckout';
import isCommunity from '@salesforce/apex/AvisoInadimplenciaController.isCommunity';
import obterIdContratoPai from '@salesforce/apex/AvisoInadimplenciaController.obterIdContratoPai';

import msgProcessamentoMarcacaoReserva            from '@salesforce/label/c.msgProcessamentoMarcacaoReserva';
import modalFalhaMarcacaoEmProcessamento          from '@salesforce/label/c.modalFalhaMarcacaoEmProcessamento';
import modalFalhaReservaDiariasIndisponiveis      from '@salesforce/label/c.modalFalhaReservaDiariasIndisponiveis';
import modalFalhaReservaClienteInadimplente       from '@salesforce/label/c.modalFalhaReservaClienteInadimplente';
import modalFalhaReservaQuartoIndisponível        from '@salesforce/label/c.modalFalhaReservaQuartoIndisponivel';
import modalFalhaReservaOutrosErros               from '@salesforce/label/c.modalFalhaReservaOutrosErros';
import modalFalhaReservaBotaoVoltar               from '@salesforce/label/c.modalFalhaReservaBotaoVoltar';
import modalFalhaReservaBotaoVerificarPendencias  from '@salesforce/label/c.modalFalhaReservaBotaoVerificarPendencias';
import modalFalhaReservaBotaoConfirmarReserva     from '@salesforce/label/c.modalFalhaReservaBotaoConfirmarReserva';
import obterInformacoesResgate from '@salesforce/apex/DetalhesConsultaReservaController.obter';

const RESERVAEMPROCESSAMENTO = "RESERVAEMPROCESSAMENTO";
const DIARIASINDISPONIVEIS = "DIARIASINDISPONIVEIS";
const CLIENTEINADIMPLENTE  = "CLIENTEINADIMPLENTE";
const QUARTOINDISPONIVEL   = "QUARTOINDISPONIVEL";
const OUTROSERROS          = "OUTROSERROS";
const SUCESSO              = "SUCESSO";

export default class BotaoConfirmarReserva extends NavigationMixin(LightningElement) 
{
    label = {
        msgProcessamentoMarcacaoReserva,
        modalFalhaMarcacaoEmProcessamento,
        modalFalhaReservaDiariasIndisponiveis,
        modalFalhaReservaClienteInadimplente,
        modalFalhaReservaQuartoIndisponível,
        modalFalhaReservaOutrosErros,
        modalFalhaReservaBotaoVoltar,
        modalFalhaReservaBotaoVerificarPendencias,
        modalFalhaReservaBotaoConfirmarReserva
    }

    ShowModalProcessando                    = false;
    ShowModalErro                           = false;
    ShowModalSucesso                 = false;
    ShowModalEditarHospedeSucesso    = false;
    retorno                                 = '';
    comunidade                              = false;
    
    parametrosEntradaAlterarReservas;
    quartosSelecionados = [];
    @api resgate = {};
    @api numeroDaReserva;

    @api naoAceitouAcordo;
    @api idDoCaso;
    @api hotel = {};
    @api informacoesadicionaisdohotel = {};
    @api checkin;
    @api checkout;
    @api hospedes;
    @api quartosescolhidos = [];
    @api assinaturasAtivas = [];

    @api hospedesAdultos;
    @api hospedesCriancas;
    @api quantidadeQuartos;
    @api quantidadeDiarias = 0;
    @api quantidadeAssinaturas = 0;

    @api quartosComHospedes;

    @track loadSpinner   = true;
    @track mensagemErro  = '';
    @track labelBotao    = this.label.modalFalhaReservaBotaoVoltar;

    @api checkinformatado;
    @api checkoutformatado;

    @api quantidadeParcelasComplemento;
    @api valorTotalComplemento;
    @api dtProximoVencimento;

    getShowModalErro(){
        return this.ShowModalErro;
    }
    getShowModalProcessamento(){
        return this.ShowModalProcessando;
    }
    getShowModalSucesso(){
        return this.ShowModalSucesso;
    }
    async getComunidade(){
        this.comunidade = await isCommunity();
    }    
    openModalError() {
        this.ShowModalErro = true;
    }
    closeModalError() {    
        this.ShowModalErro = false;
    }
    openModalProcessando(){  
        this.ShowModalProcessando = true;
    }
    closeModalProcessando() {    
        this.ShowModalProcessando = false;
    }
    openModalSucesso(){  
        this.ShowModalSucesso = true;
    }

    async openModalEditarHospedeSucesso(event){

        this.loadSpinner = true;
        await obterInformacoesResgate({resgateId : this.resgate.Id, numeroDaReserva : this.resgate.Numero_da_reserva__c})
        .then(result => {
            
            this.resgate = result.resgate;
            this.quartosSelecionados = result.quartosSelecionados;
            this.parametrosEntradaAlterarReservas = {
                codigoDoHotel: this.resgate.Administracao_Hotelaria__r.Id_do_hotel_Omnibees__c,
                dataDeCheckIn: result.checkIn,
                dataDeCheckOut: result.checkOut,
                numeroDaReserva: this.comunidade ? result.resgate.Numero_da_reserva__c : null,
                numeroDaReservaNoResgate : this.resgate.Numero_da_reserva__c,
                hospedes: result.hospedes,
                quartos: result.quartosSelecionados,
                _recordId: 0,
                dadosDiaria: result.dadosDiaria,
                resgate: this.resgate,
                itensDeResgate: result.itensDeResgate,
                idConta: this.resgate.Conta__c,
            }

            this.ShowModalSucesso = event.detail.modalConfirmacaoReserva;
            this.ShowModalEditarHospedeSucesso = event.detail.modalEditarHospedes;

        }).catch(error => {
            console.error('Erro:' + JSON.stringify(error));
        }).finally(() => {
            this.loadSpinner = false;
        });

        
    }
    fechaModais(event) {
        this.ShowModalSucesso = event.detail.modalConfirmacaoReserva;
        this.ShowModalEditarHospedeSucesso = event.detail.modalEditarHospedes;
    }
    getLabelBotao(){
        return this.labelBotao;
    }

    connectedCallback(){
        this.ShowModalErro        = this.getShowModalErro();
        this.ShowModalProcessando = this.getShowModalProcessamento();
        this.ShowModalSucesso     = this.getShowModalSucesso();
        this.labelBotao           = this.getLabelBotao();
        this.getComunidade();
    }

    obterEstruturaQuartosTarifados() {
        let quartosTarifados = [];
        this.quartosescolhidos.forEach(quarto => {
            quarto.tarifas.forEach(tarifa => {
                let quartoTarifado = {
                    idDoQuarto: quarto.roomId,
                    idDaTarifa: tarifa.ratePlanId,
                    quantidade: tarifa.quantidade,
                    politica  : tarifa.politicas[0].descricao,
                    regimeAlimentacao: tarifa.regimeAlimentacao,
                    extrasIncluidos: tarifa.extrasIncluidos,
                    roomStayCandidateRPH: tarifa.Rph,
                    qtdAdultos: tarifa.Adultos,
                    qtdCriancas: tarifa.Criancas,
                    totalAfterTax: tarifa.TotalAfterTax
                };
                quartosTarifados.push(quartoTarifado);
            })
        })

        return this.ordenarQuartosTarifados(quartosTarifados);
    }

    ordenarQuartosTarifados(quartosTarifados) {
        let quartosOrdenados = quartosTarifados.sort(this.ordenarPorRph);
        return quartosOrdenados;
    }

    ordenarPorRph(quarto1, quarto2) {
        if(quarto1.roomStayCandidateRPH < quarto2.roomStayCandidateRPH) {
            return -1;
        }
        if(quarto1.roomStayCandidateRPH > quarto2.roomStayCandidateRPH) {
            return 1;
        }
        return 0;
    }

    async validarReserva() {
        this.openModalProcessando();

        try {
            this.atualizaObjetoHospedes();

            // comunidade pode falhar
            if (this.comunidade) {
                try {
                    this.idDoCaso = await criarProtocoloECaso();
                } catch (e) {
                    console.error("Erro ao criar protocolo e caso", e);
                    this.tratarErro(OUTROSERROS);
                    return;
                }
            }

            // verifica se já está em processamento
            let retornoProcessamento;
            try {
                retornoProcessamento = await reservaEmProcessamento({
                    idDoCaso: this.idDoCaso,
                    isCommunity: this.comunidade,
                    isRunning: true
                });
            } catch (e) {
                console.error("Erro ao verificar reserva em processamento", e);
                this.tratarErro(OUTROSERROS);
                return;
            }

            if (retornoProcessamento !== SUCESSO) {
                this.tratarErro(retornoProcessamento);
                return;
            }

            // montar parametros de entrada
            const paramEntrada = {
                idDoCaso: this.idDoCaso,
                codigoDoHotel: this.hotel?.hotelCode,
                quartosescolhidos: this.obterEstruturaQuartosTarifados(),
                assinaturasAtivas: (this.assinaturasAtivas?.listaAssinaturas || []).map(a => ({
                    idDaAssinatura: a.id,
                    nomeAssinatura: a.nomeAssinatura,
                    diariasDisponiveis: a.diariasDisponiveis,
                    diariasSelecionadas: a.diariasSelecionadas
                })),
                hospedesDosQuartos: this.hospedes,
                dataDeCheckIn: this.checkin,
                dataDeCheckOut: this.checkout,
                horarioDeCheckIn: this.informacoesadicionaisdohotel?.horario?.horarioDeCheckIn,
                horarioDeCheckOut: this.informacoesadicionaisdohotel?.horario?.horarioDeCheckOut,
                quantidadeDiarias: this.quantidadeDiarias,
                quantidadeParcelasComplemento: this.quantidadeParcelasComplemento,
                valorTotalComplemento: this.valorTotalComplemento,
                dataProximoVencimento: this.dtProximoVencimento
            };

            // chamada de validacao
            let retornoValidacao;
            try {
                retornoValidacao = await validacaoReserva({
                    entrada: paramEntrada,
                    isCommunity: this.comunidade
                });
            } catch (e) {
                console.error("Erro na validacao da reserva", e);
                this.tratarErro(OUTROSERROS);
                return;
            }

            this.retorno = retornoValidacao;

            // buscar dados do resgate atualizados
            try {
                this.resgate = await obterPorIdCasoAndCheckinAndCheckout({
                    entrada: paramEntrada
                });
            } catch (e) {
                console.error("Erro ao obter resgate atualizado", e);
                this.tratarErro(OUTROSERROS);
                return;
            }

            // sucesso
            if (this.retorno === SUCESSO) {
                this.openModalSucesso();
            } else {
                this.tratarErro(this.retorno);
            }

        } catch (e) {
            // qualquer erro inesperado cai aqui
            console.error("Erro inesperado em validarReserva", e);
            this.tratarErro(OUTROSERROS);
        } finally {
            // garante que o modal sempre fecha
            this.closeModalProcessando();
            reservaEmProcessamento({
                idDoCaso: this.idDoCaso,
                isCommunity: this.comunidade,
                isRunning: false
            }).catch(console.error);

        }
    }


    atualizaObjetoHospedes() {
        if (this.quartosComHospedes) {
            let tarifas = [];
            this.hospedes = [];
            
            this.quartosComHospedes.forEach(quarto => {
                quarto.tarifas.forEach(tarifa => {
                    tarifas.push(tarifa);
                });
            });

            tarifas.sort((a, b) => a.Rph - b.Rph);

            tarifas.forEach(tar => {
                this.hospedes.push({
                    hospedes: tar.hospedes
                });
            })
        }
    }

    tratarErro(erro){
        this.labelBotao = this.label.modalFalhaReservaBotaoVoltar;

        switch (erro) {        
            case RESERVAEMPROCESSAMENTO:
                this.mensagemErro = this.label.modalFalhaMarcacaoEmProcessamento;
                break;            
            case DIARIASINDISPONIVEIS:
                this.mensagemErro = this.label.modalFalhaReservaDiariasIndisponiveis;
                break;
            case CLIENTEINADIMPLENTE:
                this.mensagemErro = this.label.modalFalhaReservaClienteInadimplente;
                this.labelBotao = this.label.modalFalhaReservaBotaoVerificarPendencias;
                break;
            case QUARTOINDISPONIVEL:
                this.mensagemErro = this.label.modalFalhaReservaQuartoIndisponível;
                break;
            default:
                this.mensagemErro = this.label.modalFalhaReservaOutrosErros;
          }
          this.openModalError();          
    }

    async redirecionarUsuario(){
        this.closeModalError();

        switch (this.Retorno) {
            case RESERVAEMPROCESSAMENTO:
            case QUARTOINDISPONIVEL:
            case OUTROSERROS:
            case DIARIASINDISPONIVEIS:
                if(this.comunidade){
                    this.navegarParaPesquisaHoteisComunidade();
                }
                else{
                    this.navegarParaPesquisaHoteis();
                }
                break;
            case CLIENTEINADIMPLENTE:
                if(this.comunidade){
                    this.navegarParaConsultarFaturasComunidade();
                }
                else{
                    this.navegarParaContratoPai();
                }
                break;
          }        
    }

    async navegarParaContratoPai(){
        let idContratoPai = await obterIdContratoPai({'recordId' : this.idDoCaso});
        this[NavigationMixin.Navigate]({
			type: 'standard__recordPage',
			attributes: {
				recordId: idContratoPai,
				actionName: 'view'
			}
		});
    }

    navegarParaConsultarFaturasComunidade(){
        this[NavigationMixin.Navigate]({
            type: 'comm__namedPage',
            attributes: {
                pageName: 'consultar-faturas'
            }
        });
    } 

    navegarParaPesquisaHoteisComunidade(){
        this[NavigationMixin.Navigate]({
            type: 'comm__namedPage',
            attributes: {
                pageName: 'reservar'
            }
        });
    }

    navegarParaPesquisaHoteis() {
        this[NavigationMixin.Navigate]({
            type: 'standard__recordPage',
            attributes: {
                recordId: this.idDoCaso,
                objectApiName: 'Case',
                actionName: 'view'
            },
        });
    }
}