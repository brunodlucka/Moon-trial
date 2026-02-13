import { api, LightningElement, track } from 'lwc';
import { toastErro, toastSucesso, toastAviso } from 'c/showToast';
import alterarHospedes from '@salesforce/apex/AtualizarHospedesController.atualizar';
import obterDadosDoCaso from '@salesforce/apex/SurveyController.obterDadosDoCaso';
import labelModalAlterarHospedesModalMontrealCabecalho from'@salesforce/label/c.labelModalAlterarHospedesModalMontrealCabecalho';
import labelModalAlterarHospedesModalMontrealConteudo from'@salesforce/label/c.labelModalAlterarHospedesModalMontrealConteudo';
import labelModalAlterarHospedesModalMontrealBotaoOK from'@salesforce/label/c.labelModalAlterarHospedesModalMontrealBotaoOK';

import ModalSurveyMontreal from "c/modalSurveyMontreal";

export default class ModalAlterarReservaEditarHospede extends LightningElement {
    modalIsOpen = {
        modalAlterarReservaIsOpen : true,
        modalEditarHospedesIsOpen : false,
        modalEditarData : false
    }

    @track loadSpinner = false;
    @track carregouDados = false;
    @track foraComunidade = false;

    @track checkIn;
    @track checkOut;
    @api informacoesDaReserva;
    @track activeSections = [];
    @track hospedeASairDaReservaObject = {};

    @track dadosDiaria;
    @track quartosSelecionados;
    @track itensDeResgate = [];
    @track hospedes = [];
    @track StatusClass = 'defaultStatusClass';
    @track resgate;

    labels = {
        labelModalAlterarHospedesModalMontrealCabecalho,
        labelModalAlterarHospedesModalMontrealConteudo,
        labelModalAlterarHospedesModalMontrealBotaoOK      
    };

    modo = 1;

    quantidadeQuartos;
    quantidadeAdultos;
    quantidadeCriancas;
    idadesDasCriancas;
    quantidadeDeDiariasUtilizadas = [];
    planosDasDiarias = [];
    validadeDasDiarias = []; 

    closeModalOnclick() {
        if (this.isCommunity()) {
            this.loadSpinner = true;
            document.location.reload();
        } else {
            this.fecharModaisDeAlteracao();
        }
    }

    returnModalOnclick() {
        this.fecharModaisDeAlteracao();
    }

    fecharModaisDeAlteracao() {
        this.modalIsOpen.modalAlterarReservaIsOpen = false;
        this.modalIsOpen.modalEditarHospedesIsOpen = false;
        this.modalIsOpen.modalEditarData = false;
        this.criadorEventosModal();
    }

    criadorEventosModal() {
        const modalEvents = new CustomEvent('edithospedemodal', {
            detail: this.modalIsOpen
        })
        this.dispatchEvent(modalEvents);
    }

    _recordId;
    @api set recordId(recordId) {
        if (recordId !== this._recordId) {
            this._recordId = recordId;
            this.obterInformacoesResgate();
        }
    }

    get recordId() {
        return this._recordId;
    }

    connectedCallback() {
        this.alimentaVariaveisDoComponente();
        if(this.isCommunity()) {
            this.carregouDados = true;
        } else {
            for (const quarto of this.quartosSelecionados) {
                this.activeSections.push(quarto.nomeDoQuarto);
            }
            this.foraComunidade = true;
        }
    }

    alimentaVariaveisDoComponente() {
        this.resgate = this.informacoesDaReserva.resgate; 
        this.checkIn = this.informacoesDaReserva.dataDeCheckIn; 
        this.checkOut = this.informacoesDaReserva.dataDeCheckOut; 
        this.hospedes = this.informacoesDaReserva.hospedes; 
        this.dadosDiaria = this.informacoesDaReserva.dadosDiaria; 
        this.itensDeResgate = this.informacoesDaReserva.itensDeResgate;
        this.quartosSelecionados = this.informacoesDaReserva.quartos; 
        this.obterQuantidadeDeQuartosEHospedes(); 
        this.verificarStatusDaReserva();
        this._recordId = this.informacoesDaReserva._recordId;
    }

