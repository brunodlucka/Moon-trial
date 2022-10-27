import { LightningElement, track, api } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';  

import criarProtocoloECaso from '@salesforce/apex/ConfirmarReservaController.criarProtocoloECaso';
import reservaEmProcessamento from '@salesforce/apex/ConfirmarReservaController.reservaEmProcessamento';
import validacaoReserva from '@salesforce/apex/ConfirmarReservaController.validacaoReserva';
import isCommunity from '@salesforce/apex/AvisoInadimplenciaController.isCommunity';
//import consultarInadimplencia from '@salesforce/apex/AvisoInadimplenciaController.consultarInadimplencia'; // vai ser tratado pela classe ConfirmarReservaController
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

    ShowModalProcessando = false;
    ShowModalErro        = false;
    ShowModalSucesso     = false;    
    retorno              = '';
    comunidade           = false;

    @api naoAceitouAcordo;
    @api idDoCaso;
    @api hotel = {};
    @api informacoesadicionaisdohotel = {};
    @api checkin;
    @api checkout;
    @api pontostotaisquartosselecionados;
    @api hospedes;
    @api quartosescolhidos = [];
    @api assinaturasAtivas = [];

    @api hospedesAdultos;
    @api hospedesCriancas;
    @api quantidadeQuartos;
    @api quantidadeDiarias = 0;
    @api quantidadeAssinaturas = 0;

    @track loadSpinner   = true;
    @track mensagemErro  = '';
    @track labelBotao    = this.label.modalFalhaReservaBotaoVoltar;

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
    getLabelBotao(){
        return this.labelBotao;
    }

    connectedCallback(){
        this.ShowModalErro        = this.getShowModalErro();
        this.ShowModalProcessando = this.getShowModalProcessamento();
        this.ShowModalSucesso     = this.getShowModalSucesso();
        this.labelBotao           = this.getLabelBotao();
        this.getComunidade();

        console.log('KAISER-botaoConfirmarReserva: '+ JSON.stringify(this.quartosescolhidos));
        console.log('KAISER-quantidadeDiarias: '+ JSON.stringify(this.quantidadeDiarias));
        console.log('quartosescolhidos 2' + JSON.stringify(this.quartosescolhidos));
        console.log('info add' + JSON.stringify(this.informacoesadicionaisdohotel));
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
                    adultos: tarifa.Adultos,
                    criancas: tarifa.Criancas,
                    amountIncludingMarkup: tarifa.AmountIncludingMarkup,
                    amountIsPackage: tarifa.AmountIsPackage
                };
                quartosTarifados.push(quartoTarifado);
            })
        })
        console.log('quartos tarifados:'+ JSON.stringify(quartosTarifados));
        return quartosTarifados;
    }

    async validarReserva(){
        this.openModalProcessando();

        if(this.comunidade){
            this.idDoCaso = await criarProtocoloECaso();
        }

        this.Retorno = await reservaEmProcessamento({ idDoCaso: this.idDoCaso, isCommunity: this.comunidade, isRunning: true});

        if(this.Retorno != SUCESSO)
        {
            this.tratarErro(this.Retorno);
            this.closeModalProcessando();
            return;
        }

        console.log('KAISER-validarReserva politica:'+JSON.stringify(this.quartosescolhidos));

        let paramEntrada = {
            pontuacao: this.pontostotaisquartosselecionados,
            idDoCaso: this.idDoCaso,
            codigoDoHotel: this.hotel.hotelCode,
            quartosescolhidos: this.obterEstruturaQuartosTarifados(),
            assinaturasAtivas: this.assinaturasAtivas.listaAssinaturas.map(assinatura => ({
                idDaAssinatura: assinatura.id,
                nomeAssinatura: assinatura.nomeAssinatura,
                diariasDisponiveis: assinatura.diariasDisponiveis,
                diariasSelecionadas: assinatura.diariasSelecionadas,
            })),
            hospedesDosQuartos: this.hospedes,
            dataDeCheckIn: this.checkin,
            dataDeCheckOut: this.checkout,
            horarioDeCheckIn: this.informacoesadicionaisdohotel.horario.horarioDeCheckIn,
            horarioDeCheckOut: this.informacoesadicionaisdohotel.horario.horarioDeCheckOut,
            quantidadeDiarias: this.quantidadeDiarias,
        };

        console.log('KAISER-validarReserva paramEntrada:'+JSON.stringify(paramEntrada));

        // incluido abaixo a politica e regime alimentação
        this.Retorno = null;
        this.Retorno = await validacaoReserva({
            entrada: paramEntrada, 
            isCommunity: this.comunidade
        });

        if(this.Retorno == SUCESSO){
           this.openModalSucesso();
        }else{
            this.tratarErro(this.Retorno);
        }
        this.closeModalProcessando();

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
            case OUTROSERROS:
                this.mensagemErro = this.label.modalFalhaReservaOutrosErros;
                break;
            default:
              console.log("erro não esperado... verificar");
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