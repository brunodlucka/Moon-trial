import { LightningElement, api } from 'lwc';
import { toastAviso, toastErro } from 'c/showToast';
import modalAlterarReservaDataTitulo from'@salesforce/label/c.modalAlterarReservaDataTitulo';
import verificarDisponilidade from '@salesforce/apex/AlterarDataReservaController.verificarDisponilidade';

export default class ModalAlterarReservaEditarData extends LightningElement {
    
/*CONVERTER PARA LABEL */
mensagemDeDataDeCheckInObrigatoria = 'Por favor, selecione a data de check-in.';
mensagemDeDataDeCheckOutObrigatoria = 'Por favor, selecione a data de check-out.';
/*CONVERTER PARA LABEL */

    @api resgate;
    @api informacoesDaReserva;
    @api quantidadeAdultos;
    @api quantidadeCriancas;
    @api quantidadeQuartos;
    @api hotel;

    dataDeCheckIn;
    dataDeCheckOut;
    msgErro;
    msgAlteracao;
    pontuacao;
    diferencaPontuacao;
    ativosDevolvidos;
    showSpinner = false;
    showCloseButton = true;
    
    closeCalendario = false;
    modalAlterarReservaDataMsgIsOpen = false;
    telaAlterarReservaPontuacaoIsOpen = false;

    labels = {
        modalAlterarReservaDataTitulo
    };

    modalIsOpen = {
        modalAlterarReservaIsOpen : true,
        modalEditarHospedesIsOpen : false,
        modalEditarData : false,
    };

    connectedCallback()
    {
        console.log('>>>>>>>> this.quantidadeQuartos: '+this.quantidadeQuartos);
        console.log('>>>>>>>> this.quantidadeCriancas: '+this.quantidadeCriancas);
        console.log('>>>>>>>> this.quantidadeAdultos: '+this.quantidadeAdultos);
        console.log('>>>>>>>> this.hotel: '+JSON.stringify(this.hotel));
    }

    closeModalOnclick() {
        this.modalIsOpen.modalAlterarReservaIsOpen = false;
        this.modalIsOpen.modalEditarHospedesIsOpen = false;
        this.modalIsOpen.modalEditarData = false;
        this.criadorEventosModal();
    }    

    handleVerificarDisponibilidade() {
        
        if(this.validarDatas())
        {
            this.showSpinner = true;
            this.showCloseButton = false;

            let paramEntrada = {
                codigoDoHotel: this.informacoesDaReserva.codigoDoHotel,
                dataDeCheckIn: this.dataDeCheckIn,
                dataDeCheckOut: this.dataDeCheckOut,
                numeroDaReserva: this.informacoesDaReserva.numeroDaReservaNoResgate,
                numeroDoQuarto: this.quantidadeQuartos,
                hospedes: this.informacoesDaReserva.hospedes,
                resgate: this.informacoesDaReserva.resgate
            };

            verificarDisponilidade({entrada: paramEntrada})
            .then(result => 
            {
                this.msgAlteracao = null;
                this.msgErro = null;
                console.log('>>>>>>>>>> result: '+ JSON.stringify(result));
                if(result.msgErro)
                {
                    this.msgErro = result.msgErro;
                    this.modalAlterarReservaDataMsgIsOpen = true;
                    return;              

                }else
                {
                    this.pontuacao = result.pontuacao;
                    this.diferencaPontuacao = result.diferencaPontuacao;
                    this.msgAlteracao = result.msgAlteracao;
                    this.ativosDevolvidos = result.ativosDevolvidos;
                    console.log('>>>>>>>>>>> result.ativosDevolvidos: '+result.ativosDevolvidos);

                    if(!this.msgAlteracao)
                    {
                        this.showCloseButton = true;
                        this.telaAlterarReservaPontuacaoIsOpen = true;
                        this.template.querySelector('[data-id="modalAlterarData"]').classList.add('slds-modal_large');
                    }else
                    {
                        this.modalAlterarReservaDataMsgIsOpen = true;
                    }                       
                }
            })
            .catch(error => {
                console.log('erro 95 ', error);
                this.showCloseButton = true;
            })
            .finally(() => {
                this.showSpinner = false;
            });
        }
    }

    validarDatas() {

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

    exibirMensagemDeDataDeCheckInObrigatoria() {
        toastAviso(this.mensagemDeDataDeCheckInObrigatoria, this);
    }    
    exibirMensagemDeDataDeCheckOutObrigatoria() {
        toastAviso(this.mensagemDeDataDeCheckOutObrigatoria, this);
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
 

    criadorEventosModal() {
        console.log(this.editarCheckinCheckout);
        console.log(this.modalEditarHospedesIsOpen);
        const modalEvents = new CustomEvent('botaoalteradataevent', {
            detail: {
                editarCheckinCheckout : this.editarCheckinCheckout
            }
        })
        this.dispatchEvent(modalEvents);
    }

    alterarReservaEvent(event) {
        this.closeCalendario = true;
        this.dataDeCheckIn = null;
        this.dataDeCheckOut = null;

        setTimeout(() => {
            this.msgRetorno = null;
            this.closeCalendario = false;
            this.modalAlterarReservaDataMsgIsOpen = false;
            this.showCloseButton = true;
        }, 0);
    }
}