    isCommunity() {return this.informacoesDaReserva.numeroDaReserva != undefined;}

    mudaNomeHospede(event) {
        let nomeOriginal = event.target.dataset.recordNomeoriginal;
        let novoNome = event.target.value;
        const dadosInput = {[nomeOriginal] :  novoNome}; 
        if (novoNome != '') {
            this.hospedeASairDaReservaObject = {...this.hospedeASairDaReservaObject, ...dadosInput };
        }
    }

    handleClickConfirmarDados() {
        const hospedeAEntrarDaReserva = [];

        for (const [chave, valor] of Object.entries(this.hospedeASairDaReservaObject)) {
            hospedeAEntrarDaReserva.push({[chave.trim()]: valor}); // Cria um Map<String><String>
        }

        if(hospedeAEntrarDaReserva.length == 0) {
            toastAviso("Altere o nome de algum hóspede para realizar a alteração", this);
            return;
        }

        let entrada = {
            "nomesAlterados": JSON.stringify(hospedeAEntrarDaReserva),
            "codigoDoHotel": this.informacoesDaReserva.codigoDoHotel,
            "dataDeCheckIn" : this.informacoesDaReserva.dataDeCheckIn,
            "dataDeCheckOut" : this.informacoesDaReserva.dataDeCheckOut,
            "numeroDaReserva" : this.obterNumeroDaReserva(),
            "isCommunity" : this.isCommunity(),
            "numeroDeQuartos" : this.quantidadeQuartos,
            "dataCancelamentoGratis" : this.resgate.Data_Cancelamento_Gratis__c
        };
        this.alterarReserva(entrada);
    }

    obterNumeroDaReserva(){
        return this.isCommunity() ? this.informacoesDaReserva.numeroDaReserva : this.informacoesDaReserva.numeroDaReservaNoResgate;
    }

    alterarReserva(entrada) {
        this.loadSpinner = true;
        alterarHospedes({entrada:entrada})
        .then((response) => {
            if (response.includes('Erro')) {
                this.exibirMensagemAlteracaoHospedes(response, 'error');
            } else {
                this.exibirMensagemAlteracaoHospedes(response, 'success');
            }
        })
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
    
    obterQuantidadeDeQuartosEHospedes() {
        this.quantidadeQuartos = this.itensDeResgate.length;
        let adulto = 0;
        let  crianca = 0;

        this.hospedes.forEach(hospede => {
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

    verTodos(event) {
        const roomId = event.target.dataset.recordRoomid;
        for (const quarto of this.quartosSelecionados) {
            if (quarto.idQuarto == roomId && quarto.verMais == true) {
                quarto.verMais = false;
                quarto.labelVerMais = 'MOSTRAR MAIS';
            }
            else if (quarto.idQuarto == roomId && quarto.verMais == false) {
                quarto.verMais = true;
                quarto.labelVerMais = 'MOSTRAR MENOS';
            }
        }
    }

    async exibirMensagemAlteracaoHospedes(msgConteudo, variantIcone) {
        let caseId = null;
        let protocolId = null;

        if (variantIcone === 'success') {
            try {
                const results = await obterDadosDoCaso({ 
                    resgateId: this.resgate?.Id, 
                    assuntoIdExterno: 'AS-0013' 
                });
                if (results) {
                    caseId = results.caseId;
                    protocolId = results.protocolId;
                }
            } catch (error) {
                console.error('Erro ao buscar dados do caso para a pesquisa:', error);
            }
        }

        await ModalSurveyMontreal.open({
            title: this.labels.labelModalAlterarHospedesModalMontrealCabecalho, 
            label: this.labels.labelModalAlterarHospedesModalMontrealCabecalho, 
            content: msgConteudo,
            // okLabel: this.labels.labelModalAlterarHospedesModalMontrealBotaoOK, 
            variant: variantIcone,
            size: 'small',
            resgateId: this.resgate?.Id,
            caseId: caseId,
            protocolId: protocolId
        }).then(() => {
            document.location.reload();
        });
    }
}