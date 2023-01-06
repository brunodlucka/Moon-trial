import { LightningElement, track, wire } from 'lwc';
import { loadStyle } from 'lightning/platformResourceLoader';
import { CurrentPageReference } from 'lightning/navigation';
import { getCardFlag } from 'c/bandeirasCartaoCredito';
import { toastAviso, toastErro } from 'c/showToast';
import { cpfValido, tokenizarCartaoDeCredito } from 'c/utils';
import { mascaraTelefone, mascaraCpf, mascaraCep, mascaraCartaoCredito, retirarMascara, mascaraConta, mascaraAgencia } from 'c/mascaras';

import obterInformacoesDoProcessoDeAssinaturaDoCliente from '@salesforce/apex/PaginaAceiteController.obterInformacoesDoProcessoDeAssinaturaDoCliente';
import enviarDadosBancarios from '@salesforce/apex/PaginaAceiteController.enviarDadosBancarios';
import msgmDataDeDebitoEmConta from '@salesforce/label/c.msgmDataDeDebitoEmConta';
import lightningCalendarCss from '@salesforce/resourceUrl/LightningCalendarOverride';

import infoAssinatura from '@salesforce/label/c.txtTermosAceitesInfoAssinatura';
import renovacaoAssinatura from '@salesforce/label/c.txtTermosAceitesRenovacaoAssinatura';
import isencaoAssinatura from '@salesforce/label/c.txtTermosAceitesIsencaoAssinatura';
import utilizacaoAssinatura from '@salesforce/label/c.txtTermosAceitesUtilizacaoAssinatura';
import validadecaoAssinatura from '@salesforce/label/c.txtTermosAceitesValidadeAssinatura';
import mensagemCobrancaValidacaoDadosBancarios from '@salesforce/label/c.msgDisplayValorTaxaVerificacao';
import txtArrependimento from '@salesforce/label/c.txtArrependimento';
import atualizarAntesDaIntegracao from '@salesforce/apex/PaginaAceiteController.atualizaContaEContatoAntesDaIntegracao';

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

export default class PaginaAceite extends LightningElement {
    quantidadeDigitosPorBancoMap = new Map();
    activeSections = ['Dados de Pagamento'];

    // tiposPagamento = [
    //     { label: CARTAO_CREDITO, value: CARTAO_CREDITO },
    //     { label: DEBITO_CONTA, value: DEBITO_CONTA }
    // ]

    tiposPagamento = [
        { label: CARTAO_CREDITO, value: CARTAO_CREDITO }
    ]

    bancos = [
        { label: ITAU, value: ITAU_VALUE },
        { label: BANCO_DO_BRASIL, value: BANCO_DO_BRASIL_VALUE },
        { label: SANTANDER, value: SANTANDER_VALUE },
        { label: BRADESCO, value: BRADESCO_VALUE },
        { label: CAIXA, value: CAIXA_VALUE },
        { label: BANCO_DE_BRASILIA, value: BANCO_DE_BRASILIA_VALUE },
    ]

    planoPagamentoEscolhido = CARTAO_CREDITO;

    @track _infoAssinatura = infoAssinatura;
    @track _renovacaoAssinatura = renovacaoAssinatura;
    @track _isencaoAssinatura = isencaoAssinatura;
    @track _utilizacaoAssinatura = utilizacaoAssinatura;
    @track _validadecaoAssinatura = validadecaoAssinatura;
    @track _mensagemCobrancaValidacaoDadosBancarios = mensagemCobrancaValidacaoDadosBancarios;
    @track _txtArrependimento = txtArrependimento;

    @track dialogMessage;
    @track isDialogVisible;
    @track mostrarTelaPagamentoCartao = true;
    @track mostrarTelaPagamentoDebito = false;
    @track spinner = { mostrarSpinner: false };
    @track carregouDados = false;
    @track lengthAgencia;
    @track lengthConta;
    @track dadosPagina;
    @track botaoFinalizarDesabilitado = false;
    @track dataVencimentoMinima;
    @track dataVencimentoMaxima;
    @track respostaDosProcessosSalesforce = {};

    get isBancoDevePreencherOperacao() {
        return this.dadosPagina.dadosPagamento.banco == CAIXA_VALUE;
    }

    connectedCallback() {
        this.preecherMapaDeValidacoesPorBanco();
        this.obterInformacoesDoProcessoDeAssinaturaDoCliente();
    }

    renderedCallback() {
        console.log(lightningCalendarCss);
        Promise.all([
            loadStyle(this, lightningCalendarCss)
        ])
    }

    currentPageReference = null;
    quoteId = null;

    @wire(CurrentPageReference)
    getStateParameters(currentPageReference) {
        if (currentPageReference) {
            let urlStateParameters = currentPageReference.state;
            this.quoteId = urlStateParameters.p;
        }
    }

