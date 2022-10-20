import { LightningElement, api } from 'lwc';
import executarAlteracao from '@salesforce/apex/AlterarDataReservaController.executar';
import msgAlterarReservaPeriodoDisponibilidade from '@salesforce/label/c.msgAlterarReservaPeriodoDisponibilidade';
import msgAlterarReservaPontuacaoMaiorSucesso from '@salesforce/label/c.msgAlterarReservaPontuacaoMaiorSucesso';
import msgAlterarReservaPontuacaoMenorSucesso from '@salesforce/label/c.msgAlterarReservaPontuacaoMenorSucesso';
import msgAlterarReservaPontuacaoIgualSucesso from '@salesforce/label/c.msgAlterarReservaPontuacaoIgualSucesso';
import msgAlterarReservaTituloSucesso from '@salesforce/label/c.msgAlterarReservaTituloSucesso';
import isCommunity from '@salesforce/apex/AvisoInadimplenciaController.isCommunity';

import { NavigationMixin } from 'lightning/navigation';  

export default class ModalAlterarReservaEditarDataMensagem extends NavigationMixin(LightningElement) {

    @api erro;
    @api msgAlteracao;
    @api informacoesDaReserva;
    @api checkin;
    @api checkout;
    @api diferencaPontuacao;
    @api ativosDevolvidos;
    @api assinaturasAtivas;
    @api totalDiariasSelecionadas;
    @api iniciarAcaoAlterarReserva;

    msgFinal;
    tituloFinal;
    showSpinner = false;
    showCloseButton = true;
    listaAssinaturas = [];
    comunidade = false;
    
    labels = {
        msgAlterarReservaPeriodoDisponibilidade,
    };   

    connectedCallback()
    {
        console.log('>>>>>>>>>>> this.totalDiariasSelecionadas: '+this.totalDiariasSelecionadas);
        console.log('>>>>>>>>>>> this.msgAlteracao: '+this.msgAlteracao);
        console.log('>>>>>>>>>>> this.diferencaPontuacao: '+this.diferencaPontuacao);
        console.log('>>>>>>>>>>> this.ativosDevolvidos: '+JSON.stringify(this.ativosDevolvidos));
        console.log('>>>>>>>>>>> this.informacoesDaReserva: '+JSON.stringify(this.informacoesDaReserva));

        if(this.assinaturasAtivas != null)
        {
            this.listaAssinaturas = this.assinaturasAtivas.listaAssinaturas.map(assinatura => ({
                id: assinatura.id,
                nomeAssinatura: assinatura.nomeAssinatura,
                diariasDisponiveis: assinatura.diariasDisponiveis,
                diariasSelecionadas: assinatura.diariasSelecionadas,
            }));
            console.log('>>>>>>>>>>> this.listaAssinaturas: '+JSON.stringify(this.listaAssinaturas));
        }


        if(this.iniciarAcaoAlterarReserva)
        {
            this.getComunidade();
            this.alterarReserva();
        }

    }
    
    async getComunidade(){
        this.comunidade = await isCommunity();
    } 

    modalIsOpen = {
        modalAlterarReservaDataMsgIsOpen : true,
        modalEditarData : true,
    }

    closeModalOnclick() {
        this.modalIsOpen.modalAlterarReservaDataMsgIsOpen = false;
        this.modalIsOpen.modalEditarData = false;
        this.criadorEventosModal();
    }

    refreshPageOnClick()
    {                       
        this.showSpinner = true;
        if(this.comunidade){
            this.navegarParaMinhaReservasComunidade();
        }
        else{                
            this.navegarParaTelaDaReserva();
        }        

    }
    
    navegarParaMinhaReservasComunidade(){
        this[NavigationMixin.Navigate]({
            type: 'comm__namedPage',
            attributes: {
                name: 'Minhas_Reservas__c'
            }
        });
    }   

    navegarParaTelaDaReserva(){
        this[NavigationMixin.Navigate]({
			type: 'standard__recordPage',
			attributes: {
				recordId: this.informacoesDaReserva._recordId,
                objectApiName: 'Resgate__c',
				actionName: 'view',
                nooverride: 1
			}
		});
    }

    criadorEventosModal() {
        const modalEvents = new CustomEvent('modalmensagemevt', {
            detail: {
                modalAlterarReservaMsgIsOpen : this.modalIsOpen.modalAlterarReservaDataMsgIsOpen,
                modalEditarData : this.modalIsOpen.modalEditarData
            }
        })
        this.dispatchEvent(modalEvents);
    }

    async alterarReserva() {
        this.showSpinner = true;
        this.showCloseButton = false;

        let paramEntrada = {
            codigoDoHotel: this.informacoesDaReserva.codigoDoHotel,
            dataDeCheckIn: this.checkin,
            dataDeCheckOut: this.checkout,
            numeroDaReserva: this.informacoesDaReserva.numeroDaReservaNoResgate,
            numeroDoQuarto: this.informacoesDaReserva.itensDeResgate.length,
            hospedes: this.informacoesDaReserva.hospedes,
            resgate: this.informacoesDaReserva.resgate,
            diferencaPontuacao: this.diferencaPontuacao,
            ativosDevolvidos: this.ativosDevolvidos,
            listaAssinaturas: this.listaAssinaturas
        };

        executarAlteracao({entrada: paramEntrada})
        .then((result) => {
            this.preencherMensagemFinal();
        })
        .catch((error) => {
            console.log(error);
        }).finally(() => {
            this.showSpinner = false;
            this.iniciarAcaoAlterarReserva = false;
        })
    }

    preencherMensagemFinal() 
    {
        this.msgAlteracao = null;
        this.msgFinal = msgAlterarReservaPontuacaoIgualSucesso;
        this.tituloFinal = this.formatLabel(msgAlterarReservaTituloSucesso, this.informacoesDaReserva.numeroDaReservaNoResgate); 

        if(this.diferencaPontuacao < 0)
        {
            this.msgFinal = this.formatLabel(msgAlterarReservaPontuacaoMenorSucesso, this.ativosDevolvidos.length);

        }else if(this.diferencaPontuacao > 0)
        {
            this.msgFinal = this.formatLabel(msgAlterarReservaPontuacaoMaiorSucesso, this.totalDiariasSelecionadas);
        }
    }

    formatLabel(stringToFormat, ...formattingArguments) {
        if (typeof stringToFormat !== 'string') throw new Error('\'stringToFormat\' must be a String');
        return stringToFormat.replace(/{(\d+)}/gm, (match, index) =>
            (formattingArguments[index] === undefined ? '' : `${formattingArguments[index]}`));
    }    
}