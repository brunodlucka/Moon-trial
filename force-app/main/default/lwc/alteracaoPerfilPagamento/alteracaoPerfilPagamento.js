import { LightningElement, track, api } from 'lwc';
import { toastErro, toastAviso } from 'c/showToast';
import { tokenizarCartaoDeCredito } from 'c/utils';
import { getCardFlag } from 'c/bandeirasCartaoCredito';
import obterInformacoesDoPerfilDePagamento from '@salesforce/apex/AlteracaoPerfilPagamentoController.obterInformacoesDoPerfilDePagamento';
import { mascaraCartaoCredito, retirarMascara, mascaraConta, mascaraAgencia} from 'c/mascaras';
import enviarDadosAlterados from '@salesforce/apex/AlteracaoPerfilPagamentoController.enviarDadosAlterados';
import obterCasoDaConta from '@salesforce/apex/SurveyController.obterCasoDaConta';
import SucessoMsg from '@salesforce/label/c.msgSucessoAlteracaoFormaPgto';
import BloqueioPeriodoAlteracaoMsg from '@salesforce/label/c.msgBloqueioPeriodoAlteracaoFormaPgto';
import { loadScript } from 'lightning/platformResourceLoader';
import jQueryV2 from '@salesforce/resourceUrl/jQueryV2';
import jQueryUIV2 from '@salesforce/resourceUrl/jQueryUIV2';
import jQueryMask from '@salesforce/resourceUrl/jQueryMask';
import obterIdExternoSurvey from '@salesforce/apex/SurveyController.obterIdExternoSurvey';

const CARTAO_CREDITO = "Cartão de Crédito";
const DEBITO_CONTA = "Débito em Conta";

const ITAU = "Itaú";
const ITAU_VALUE = "itau";
const BANCO_DO_BRASIL = "Banco do Brasil";
const BANCO_DO_BRASIL_VALUE = "banco_do_brasil";
const SANTANDER = "Santander";
const SANTANDER_VALUE = "santander";
const BRADESCO = "Bradesco";
const BRADESCO_VALUE = "bradesco";
const CAIXA = "Caixa";
const CAIXA_VALUE = "caixa";
const BANCO_DE_BRASILIA = "Banco de Brasília";
const BANCO_DE_BRASILIA_VALUE = "banco_de_brasilia";

const ERRO_INESPERADO_MSG = "Ocorreu um erro inesperado";


export default class AlteracaoPerfilPagamento extends LightningElement {

    quantidadeDigitosPorBancoMap = new Map();
    tiposPagamento =  []

    label = {
        SucessoMsg,
        BloqueioPeriodoAlteracaoMsg
    }

    planoPagamentoEscolhido = CARTAO_CREDITO;
    bancos =  [
        { label: ITAU, value: ITAU_VALUE },
        { label: BANCO_DO_BRASIL, value: BANCO_DO_BRASIL_VALUE },
        { label: SANTANDER, value: SANTANDER_VALUE },
        { label: BRADESCO, value: BRADESCO_VALUE },
        { label: CAIXA, value: CAIXA_VALUE },
        { label: BANCO_DE_BRASILIA, value: BANCO_DE_BRASILIA_VALUE }
    ]

    @track mostrarTelaPagamentoCartao = true;
    @track mostrarTelaPagamentoDebito = false;
    @track spinner = {mostrarSpinner : false};
    @track dialogMessage;
    @track isDialogVisible;
    @track isDialogVisible2;
    @track isConfirmVisible = false;
    @track showCancelButtonDialog = true;
    @track lengthAgencia;
    @track lengthConta;
    @track dataVencimentoMinima;
    @track dataVencimentoMaxima;
    @track dadosPagina;
    @track carregouDados;
    @track botaoFinalizarDesabilitado = false;
    @api recordId;
    caseId;
    protocolId;
    surveyExternalId;

    get isBancoDevePreencherOperacao(){
        return this.dadosPagina.dadosPagamento.banco == CAIXA_VALUE;
    }

    connectedCallback() {
        this.preecherMapaDeValidacoesPorBanco();
        this.obterInformacoesDoPerfilDePagamento();

        Promise.all([
            loadScript(this, jQueryV2)
        ]).then(() => {
            Promise.all([
                loadScript(this, jQueryUIV2)
            ]).then(() => {
                Promise.all([
                    loadScript(this, jQueryMask)
                ])
            })
        })        
    }

onlyNumericAllowed(event) {
    if(event.keyCode === 69 || event.keyCode === 75 || event.keyCode === 77 || event.keyCode === 66 || event.keyCode === 84){
        event.preventDefault();
    }
}