    exibirMensagemDePrevisaoDeDebito() {
        let diasASomar = 0;
        let dataEscolhida = '';
        //let mensagemDaData = "*O débito da sua assinatura ocorrerá na sua conta bancária todo dia DATA de cada mês.";
        let mensagemDaData = msgmDataDeDebitoEmConta;
        if (this.dadosPagina.dadosPagamento.banco == ITAU || this.dadosPagina.dadosPagamento.banco == BANCO_DO_BRASIL || this.dadosPagina.dadosPagamento.banco == SANTANDER || this.dadosPagina.dadosPagamento.banco == CAIXA) {
            diasASomar = 5;
        } else {
            diasASomar = 4;
        }

        dataEscolhida = this.dadosPagina.dadosPagamento.dataVencimentoDebitoConta;
        let dataEscolhidaFormatada = new Date(dataEscolhida);
        let dataDoDebito = this.addDays(dataEscolhidaFormatada, diasASomar);
        let mensagem = mensagemDaData.replace('{0}', dataDoDebito.getDate());
        this.template.querySelector(".mensagemDiaDoDebito").innerText = mensagem;
    }

    obterInformacoesDoProcessoDeAssinaturaDoCliente() {
        this.spinner.mostrarSpinner = true;
        obterInformacoesDoProcessoDeAssinaturaDoCliente({ quoteId: this.quoteId })
            .then(result => {
                this.dadosPagina = result;
                console.log(JSON.stringify(this.dadosPagina));
                if (this.ocorreuExcecao(this.dadosPagina.status)) {
                    toastErro(this.dadosPagina.mensagem, this, null);
                    return;
                }

                this.dadosPagina.quoteId = this.quoteId;
                this.calcularIntervaloVencimentoDebito();
                this.inserirMascaras();
                this.botaoFinalizarDesabilitado = this.dadosPagina.dadosDePagamentoEnviado;
                this.carregouDados = true;
            })
            .catch(error => {
                toastErro(ERRO_INESPERADO_MSG, this, error);
            }).finally(() => {
                this.spinner.mostrarSpinner = false;
            });
    }

    alterarTipoPagamentoHandle(event) {
        this.planoPagamentoEscolhido = event.detail.value;
        if (this.planoPagamentoEscolhido == CARTAO_CREDITO) {
            this.mostrarTelaPagamentoCartao = true;
            this.mostrarTelaPagamentoDebito = false;
            this.limparDadosDePagamentoTipo(DEBITO_CONTA);
        } else {
            this.mostrarTelaPagamentoCartao = false;
            this.mostrarTelaPagamentoDebito = true;
            this.limparDadosDePagamentoTipo(CARTAO_CREDITO);
        }
    }

    alterarBancoHandle(event) {
        this.limparAgenciaEConta();
        let banco = event.detail.value;
        this.dadosPagina.dadosPagamento.banco = banco;
        let digitos = this.quantidadeDigitosPorBancoMap.get(banco);
        this.definirLengthAgenciaEConta(digitos);

        let dataEscolhida = this.dadosPagina.dadosPagamento.dataVencimentoDebitoConta;

        if (dataEscolhida && dataEscolhida.toString() !== 'undefined') {
            this.exibirMensagemDePrevisaoDeDebito();
        }
    }

    alterarDiaVencimentoHandle(event) {
        let diaVencimento = event.detail.value;
        this.dadosPagina.dadosPagamento.diaVencimento = diaVencimento;
    }

