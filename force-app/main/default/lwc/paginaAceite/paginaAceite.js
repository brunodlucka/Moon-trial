import { LightningElement, track, wire } from 'lwc';
import { loadStyle } from 'lightning/platformResourceLoader';
import { CurrentPageReference } from 'lightning/navigation';
import { getCardFlag } from 'c/bandeirasCartaoCredito';
import { toastAviso, toastErro } from 'c/showToast';
import { cpfValido, cnpjValido, tokenizarCartaoDeCredito, converterParaFormatoAmericano } from 'c/utils';
import { mascaraTelefone, mascaraCep, mascaraCartaoCredito, retirarMascara } from 'c/mascaras';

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
import labelPaginaAceiteDataProvavelVencimento from '@salesforce/label/c.labelPaginaAceiteDataProvavelVencimento';
import lblPaginaAceiteCampoRecorrencia from '@salesforce/label/c.lblPaginaAceiteCampoRecorrencia';
import lblPaginaAceiteCampoParcelamento from '@salesforce/label/c.lblPaginaAceiteCampoParcelamento';


import { loadScript } from 'lightning/platformResourceLoader';
import jQueryV2 from '@salesforce/resourceUrl/jQueryV2';
import jQueryUIV2 from '@salesforce/resourceUrl/jQueryUIV2';
import jQueryMask from '@salesforce/resourceUrl/jQueryMask';