    obterInformacoesDoPerfilDePagamento() {
        this.spinner.mostrarSpinner = true;
        obterInformacoesDoPerfilDePagamento()
        .then(result => {
            this.dadosPagina = result;
            this.carregouDados = true;
            this.definirPerfisPagamentosPermitidos();
        })
        .catch(error => {
            toastErro('Erro inesperado', this, error);
            console.error(error);
        }).finally(() => {
            this.spinner.mostrarSpinner = false;
        });
    }

    definirPerfisPagamentosPermitidos() {
        this.tiposPagamento = [];
        this.tiposPagamento.push({ label: CARTAO_CREDITO, value: CARTAO_CREDITO });
        if ( !this.opcaoPagamentoAtualEhCartaoCredito() ) {
            this.tiposPagamento.push({ label: DEBITO_CONTA, value: DEBITO_CONTA });
        }   
    }

    opcaoPagamentoAtualEhCartaoCredito(){
        return CARTAO_CREDITO === this.dadosPagina.perfilPagamentoAtual;
    }

    alterarTipoPagamentoHandle(event) {
        this.planoPagamentoEscolhido = event.detail.value;
        if(this.planoPagamentoEscolhido == CARTAO_CREDITO) {
            this.mostrarTelaPagamentoCartao = true;
            this.mostrarTelaPagamentoDebito = false;
            this.limparDadosDePagamentoTipo(DEBITO_CONTA);
        }else {
            this.mostrarTelaPagamentoCartao = false;
            this.mostrarTelaPagamentoDebito = true;
            this.limparDadosDePagamentoTipo(CARTAO_CREDITO);
        }
    }

    limparDadosDePagamentoTipo(tipoPagamento) {
        if(tipoPagamento == CARTAO_CREDITO) {
            this.dadosPagina.dadosPagamento.nomeTitularCartao = "";
            this.dadosPagina.dadosPagamento.numeroCartao = "";
            this.dadosPagina.dadosPagamento.validadeCartao = ""
            this.dadosPagina.dadosPagamento.codigoSegurancaCartao = "";
        }else{
            this.dadosPagina.dadosPagamento.banco = "";
            this.dadosPagina.dadosPagamento.agencia = "";
            this.dadosPagina.dadosPagamento.contaCorrente = "";
            this.dadosPagina.dadosPagamento.dataVencimentoDebitoConta = "";
        }
    }

    alterarBancoHandle(event) {
        this.limparAgenciaEConta();
        let banco = event.detail.value;
        this.dadosPagina.dadosPagamento.banco = banco;
        let digitos = this.quantidadeDigitosPorBancoMap.get(banco);
        this.definirLengthAgenciaEConta(digitos);
        this.insereMascaraAgenciaConta();
    }

    definirLengthAgenciaEConta(digitos) {
        this.lengthAgencia = digitos.Agencia;
        this.lengthConta = digitos.Conta;
    }

    limparAgenciaEConta() {
        let agencia = this.template.querySelector(".agencia");
        let conta = this.template.querySelector(".conta");
        agencia.value = "";
        conta.value = "";
    }

    preecherMapaDeValidacoesPorBanco() {
        this.quantidadeDigitosPorBancoMap.set(ITAU_VALUE, {Agencia:4, Conta:6});
        this.quantidadeDigitosPorBancoMap.set(BANCO_DO_BRASIL_VALUE, {Agencia:4, Conta:6});
        this.quantidadeDigitosPorBancoMap.set(SANTANDER_VALUE, {Agencia:4, Conta:10});
        this.quantidadeDigitosPorBancoMap.set(BRADESCO_VALUE, {Agencia:4, Conta:6});
        this.quantidadeDigitosPorBancoMap.set(CAIXA_VALUE, {Agencia:4, Conta:6});
        this.quantidadeDigitosPorBancoMap.set(BANCO_DE_BRASILIA_VALUE, {Agencia:4, Conta:6});
    }

    pedirConfirmacaoAlteracaoClick() {
        this.isDialogVisible = true;
    }

    confirmAlteracaoCLick(){
        this.isConfirmVisible =true;
    }