    alteracaoDadosHandle(event) {
        let name = event.target.name;
        let value = event.target.value;
        if (name == "nome") {
            this.dadosPagina.dadosCadastrais.nome = value;
        } else if (name == "sobreNome") {
            this.dadosPagina.dadosCadastrais.sobreNome = value;
        } else if (name == "cpf") {
            event.target.value = mascaraCpf(value);
            this.dadosPagina.dadosCadastrais.cpf = event.target.value;
        } else if (name == "email") {
            this.dadosPagina.dadosCadastrais.email = value;
        } else if (name == "celular") {
            event.target.value = mascaraTelefone(value);
            this.dadosPagina.dadosCadastrais.celular = event.target.value;
        } else if (name == "dataNascimento") {
            this.dadosPagina.dadosCadastrais.dataNascimento = value;
        } else if (name == "cep") {
            event.target.value = mascaraCep(value);
            this.dadosPagina.dadosCadastrais.cep = event.target.value;
        } else if (name == "logradouro") {
            this.dadosPagina.dadosCadastrais.logradouro = value;
        } else if (name == "numero") {
            this.dadosPagina.dadosCadastrais.numero = value;
        } else if (name == "bairro") {
            this.dadosPagina.dadosCadastrais.bairro = value;
        } else if (name == "complemento") {
            this.dadosPagina.dadosCadastrais.complemento = value;
        } else if (name == "cidade") {
            this.dadosPagina.dadosCadastrais.cidade = value;
        } else if (name == "estado") {
            this.dadosPagina.dadosCadastrais.estado = value;
        } else if (name == "nomeTitularCartao") {
            this.dadosPagina.dadosPagamento.nomeTitularCartao = value;
        } else if (name == "numeroCartao") {
            event.target.value = mascaraCartaoCredito(value);
            this.setBandeiraCartao(event.target.value);
            this.dadosPagina.dadosPagamento.numeroCartao = event.target.value;
        } else if (name == "validadeCartao") {
            this.dadosPagina.dadosPagamento.validadeCartao = value;
        } else if (name == "codigoSegurancaCartao") {
            this.dadosPagina.dadosPagamento.codigoSegurancaCartao = value;
        } else if (name == "banco") {
            this.dadosPagina.dadosPagamento.banco = value;
        } else if (name == "agencia") {
            event.target.value = mascaraAgencia(value, this.dadosPagina.dadosPagamento.banco);
            this.dadosPagina.dadosPagamento.agencia = retirarMascara(event.target.value);
        } else if (name == "contaCorrente") {
            event.target.value = mascaraConta(value, this.dadosPagina.dadosPagamento.banco)
            this.dadosPagina.dadosPagamento.contaCorrente = event.target.value;
        } else if (name == "dataVencimentoDebitoConta") {
            this.dadosPagina.dadosPagamento.dataVencimentoDebitoConta = value;
            this.exibirMensagemDePrevisaoDeDebito();
        } else if (name == "codigoOperacao") {
            this.dadosPagina.dadosPagamento.codigoOperacao = event.target.value;
        }
    }

    async finalizarAssinaturaClick() {
        if (this.botaoFinalizarDesabilitado) { return; }
        let camposObrigatoriosPreenchidos = this.validarPreenchimentoDosCampos();
        if (!camposObrigatoriosPreenchidos) {
            toastAviso('Há campos obrigatórios não preenchidos.', this);
            return;
        }

        if (!cpfValido(this.dadosPagina.dadosCadastrais.cpf)) {
            toastAviso('O CPF digitado é inválido!.', this);
            return;
        }

        this.setarPlanoPagamentoEscolhido();
        this.retirarMascaras();

        this.spinner.mostrarSpinner = true;
        this.respostaDosProcessosSalesforce = await atualizarAntesDaIntegracao({ paginaAceite: this.dadosPagina });
        console.log('resposta dos processos salesforce >>>>' +JSON.stringify(this.respostaDosProcessosSalesforce));

        if (this.ocorreuExcecao(this.respostaDosProcessosSalesforce.status)) {
            this.spinner.mostrarSpinner = false;
            toastErro(this.respostaDosProcessosSalesforce.mensagem, this, null);
            return;
        }

        if (this.dadosPagina.dadosPagamento.tipoPagamento == CARTAO_CREDITO) {
            try {
                let response = await tokenizarCartaoDeCredito(this.dadosPagina, this.spinner, this);
                this.dadosPagina.paymentProfileToken = response.payment_profile.gateway_token;
            } catch (error) {
                this.inserirMascaras();
                this.spinner.mostrarSpinner = false;
                return;
            };
        }

        this.enviarDados();
    }

    enviarDados() {
        console.log('se entrou aqui no enviarDados() >>>');
        this.spinner.mostrarSpinner = true;
        enviarDadosBancarios({ paginaAceite: this.dadosPagina })
            .then(response => {
                console.log('response do enviarDados >>>>>' + JSON.stringify(response));
                if (this.ocorreuExcecao(response.status)) {
                    toastErro(response.mensagem, this, null);
                    return;
                }

                if (response.status == "VALIDACAO") {
                    this.showDialog(response.mensagem);
                    return;
                }

                if (response.status == "SUCESSO") {
                    this.botaoFinalizarDesabilitado = true;
                    this.showDialog(response.mensagem);
                }
            })
            .catch(error => {
                toastErro(ERRO_INESPERADO_MSG, this, error);
            }).finally(() => {
                this.spinner.mostrarSpinner = false;
                this.inserirMascaras();
            })
    }

    showDialog(message) {
        this.dialogMessage = message;
        this.isDialogVisible = true;
    }

    closeModalClick(event) {
        if (event.detail !== 1) {
            this.isDialogVisible = false;
        }

        if (this.botaoFinalizarDesabilitado) {
            window.open('https://beta-viagensmontreal.clubemontreal.com.br/confirmacao-sales', '_self');
        }
    }

