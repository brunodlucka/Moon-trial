import { LightningElement, track, api } from 'lwc';
import { toastErro, toastAviso } from 'c/showToast';
import { tokenizarCartaoDeCredito } from 'c/utils';
import { getCardFlag } from 'c/bandeirasCartaoCredito';
import obterInformacoesDoPerfilDePagamento from '@salesforce/apex/AlteracaoPerfilPagamentoController.obterInformacoesDoPerfilDePagamento';
import { mascaraCartaoCredito, retirarMascara, mascaraConta, mascaraAgencia} from 'c/mascaras';
import enviarDadosAlterados from '@salesforce/apex/AlteracaoPerfilPagamentoController.enviarDadosAlterados';
import SucessoMsg from '@salesforce/label/c.msgSucessoAlteracaoFormaPgto';
import BloqueioPeriodoAlteracaoMsg from '@salesforce/label/c.msgBloqueioPeriodoAlteracaoFormaPgto';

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

    get isBancoDevePreencherOperacao(){
        return this.dadosPagina.dadosPagamento.banco == CAIXA_VALUE;
    }

    connectedCallback() {
        this.preecherMapaDeValidacoesPorBanco();
        this.obterInformacoesDoPerfilDePagamento();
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
            if(this.dadosPagina.showModal == true){
                console.log('EDUA'+this.dadosPagina.showModal);
                this.isConfirmVisible = true;
            }
        })
        .catch(error => {
            toastErro('Erro inesperado', this, error);
        }).finally(() => {
            this.spinner.mostrarSpinner = false;
        });
    }

    definirPerfisPagamentosPermitidos() {
        //implementar regras para definição dos perfis
        if(this.dadosPagina.perfilPagamentoAtual != CARTAO_CREDITO){
            this.tiposPagamento.push({ label: CARTAO_CREDITO, value: CARTAO_CREDITO });
            this.tiposPagamento.push({ label: DEBITO_CONTA, value: DEBITO_CONTA });
        }
        else{
            this.tiposPagamento.push({ label: CARTAO_CREDITO, value: CARTAO_CREDITO });
        }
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
            this.dadosPagina.dadosPagamento.conta = "";
            this.dadosPagina.dadosPagamento.dataVencimentoDebitoConta = "";
        }
    }

    alterarBancoHandle(event) {
        this.limparAgenciaEConta();
        let banco = event.detail.value;
        this.dadosPagina.dadosPagamento.banco = banco;
        let digitos = this.quantidadeDigitosPorBancoMap.get(banco);
        this.definirLengthAgenciaEConta(digitos);

        // let dataEscolhidaNula = this.dadosPagina.dadosPagamento.dataVencimentoDebitoConta;
        // if(dataEscolhidaNula.toString() !== 'undefined') {
        //     this.exibirMensagemDePrevisaoDeDebito();
        // }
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
        this.quantidadeDigitosPorBancoMap.set(ITAU_VALUE, {Agencia:4, Conta:7});
        this.quantidadeDigitosPorBancoMap.set(BANCO_DO_BRASIL_VALUE, {Agencia:5, Conta:10});
        this.quantidadeDigitosPorBancoMap.set(SANTANDER_VALUE, {Agencia:4, Conta:10});
        this.quantidadeDigitosPorBancoMap.set(BRADESCO_VALUE, {Agencia:5, Conta:9});
        this.quantidadeDigitosPorBancoMap.set(CAIXA_VALUE, {Agencia:4, Conta:10});
        this.quantidadeDigitosPorBancoMap.set(BANCO_DE_BRASILIA_VALUE, {Agencia:4, Conta:11});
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
            console.log(getCardFlag(value));
        }
    }

    alteracaoDadosHandle(event) {
        console.log('entrei no alteracao');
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
            event.target.value = mascaraAgencia(value, this.dadosPagina.dadosPagamento.banco);
            this.dadosPagina.dadosPagamento.agencia = retirarMascara(event.target.value);
            console.log(this.dadosPagina.dadosPagamento.agencia);
        } else if(name == "contaCorrente") {
            event.target.value = mascaraConta(value, this.dadosPagina.dadosPagamento.banco)
            this.dadosPagina.dadosPagamento.contaCorrente = event.target.value;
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

        this.pedirConfirmacaoAlteracaoClick();
    }

    async iniciarProcessoDeEnvioDados() {
        this.setarPlanoPagamentoEscolhido();
        this.retirarMascaras();
        console.log('--> dadosPagina' + JSON.stringify(this.dadosPagina));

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
        let elements = this.template.querySelectorAll('lightning-input, lightning-combobox');
        elements.forEach(element => {
            if(!element.checkValidity()) {
                element.reportValidity();
                camposObrigatoriosPreenchidos = false;
            }
        });

        /*Validar o aceite dos termos.*/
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

    enviarDados() {
        this.spinner.mostrarSpinner = true;
        enviarDadosAlterados({dadosAlterados : this.dadosPagina})
        .then(response => {
          console.log('EDUARDO' + response.status);
            if(this.ocorreuExcecao(response.status)) {
                toastErro(response.mensagem, this, null);
                return;
            }

            if(response.status == "VALIDACAO") {
                this.showDialog(response.mensagem);
                return;
            }

            if(response.status == "SUCESSO") {
                this.showDialog(response.mensagem);
                this.template.querySelectorAll('lightning-input, lightning-combobox').forEach(element => {
                    if(element.type === 'checkbox' || element.type === 'checkbox-button'){
                      element.checked = false;
                    }else{
                      element.value = null;
                    }      
                  });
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
        this.template.querySelectorAll('lightning-input').forEach(element => {
            if(element.type === 'checkbox' || element.type === 'checkbox-button'){
              element.checked = false;
            }else{
              element.value = null;
            }      
          });
    }

}