    closeModal() {
        this.isDialogVisible = false;
    }

    confirmDetails(){
        this.isDialogVisible = false;
        this.iniciarProcessoDeEnvioDados();
    }

    submitDetails() {
        this.isConfirmVisible = false;
        this.isDialogVisible2 =false;
    }

    setBandeiraCartao(value) {
        let bandeira = getCardFlag(value);
        if(bandeira) {
            this.dadosPagina.dadosPagamento.bandeiraCartao = bandeira;
        }
    }

    alteracaoDadosHandle(event) {
        let name = event.target.name;
        let value = event.target.value;
         if(name == "nomeTitularCartao") {
            this.dadosPagina.dadosPagamento.nomeTitularCartao = value;
        } else if(name == "numeroCartao") {
            event.target.value = mascaraCartaoCredito(value);
            this.setBandeiraCartao(event.target.value);
            this.dadosPagina.dadosPagamento.numeroCartao = event.target.value;
        } else if(name == "validadeCartao") {
            this.dadosPagina.dadosPagamento.validadeCartao = value;
        } else if(name == "codigoSegurancaCartao") {
            this.dadosPagina.dadosPagamento.codigoSegurancaCartao = value;
        } else if(name == "banco") {
            this.dadosPagina.dadosPagamento.banco = value;
        } else if(name == "agencia") {
            this.dadosPagina.dadosPagamento.agencia = value;
        } else if(name == "contaCorrente") {
            this.dadosPagina.dadosPagamento.contaCorrente = value;
        } else if(name == "dataVencimentoDebitoConta") {
            this.dadosPagina.dadosPagamento.dataVencimentoDebitoConta = value;
        } else if(name == "codigoOperacao"){
            this.dadosPagina.dadosPagamento.codigoOperacao = event.target.value;
        }
    }

    async finalizarAssinaturaClick() {
        let camposObrigatoriosPreenchidos = this.validarPreenchimentoDosCampos();
        if(!camposObrigatoriosPreenchidos) {
            toastAviso('Há campos obrigatórios não preenchidos.', this);
            return;
        }

        if (!this.validarErroFormulario()) {
            toastAviso('Formulário possuí campos inválidos.', this);
            return;
        }


        this.pedirConfirmacaoAlteracaoClick();
    }

    async iniciarProcessoDeEnvioDados() {
        this.setarPlanoPagamentoEscolhido();
        this.retirarMascaras();
        if(this.dadosPagina.dadosPagamento.tipoPagamento == CARTAO_CREDITO) {
            try{
                let response = await tokenizarCartaoDeCredito(this.dadosPagina, this.spinner, this);
                this.dadosPagina.paymentProfileToken = response.payment_profile.gateway_token;
            }catch(error){
                this.inserirMascaras();
                return;
            };
        }

        this.enviarDados();
    }

    retirarMascaras() {
        this.dadosPagina.dadosPagamento.numeroCartao = retirarMascara(this.dadosPagina.dadosPagamento.numeroCartao);
    }

    setarPlanoPagamentoEscolhido() {
        this.dadosPagina.dadosPagamento.tipoPagamento = this.planoPagamentoEscolhido;
    }

    validarPreenchimentoDosCampos() {
        let camposObrigatoriosPreenchidos = true;
        let elements = this.template.querySelectorAll('lightning-input, lightning-combobox, input');
        elements.forEach(element => {
            if(!element.checkValidity()) {
                element.reportValidity();
                camposObrigatoriosPreenchidos = false;
            }
        });

        let checkAceites = this.template.querySelectorAll(".custom-check");
        checkAceites.forEach(element => {
            if(!element.checked) {
                element.setCustomValidity("Para continuar, aceite os termos.");
                element.reportValidity();
                camposObrigatoriosPreenchidos = false;
            }
        })

        return camposObrigatoriosPreenchidos;
    }

    validarErroFormulario() {
        return this.template.querySelector('.slds-has-error') !== null ? false : true;
    }    