    setBandeiraCartao(value) {
        let bandeira = getCardFlag(value);
        if (bandeira) {
            this.dadosPagina.dadosPagamento.bandeiraCartao = bandeira;
        }
    }

    inserirMascaras() {
        this.dadosPagina.dadosCadastrais.celular = mascaraTelefone(this.dadosPagina.dadosCadastrais.celular);
        this.dadosPagina.dadosCadastrais.cpf = mascaraCpf(this.dadosPagina.dadosCadastrais.cpf);
        this.dadosPagina.dadosCadastrais.cep = mascaraCep(this.dadosPagina.dadosCadastrais.cep);
    }

    retirarMascaras() {
        this.dadosPagina.dadosCadastrais.cpf = retirarMascara(this.dadosPagina.dadosCadastrais.cpf);
        this.dadosPagina.dadosCadastrais.celular = retirarMascara(this.dadosPagina.dadosCadastrais.celular);
        this.dadosPagina.dadosCadastrais.cep = retirarMascara(this.dadosPagina.dadosCadastrais.cep);
        this.dadosPagina.dadosPagamento.numeroCartao = retirarMascara(this.dadosPagina.dadosPagamento.numeroCartao);
    }

    setarPlanoPagamentoEscolhido() {
        this.dadosPagina.dadosPagamento.tipoPagamento = this.planoPagamentoEscolhido;
    }

    validarPreenchimentoDosCampos() {
        let camposObrigatoriosPreenchidos = true;
        let elements = this.template.querySelectorAll('lightning-input, lightning-combobox');
        elements.forEach(element => {
            if (!element.checkValidity()) {
                element.reportValidity();
                camposObrigatoriosPreenchidos = false;
            }
        });

        /*Validar o aceite dos termos.*/
        let checkAceites = this.template.querySelectorAll(".custom-check");
        checkAceites.forEach(element => {
            if (!element.checked) {
                element.setCustomValidity("Para continuar, aceite os termos.");
                element.reportValidity();
                camposObrigatoriosPreenchidos = false;
            }
        })

        return camposObrigatoriosPreenchidos;
    }

    validarQuantidadeDigitosTelefone(event) {
        let element = this.template.querySelector('.celular');
        if (event.target.value.length !== 15) {
            element.setCustomValidity("O número de celular com ddd deve conter 11 dígitos");
            element.reportValidity();
        } else {
            element.setCustomValidity("");
            element.reportValidity();
        }
    }

    calcularIntervaloVencimentoDebito() {
        let dataInicial = this.addDays(new Date(), 10);
        let dataFinal = this.addDays(new Date(), 40);

        this.dataVencimentoMinima = dataInicial.getFullYear() + "-" + (dataInicial.getMonth() + 1) + "-" + dataInicial.getDate();
        this.dataVencimentoMaxima = dataFinal.getFullYear() + "-" + (dataFinal.getMonth() + 1) + "-" + dataFinal.getDate();
    }

    addDays(date, days) {
        const copy = new Date(Number(date))
        copy.setDate(date.getDate() + days)
        return copy
    }

    preecherMapaDeValidacoesPorBanco() {
        this.quantidadeDigitosPorBancoMap.set(ITAU_VALUE, { Agencia: 4, Conta: 7 });
        this.quantidadeDigitosPorBancoMap.set(BANCO_DO_BRASIL_VALUE, { Agencia: 4, Conta: 7 });
        this.quantidadeDigitosPorBancoMap.set(SANTANDER_VALUE, { Agencia: 4, Conta: 10 });
        this.quantidadeDigitosPorBancoMap.set(BRADESCO_VALUE, { Agencia: 6, Conta: 10 });
        this.quantidadeDigitosPorBancoMap.set(CAIXA_VALUE, { Agencia: 4, Conta: 9 });
        this.quantidadeDigitosPorBancoMap.set(BANCO_DE_BRASILIA_VALUE, { Agencia: 4, Conta: 11 });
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

    limparDadosDePagamentoTipo(tipoPagamento) {
        if (tipoPagamento == CARTAO_CREDITO) {
            this.dadosPagina.dadosPagamento.nomeTitularCartao = "";
            this.dadosPagina.dadosPagamento.numeroCartao = "";
            this.dadosPagina.dadosPagamento.validadeCartao = ""
            this.dadosPagina.dadosPagamento.codigoSegurancaCartao = "";
        } else {
            this.dadosPagina.dadosPagamento.banco = "";
            this.dadosPagina.dadosPagamento.agencia = "";
            this.dadosPagina.dadosPagamento.conta = "";
            this.dadosPagina.dadosPagamento.dataVencimentoDebitoConta = "";
        }

    }

    ocorreuExcecao(status) { return status == "EXCECAO"; }
}