const CARTAO_CREDITO = "Cartão de Crédito";
const DEBITO_CONTA = "Débito em Conta";
const PIX = 'PIX';
const CICLO_ANUAL = 'Anual';
const CICLO_MENSAL = 'Mensal';
const RECORRENCIA_ANUAL = 'Anual - Cartão de crédito';
const RECORRENCIAL_MENSAL = 'Mensal';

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

    recorrencias = [
        { label: CICLO_ANUAL, value: CICLO_ANUAL },
        { label: CICLO_MENSAL, value: CICLO_MENSAL }
    ]

    parcelamentoOpcoes = [
        { label: '1', value: '1' }
    ];

    tiposPagamento = [
        { label: CARTAO_CREDITO, value: CARTAO_CREDITO },
        { label: DEBITO_CONTA, value: DEBITO_CONTA },
        { label: PIX, value: PIX }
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
    recorrenciaEscolhida = '';
    parcelamentoEscolhido = '';

    @track _infoAssinatura = infoAssinatura;
    @track _renovacaoAssinatura = renovacaoAssinatura;
    @track _isencaoAssinatura = isencaoAssinatura;
    @track _utilizacaoAssinatura = utilizacaoAssinatura;
    @track _validadecaoAssinatura = validadecaoAssinatura;
    @track _mensagemCobrancaValidacaoDadosBancarios = mensagemCobrancaValidacaoDadosBancarios;
    @track _txtArrependimento = txtArrependimento;
    @track _labelPaginaAceiteDataProvavelVencimento = labelPaginaAceiteDataProvavelVencimento;
    @track _lblPaginaAceiteCampoRecorrencia = lblPaginaAceiteCampoRecorrencia;
    @track _lblPaginaAceiteCampoParcelamento = lblPaginaAceiteCampoParcelamento;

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
    @track dataVencimentoDebConta;
    @track tipoContaPJ = false;

    get isBancoDevePreencherOperacao() {
        return this.dadosPagina.dadosPagamento.banco == CAIXA_VALUE;
    }

    get selecaoBancoPendente() {
        if (this.dadosPagina.dadosPagamento.banco) {
            return false;
        } else {
            return true;
        }
    }

    get validadeCartaoMin() {
        const date = new Date();
        const year = date.toLocaleString('default', { year: 'numeric' });
        const month = date.toLocaleString('default', { month: '2-digit' });
        return year + '-' + month;
    }

    connectedCallback() {
        this.preecherMapaDeValidacoesPorBanco();
        this.obterInformacoesDoProcessoDeAssinaturaDoCliente();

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

    renderedCallback() {
        Promise.all([
            loadStyle(this, lightningCalendarCss)
        ])

        this.inserirMascaraNumeroDocumento();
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
        let diasASomar = this.diasASomarDebito(this.dadosPagina.dadosPagamento.banco);
        let dataEscolhida = '';
        let mensagemDaData = msgmDataDeDebitoEmConta;

        dataEscolhida = this.dadosPagina.dadosPagamento.dataVencimentoDebitoConta;
        let dataEscolhidaFormatada = new Date(dataEscolhida.replace(/-/g, '/'));
        let dataDoDebito = this.addDays(dataEscolhidaFormatada, diasASomar);
        let mensagem = mensagemDaData.replace('{0}', dataDoDebito.getDate());
        this.template.querySelector(".mensagemDiaDoDebito").innerText = mensagem;
    }

    obterInformacoesDoProcessoDeAssinaturaDoCliente() {
        this.spinner.mostrarSpinner = true;
        obterInformacoesDoProcessoDeAssinaturaDoCliente({ quoteId: this.quoteId })
            .then(result => {
                this.dadosPagina = result;
                if (this.ocorreuExcecao(this.dadosPagina.status)) {
                    toastErro(this.dadosPagina.mensagem, this, null);
                    return;
                }

                this.tipoContaPJ = this.dadosPagina.dadosCadastrais.tipoDocumento == 'CNPJ';
                this.dadosPagina.quoteId = this.quoteId;
                this.calcularIntervaloVencimentoDebito();
                this.inserirMascaras();
                this.botaoFinalizarDesabilitado = this.dadosPagina.dadosDePagamentoEnviado;
                this.carregouDados = true;
                this.montarLayoutFormaDePagamento();
            })
            .catch(error => {
                console.error(error);
                console.error(JSON.stringify(error));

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
            this.dataVencimentoDebConta = '';
        } else if (this.planoPagamentoEscolhido == DEBITO_CONTA) {
            this.mostrarTelaPagamentoCartao = false;
            this.mostrarTelaPagamentoDebito = true;
            this.limparDadosDePagamentoTipo(CARTAO_CREDITO);
            this.dataVencimentoDebConta = this.dataVencimentoMinima;
            this.dadosPagina.dadosPagamento.dataVencimentoDebitoConta = this.dataVencimentoDebConta;
        } else { // PIX
            this.mostrarTelaPagamentoCartao = false;
            this.mostrarTelaPagamentoDebito = false;
            this.limparDadosDePagamentoTipo(DEBITO_CONTA);
            this.limparDadosDePagamentoTipo(CARTAO_CREDITO);
            this.dataVencimentoDebConta = '';
        }

        this.atualizarOpcoesDinamicasTipoPagamento();
    }

    atualizarOpcoesDinamicasTipoPagamento() {
        this.parcelamentoEscolhido = '';

        if (this.planoPagamentoEscolhido == CARTAO_CREDITO) {
            this.recorrencias = [
                { label: CICLO_ANUAL, value: CICLO_ANUAL },
                { label: CICLO_MENSAL, value: CICLO_MENSAL }
            ]

            if (this.recorrenciaEscolhida == 'Anual') {
                this.parcelamentoOpcoes = [
                    { label: '1', value: '1' },
                    { label: '2', value: '2' },
                    { label: '3', value: '3' },
                    { label: '4', value: '4' },
                    { label: '5', value: '5' },
                    { label: '6', value: '6' },
                    { label: '7', value: '7' },
                    { label: '8', value: '8' },
                    { label: '9', value: '9' },
                    { label: '10', value: '10' },
                    { label: '11', value: '11' },
                    { label: '12', value: '12' }
                ];                
            } else {
                this.parcelamentoOpcoes = [
                    { label: '1', value: '1' }
                ];
            }
        } else if (this.planoPagamentoEscolhido == DEBITO_CONTA) {
            this.recorrencias = [
                { label: CICLO_MENSAL, value: CICLO_MENSAL }
            ]

            this.parcelamentoOpcoes = [
                { label: '1', value: '1' }
            ];
        } else if (this.planoPagamentoEscolhido == PIX) {
            this.recorrencias = [
                { label: CICLO_ANUAL, value: CICLO_ANUAL }
            ]

            this.parcelamentoOpcoes = [
                { label: '1', value: '1' }
            ];
        }
    }

    alterarRecorrenciaHandle(event) {
        this.recorrenciaEscolhida = event.detail.value;
        this.atualizarOpcoesDinamicasTipoPagamento();
    }

    alterarParcelamentoHandleChange(event) {
        this.parcelamentoEscolhido = event.detail.value;
    }

    alterarBancoHandle(event) {
        this.limparAgenciaEConta();
        let banco = event.detail.value;
        this.dadosPagina.dadosPagamento.banco = banco;
        let digitos = this.quantidadeDigitosPorBancoMap.get(banco);
        this.definirLengthAgenciaEConta(digitos);
        this.insereMascaraAgenciaConta();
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
        } else if (name == "numeroDocumento") {
            this.dadosPagina.dadosCadastrais.numeroDocumento = value;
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
            this.dadosPagina.dadosPagamento.agencia = value;
        } else if (name == "contaCorrente") {
            this.dadosPagina.dadosPagamento.contaCorrente = value;
        } else if (name == "dataVencimentoDebitoConta") {
            this.dataVencimentoDebConta = value;
            this.dadosPagina.dadosPagamento.dataVencimentoDebitoConta = this.dataVencimentoDebConta;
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
        
        if (!this.validarErroFormulario()) {
            toastAviso('Formulário possuí campos inválidos.', this);
            return;
        }

        if (this.tipoContaPJ) {
            if (!cnpjValido(this.dadosPagina.dadosCadastrais.numeroDocumento)) {
                toastAviso('O CNPJ digitado é inválido!.', this);
                return;
            }
        } else {
            if (!cpfValido(this.dadosPagina.dadosCadastrais.numeroDocumento)) {
                toastAviso('O CPF digitado é inválido!.', this);
                return;
            }
        }

        this.setarPlanoPagamentoEscolhido();
        this.retirarMascaras();

        this.spinner.mostrarSpinner = true;
        this.respostaDosProcessosSalesforce = await atualizarAntesDaIntegracao({ paginaAceite: this.dadosPagina });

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

    validarErroFormulario() {
        return this.template.querySelector('.slds-has-error') !== null ? false : true;
    }  

    enviarDados() {
        this.dadosPagina.dadosPagamento.recorrencia = this.recorrenciaEscolhida;
        this.dadosPagina.dadosPagamento.parcelamento = this.parcelamentoEscolhido;

        this.spinner.mostrarSpinner = true;
        enviarDadosBancarios({ paginaAceite: this.dadosPagina })
            .then(response => {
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
            window.open('https://www.viagensmontreal.com/confirmacao-sales', '_self');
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
        this.dadosPagina.dadosCadastrais.cep = mascaraCep(this.dadosPagina.dadosCadastrais.cep);
    }

    inserirMascaraNumeroDocumento() {
        const numDoc = this.template.querySelector('.numeroDocumento');

        if (this.tipoContaPJ) {       
            $(numDoc).mask('00.000.000/0000-00'); // mask cnpj
        } else {
            $(numDoc).mask('000.000.000-00'); // mask cpf
        }
    }

    montarLayoutFormaDePagamento(){
        this.planoPagamentoEscolhido = this.dadosPagina.planoPagamentoEscolhido == undefined ? CARTAO_CREDITO : this.dadosPagina.planoPagamentoEscolhido;
        if (this.dadosPagina.planoPagamentoEscolhido == CARTAO_CREDITO && this.dadosPagina.tipoDeRecorrencia == RECORRENCIAL_MENSAL){
            this.recorrencias = [
                { label: CICLO_MENSAL, value: CICLO_MENSAL }
            ]
            this.tiposPagamento = [
                { label: CARTAO_CREDITO, value: CARTAO_CREDITO },
            ]
            this.recorrenciaEscolhida = CICLO_MENSAL;
            this.parcelamentoEscolhido = '1';
            
        } else if (this.dadosPagina.planoPagamentoEscolhido == CARTAO_CREDITO && this.dadosPagina.tipoDeRecorrencia == RECORRENCIA_ANUAL){
            this.recorrencias = [
                { label: CICLO_ANUAL, value: CICLO_ANUAL }
            ]
            this.parcelamentoOpcoes = [
                { label: '1', value: '1' },
                { label: '2', value: '2' },
                { label: '3', value: '3' },
                { label: '4', value: '4' },
                { label: '5', value: '5' },
                { label: '6', value: '6' },
                { label: '7', value: '7' },
                { label: '8', value: '8' },
                { label: '9', value: '9' },
                { label: '10', value: '10' },
                { label: '11', value: '11' },
                { label: '12', value: '12' }
            ];                
            this.tiposPagamento = [
                { label: CARTAO_CREDITO, value: CARTAO_CREDITO },
            ]
            this.recorrenciaEscolhida = CICLO_ANUAL;
            this.parcelamentoEscolhido = this.dadosPagina.parcelamento;
        } else if (this.dadosPagina.planoPagamentoEscolhido == CARTAO_CREDITO){
            this.tiposPagamento = [
                { label: CARTAO_CREDITO, value: CARTAO_CREDITO }
            ]
        }

        if (this.dadosPagina.planoPagamentoEscolhido == PIX){
            this.recorrencias = [
                { label: CICLO_ANUAL, value: CICLO_ANUAL }
            ]
            this.tiposPagamento = [
                { label: PIX, value: PIX },
            ]
            this.recorrenciaEscolhida = CICLO_ANUAL;
            this.parcelamentoEscolhido = '1';
            this.mostrarTelaPagamentoCartao = false;
            this.mostrarTelaPagamentoDebito = false;

        } else if (this.dadosPagina.planoPagamentoEscolhido == DEBITO_CONTA){
            this.recorrencias = [
                { label: CICLO_MENSAL, value: CICLO_MENSAL }
            ]
            this.tiposPagamento = [
                { label: DEBITO_CONTA, value: DEBITO_CONTA },
            ]
            this.recorrenciaEscolhida = CICLO_MENSAL;
            this.parcelamentoEscolhido = '1';
            this.mostrarTelaPagamentoCartao = false;
            this.mostrarTelaPagamentoDebito = true;

        }

        
    }

    retirarMascaras() {
        this.dadosPagina.dadosCadastrais.numeroDocumento = retirarMascara(this.dadosPagina.dadosCadastrais.numeroDocumento);
        this.dadosPagina.dadosCadastrais.celular = retirarMascara(this.dadosPagina.dadosCadastrais.celular);
        this.dadosPagina.dadosCadastrais.cep = retirarMascara(this.dadosPagina.dadosCadastrais.cep);
        this.dadosPagina.dadosPagamento.numeroCartao = retirarMascara(this.dadosPagina.dadosPagamento.numeroCartao);
    }

    setarPlanoPagamentoEscolhido() {
        this.dadosPagina.dadosPagamento.tipoPagamento = this.planoPagamentoEscolhido;
    }

    validarPreenchimentoDosCampos() {
        let camposObrigatoriosPreenchidos = true;
        let elements = this.template.querySelectorAll('lightning-input, lightning-combobox, lightning-radio-group');
        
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

        this.dataVencimentoMinima = converterParaFormatoAmericano(dataInicial);
        this.dataVencimentoMaxima = converterParaFormatoAmericano(dataFinal);
    }

    addDays(date, days) {
        const copy = new Date(date)
        copy.setDate(date.getDate() + days)
        return copy
    }

    diasASomarDebito(banco) {
        let diasASomar = 0;
        switch (banco) {
            case CAIXA_VALUE:
            case SANTANDER_VALUE:
            case BANCO_DE_BRASILIA_VALUE:
                diasASomar = 3;
                break;
            case BRADESCO_VALUE:
            case BANCO_DO_BRASIL_VALUE:
                diasASomar = 4;
                break;
            case ITAU_VALUE:
                diasASomar = 6;
                break;
            default:
                break;
        }        
        return diasASomar;
    }

    preecherMapaDeValidacoesPorBanco() {
        this.quantidadeDigitosPorBancoMap.set(ITAU_VALUE, {Agencia:4, Conta:6});
        this.quantidadeDigitosPorBancoMap.set(BANCO_DO_BRASIL_VALUE, {Agencia:4, Conta:6});
        this.quantidadeDigitosPorBancoMap.set(SANTANDER_VALUE, {Agencia:4, Conta:10});
        this.quantidadeDigitosPorBancoMap.set(BRADESCO_VALUE, {Agencia:4, Conta:6});
        this.quantidadeDigitosPorBancoMap.set(CAIXA_VALUE, {Agencia:4, Conta:6});
        this.quantidadeDigitosPorBancoMap.set(BANCO_DE_BRASILIA_VALUE, {Agencia:4, Conta:6});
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

    insereMascaraAgenciaConta() {
        const agencia = this.template.querySelector('.agencia');
        const conta = this.template.querySelector('.conta');
        const bancoField = this.template.querySelector('.banco');
        const banco = $(bancoField).val();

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

    validaNumeroDocumento(event) {
        const numeroDocumento = event.target.value;
        const divNumeroDocumento = this.template.querySelector('.divNumeroDocumento');
        const erroNumeroDocumento = this.template.querySelector('.erroNumeroDocumento');

        if (this.tipoContaPJ) {
            if (!cnpjValido(numeroDocumento)) {
                $(divNumeroDocumento).addClass('slds-has-error');
                $(erroNumeroDocumento).html('Informe um CNPJ válido.');
                $(erroNumeroDocumento).show();
            } else {
                $(divNumeroDocumento).removeClass('slds-has-error');
                $(erroNumeroDocumento).hide();
            }
        } else {
            if (!cpfValido(numeroDocumento)) {
                $(divNumeroDocumento).addClass('slds-has-error');
                $(erroNumeroDocumento).html('Informe um CPF válido.');
                $(erroNumeroDocumento).show();
            } else {
                $(divNumeroDocumento).removeClass('slds-has-error');
                $(erroNumeroDocumento).hide();
            }
        }
    }

    validaValidadeCartao(event) {
        const validadeCartao = event.target.value;
        const divValidadeCartao = this.template.querySelector('.divValidadeCartao');
        const erroValidadeCartao = this.template.querySelector('.erroValidadeCartao');

        if (!validadeCartao) {
            $(divValidadeCartao).addClass('slds-has-error');
            $(erroValidadeCartao).html('Preencha esse campo.');
            $(erroValidadeCartao).show();
        } else {
            if (this.validadeCartaoMenorQueInicioMesAtual(validadeCartao)) {
                $(divValidadeCartao).addClass('slds-has-error');
                $(erroValidadeCartao).html('Insira um valor válido.');
                $(erroValidadeCartao).show();
            } else {
                $(divValidadeCartao).removeClass('slds-has-error');
                $(erroValidadeCartao).hide();
            }
        }
    }

    validadeCartaoMenorQueInicioMesAtual(mesSelecionado) {
        const dataValidadeSelecionada = new Date(mesSelecionado + '-01');

        const dataAtual = new Date();
        const anoAtual = dataAtual.toLocaleString('default', { year: 'numeric' });
        const mesAtual = dataAtual.toLocaleString('default', { month: '2-digit' });
        const diaInicioMesAtual = '01';
        const dataInicioMesAtual = new Date(anoAtual + '-' + mesAtual + '-' + diaInicioMesAtual);

        if (dataValidadeSelecionada.getTime() < dataInicioMesAtual.getTime()) {
            return true;
        }

        return false;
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