    enviarDados() {
        this.spinner.mostrarSpinner = true;
        enviarDadosAlterados({dadosAlterados : this.dadosPagina})
        .then(response => {
            if(this.ocorreuExcecao(response.status)) {
                toastErro(response.mensagem, this, null);
                return;
            }

            if(response.status == "VALIDACAO") {
                this.showDialog(response.mensagem);
                this.buscarDadosDoCaso()
                return;
            }

            if(response.status == "SUCESSO") {
                this.showDialog(response.mensagem);
                this.template.querySelectorAll('lightning-input, lightning-combobox, input').forEach(element => {
                    if(element.type === 'checkbox' || element.type === 'checkbox-button'){
                      element.checked = false;
                    }else{
                      element.value = null;
                    }
                  });
                this.buscarDadosDoCaso().then(()=>console.log('okkk')).catch(console.error)
            }
        })
        .catch(error => {
            toastErro(ERRO_INESPERADO_MSG, this, error);
        }).finally(()=>{
            this.spinner.mostrarSpinner = false;
        })
    }

    showDialog(message) {
        this.dialogMessage = message;
        this.isDialogVisible2 = true;
    }

    ocorreuExcecao(status) {return status == "EXCECAO";}

    limparCampos(){
        this.template.querySelectorAll('lightning-input, lightning-combobox, input').forEach(element => {
            if(element.type === 'checkbox' || element.type === 'checkbox-button'){
              element.checked = false;
            }else{
              element.value = null;
            }
          });
    }

    insereMascaraAgenciaConta() {
        const agencia = this.template.querySelector('.agencia');
        const conta = this.template.querySelector('.conta');
        const banco = this.dadosPagina.dadosPagamento.banco;

        if (banco == 'banco_do_brasil') {
            $(agencia).mask('0000-A')        
            $(conta).mask('0000999-0')
        } else if (banco == 'bradesco') {
            $(agencia).mask('0000-0') 
            $(conta).mask('0000999-0')
        } else if (banco == 'caixa') {
            $(agencia).mask('0000') 
            $(conta).mask('00009999-0')
        } else if (banco == 'itau') {
            $(agencia).mask('0000') 
            $(conta).mask('0000999-0')
        } else if (banco == 'santander') {
            $(agencia).mask('0000') 
            $(conta).mask('00000000-0')          
        } else if (banco == 'banco_de_brasilia') {
            $(agencia).mask('0000') 
            $(conta).mask('0000999-0')
        }
    }

    validaAgencia(event) {
        if (event.target.value.endsWith('-')) {
            event.target.value = event.target.value.replace('-', '');
        }
        
        const agencia = event.target.value;
        const divAgencia = this.template.querySelector('.divAgencia');
        const erroAgencia = this.template.querySelector('.erroAgencia');

        if (!agencia) {
            $(divAgencia).addClass('slds-has-error');
            $(erroAgencia).html('Preencha esse campo.');
            $(erroAgencia).show();
        } else if (agencia.length < this.lengthAgencia || agencia.endsWith('-')) {
            $(divAgencia).addClass('slds-has-error');
            $(erroAgencia).html('Agência inválida.');
            $(erroAgencia).show();
        } else {
            $(divAgencia).removeClass('slds-has-error');
            $(erroAgencia).hide();
        }
    }

    async buscarDadosDoCaso() {
        try {
            obterIdExternoSurvey().then(async result=>{
                this.surveyExternalId = result;
                const results = await obterCasoDaConta({ 
                    accountId: this.dadosPagina.dadosCadastrais.id, 
                    assuntoIdExterno: 'AS-0012' 
                });
                if (results) {
                    this.caseId = results.caseId;
                    this.protocolId = results.protocolId;
                }
            })
        } catch (error) {
            console.error('Erro ao buscar dados do caso para a pesquisa:', error);
        }
    }


    validaContaCorrente(event) {
        if (event.target.value.endsWith('-')) {
            event.target.value = event.target.value.replace('-', '');
        }

        const conta = event.target.value;
        const divConta = this.template.querySelector('.divConta');
        const erroConta = this.template.querySelector('.erroConta');

        if (!conta) {
            $(divConta).addClass('slds-has-error');
            $(erroConta).html('Preencha esse campo.');
            $(erroConta).show();
        } else if (conta.length < this.lengthConta || conta.endsWith('-') || !conta.includes('-')) {
            $(divConta).addClass('slds-has-error');
            $(erroConta).html('Conta Corrente inválida.');
            $(erroConta).show();
        } else {
            $(divConta).removeClass('slds-has-error');
            $(erroConta).hide();
        }
    }    

    removeHifen(event) {
        let value = event.target.value;
        if (event.keyCode === 8 && value.endsWith('-')) {
            event.target.value = value.replace('-', '');
        }
    }
}