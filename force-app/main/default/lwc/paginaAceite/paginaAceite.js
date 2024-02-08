import { toastAviso, toastErro } from 'c/showToast';
import { LightningElement, track, wire } from 'lwc';
import { getCardFlag } from 'c/bandeirasCartaoCredito';
import { loadStyle } from 'lightning/platformResourceLoader';
import { CurrentPageReference } from 'lightning/navigation';
import { loadScript } from 'lightning/platformResourceLoader';
import { cpfValido, cnpjValido, tokenizarCartaoDeCredito, converterParaFormatoAmericano } from 'c/utils';
import { mascaraTelefone, mascaraCep, mascaraCartaoCredito, retirarMascara } from 'c/mascaras';
import enviarDadosBancarios from '@salesforce/apex/PaginaAceiteController.enviarDadosBancarios';
import atualizarAntesDaIntegracao from '@salesforce/apex/PaginaAceiteController.atualizaContaEContatoAntesDaIntegracao';
import obterInformacoesDoProcessoDeAssinaturaDoCliente from '@salesforce/apex/PaginaAceiteController.obterInformacoesDoProcessoDeAssinaturaDoCliente';
import txtArrependimento from '@salesforce/label/c.txtArrependimento';
import msgmDataDeDebitoEmConta from '@salesforce/label/c.msgmDataDeDebitoEmConta';
import lightningCalendarCss from '@salesforce/resourceUrl/LightningCalendarOverride';
import infoAssinatura from '@salesforce/label/c.txtTermosAceitesInfoAssinatura';
import isencaoAssinatura from '@salesforce/label/c.txtTermosAceitesIsencaoAssinatura';
import renovacaoAssinatura from '@salesforce/label/c.txtTermosAceitesRenovacaoAssinatura';
import validadecaoAssinatura from '@salesforce/label/c.txtTermosAceitesValidadeAssinatura';
import utilizacaoAssinatura from '@salesforce/label/c.txtTermosAceitesUtilizacaoAssinatura';
import lblPaginaAceiteCampoRecorrencia from '@salesforce/label/c.lblPaginaAceiteCampoRecorrencia';
import lblPaginaAceiteCampoParcelamento from '@salesforce/label/c.lblPaginaAceiteCampoParcelamento';
import mensagemCobrancaValidacaoDadosBancarios from '@salesforce/label/c.msgDisplayValorTaxaVerificacao';
import labelPaginaAceiteDataProvavelVencimento from '@salesforce/label/c.labelPaginaAceiteDataProvavelVencimento';
import txtAjudaDebitoConta from '@salesforce/label/c.txtAjudaDebitoConta';
import txtAjudaCartaoCreditoRecorrente from '@salesforce/label/c.txtAjudaCartaoCreditoRecorrente';
import txtAjudaCartaoCreditoParcelado from '@salesforce/label/c.txtAjudaCartaoCreditoParcelado';
import txtAjudaPix from '@salesforce/label/c.txtAjudaPix';
import txtAjudaBBRealiza from '@salesforce/label/c.txtAjudaBBRealiza';
import jQueryV2 from '@salesforce/resourceUrl/jQueryV2';
import jQueryUIV2 from '@salesforce/resourceUrl/jQueryUIV2';
import jQueryMask from '@salesforce/resourceUrl/jQueryMask';

const BB_REALIZA = 'BB Realiza';
const PIX = 'PIX';
const DEBITO_CONTA = "Débito em Conta";
const CARTAO_CREDITO = "Cartão de Crédito";
const CARTAO_CREDITO_RECORRENTE = "Cartão de Crédito (Recorrente)";
const CARTAO_CREDITO_PARCELADO = "Cartão de Crédito (Parcelado)";
const TEXTO_AJUDA_DEBITO_CONTA = ` - ${txtAjudaDebitoConta}`;
const TEXTO_AJUDA_CARTAO_CREDITO_RECORRENTE = ` - ${txtAjudaCartaoCreditoRecorrente}`;
const TEXTO_AJUDA_PIX = ` - ${txtAjudaPix}`;
const TEXTO_AJUDA_CARTAO_CREDITO_PARCELADO = ` - ${txtAjudaCartaoCreditoParcelado}`;
const TEXTO_AJUDA_BB_REALIZA = ` - ${txtAjudaBBRealiza}`;

const CICLO_ANUAL = 'Anual';
const CICLO_MENSAL = 'Mensal';
const RECORRENCIA_ANUAL = 'Anual - Cartão de crédito';
const RECORRENCIA_MENSAL = 'Mensal';

const ITAU = "Itaú";
const ITAU_VALUE = "itau";
const CAIXA = "Caixa";
const CAIXA_VALUE = "caixa";
const BRADESCO = "Bradesco";
const BRADESCO_VALUE = "bradesco";
const SANTANDER = "Santander";
const SANTANDER_VALUE = "santander";
const BANCO_DO_BRASIL = "Banco do Brasil";
const BANCO_DO_BRASIL_VALUE = "banco_do_brasil";
const BANCO_DE_BRASILIA = "Banco de Brasília";
const BANCO_DE_BRASILIA_VALUE = "banco_de_brasilia";

const ERRO_INESPERADO_MSG = "Ocorreu um erro inesperado";

export default class PaginaAceite extends LightningElement {
    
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

    quoteId = null;
    tiposPagamento;
    parcelamentoOpcoes;
    recorrenciaEscolhida = '';
    parcelamentoEscolhido = '';
    currentPageReference = null;
    planoPagamentoEscolhido;
    activeSections = ['Dados de Pagamento'];
    quantidadeDigitosPorBancoMap = new Map();
    
    bancos = [
        { label: ITAU, value: ITAU_VALUE },
        { label: BANCO_DO_BRASIL, value: BANCO_DO_BRASIL_VALUE },
        { label: SANTANDER, value: SANTANDER_VALUE },
        { label: BRADESCO, value: BRADESCO_VALUE },
        { label: CAIXA, value: CAIXA_VALUE },
        { label: BANCO_DE_BRASILIA, value: BANCO_DE_BRASILIA_VALUE },
    ]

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
        let dataDoDebito = this.adicionarDias(dataEscolhidaFormatada, diasASomar);
        let mensagem = mensagemDaData.replace('{0}', dataDoDebito.getDate());
        this.template.querySelector(".mensagemDiaDoDebito").innerText = mensagem;
    }

    obterInformacoesDoProcessoDeAssinaturaDoCliente() {
        this.spinner.mostrarSpinner = true;
        
        obterInformacoesDoProcessoDeAssinaturaDoCliente({ quoteId: this.quoteId })
            .then(result => {
                this.dadosPagina = JSON.parse(result);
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
                this.montarLayoutInicialFormaDePagamento();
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
        //this.planoPagamentoEscolhido = event.detail.value;
        this.planoPagamentoEscolhido = event.target.value;
        
        if (this.planoPagamentoEscolhido.includes(CARTAO_CREDITO)) {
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
        
        this.atualizarOpcoesTipoPagamento();
    }

    atualizarOpcoesTipoPagamento() {
        this.parcelamentoEscolhido = '';
        this.montarMapDeParcelas(1, 1);
        
        if (this.planoPagamentoEscolhido == CARTAO_CREDITO_PARCELADO) {
            this.montarMapDeParcelas(1, 12);
        } else if (this.planoPagamentoEscolhido == CARTAO_CREDITO_RECORRENTE || this.planoPagamentoEscolhido == DEBITO_CONTA){
            this.montarMapDeParcelas(12, 12);
        }
    }

    montarMapDeParcelas(minimoParcelas, maximoParcelas){
        this.parcelamentoOpcoes = [];
        
        for (let i = minimoParcelas; i <= maximoParcelas; i++) {
            let parcela = i + 'x sem juros R$ ' + (parseFloat(this.dadosPagina.totalGeral.replace(/[^\d,]/g, '').replace(",", "."))/i).toLocaleString('pt-BR', { minimumFractionDigits: 2, maximumFractionDigits: 2 });
            let novaOpcao = {label : parcela, value: i.toString() };
            this.parcelamentoOpcoes.push(novaOpcao);
        }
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

    alterarDadosHandle(event) {
        let name = event.target.name;
        let value = event.target.value;

        if(name in this.dadosPagina.dadosCadastrais){
            switch (name) {
                case "celular":
                    event.target.value = mascaraTelefone(value);
                    this.dadosPagina.dadosCadastrais[name] = event.target.value;
                    break;
                case "cep":
                    event.target.value = mascaraCep(value);
                    this.dadosPagina.dadosCadastrais[name] = event.target.value;
                    break;
                default:
                    this.dadosPagina.dadosCadastrais[name] = value;
                    break;
            }
        }else if (name in this.dadosPagina.dadosPagamento){
            switch (name) {
                case "numeroCartao":
                    event.target.value = mascaraCartaoCredito(value);
                    this.definirBandeiraCartao(event.target.value);
                    this.dadosPagina.dadosPagamento[name] = event.target.value;
                    break;
                case "dataVencimentoDebitoConta":
                    this.dataVencimentoDebConta = value;
                    this.dadosPagina.dadosPagamento[name] = this.dataVencimentoDebConta;
                    break;
                case "codigoOperacao":
                    this.dadosPagina.dadosPagamento[name] = event.target.value;
                    break;
                default:
                    this.dadosPagina.dadosPagamento[name] = value;
                    break;
            }   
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
        
        this.definirPlanoPagamentoEscolhido();
        this.retirarMascaras();
        
        this.spinner.mostrarSpinner = true;
        this.respostaDosProcessosSalesforce = await atualizarAntesDaIntegracao({ paginaAceite: this.dadosPagina });
        
        if (this.ocorreuExcecao(this.respostaDosProcessosSalesforce.status)) {
            this.spinner.mostrarSpinner = false;
            toastErro(this.respostaDosProcessosSalesforce.mensagem, this, null);
            return;
        }

        if (this.dadosPagina.dadosPagamento.tipoPagamento.includes(CARTAO_CREDITO)) {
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
        this.dadosPagina.dadosPagamento.recorrencia = CICLO_MENSAL;
        
        if(this.planoPagamentoEscolhido == CARTAO_CREDITO_PARCELADO || this.planoPagamentoEscolhido == PIX || this.planoPagamentoEscolhido == BB_REALIZA) {
            this.dadosPagina.dadosPagamento.recorrencia = CICLO_ANUAL;
        }
        
        this.dadosPagina.dadosPagamento.parcelamento = this.parcelamentoEscolhido;

        if (this.planoPagamentoEscolhido == CARTAO_CREDITO_RECORRENTE || this.planoPagamentoEscolhido == DEBITO_CONTA){
            this.dadosPagina.dadosPagamento.parcelamento = '1';
        }

        this.spinner.mostrarSpinner = true;
        enviarDadosBancarios({ paginaAceite: this.dadosPagina })
            .then(response => {
                
                if (this.ocorreuExcecao(response.status)) {
                    toastErro(response.mensagem, this, null);
                    return;
                }

                if (response.status == "VALIDACAO") {
                    this.exibirMensagem(response.mensagem);
                    return;
                }

                if (response.status == "SUCESSO") {
                    this.botaoFinalizarDesabilitado = true;
                    this.exibirMensagem(response.mensagem);
                }
            })
            .catch(error => {
                toastErro(ERRO_INESPERADO_MSG, this, error);
            }).finally(() => {
                this.spinner.mostrarSpinner = false;
                this.inserirMascaras();
            })
    }

    exibirMensagem(message) {
        this.dialogMessage = message;
        this.isDialogVisible = true;
    }

    fecharModalClick(event) {
        
        if (event.detail !== 1) {
            this.isDialogVisible = false;
        }

        if (this.botaoFinalizarDesabilitado) {
            window.open('https://www.viagensmontreal.com/confirmacao-sales', '_self');
        }
    }

    definirBandeiraCartao(value) {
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

    montarLayoutInicialFormaDePagamento(){

        this.planoPagamentoEscolhido = CARTAO_CREDITO_RECORRENTE; 

        this.tiposPagamento = [
            { label: CARTAO_CREDITO_RECORRENTE , value: CARTAO_CREDITO_RECORRENTE,helpText: TEXTO_AJUDA_CARTAO_CREDITO_RECORRENTE },
            { label: CARTAO_CREDITO_PARCELADO , value: CARTAO_CREDITO_PARCELADO ,helpText: TEXTO_AJUDA_CARTAO_CREDITO_PARCELADO},
            { label: DEBITO_CONTA , value: DEBITO_CONTA ,helpText: TEXTO_AJUDA_DEBITO_CONTA},
            { label: PIX , value: PIX ,helpText: TEXTO_AJUDA_PIX},
            { label: BB_REALIZA , value: BB_REALIZA,helpText: TEXTO_AJUDA_BB_REALIZA }
        ]
        
        this.montarMapDeParcelas(12, 12); 

        if (this.dadosPagina.planoPagamentoEscolhido == CARTAO_CREDITO){

            this.tiposPagamento = [
                { label: CARTAO_CREDITO_RECORRENTE , value: CARTAO_CREDITO_RECORRENTE ,helpText: TEXTO_AJUDA_CARTAO_CREDITO_RECORRENTE},
                { label: CARTAO_CREDITO_PARCELADO , value: CARTAO_CREDITO_PARCELADO,helpText: TEXTO_AJUDA_CARTAO_CREDITO_PARCELADO }
            ]
            
            if (this.dadosPagina.tipoDeRecorrencia == RECORRENCIA_MENSAL){
                this.montarMapDeParcelas(12, 12); 
                this.tiposPagamento = [
                    { label: CARTAO_CREDITO_RECORRENTE , value: CARTAO_CREDITO_RECORRENTE ,helpText: TEXTO_AJUDA_CARTAO_CREDITO_RECORRENTE}
                ]
                this.recorrenciaEscolhida = CICLO_MENSAL;
                this.parcelamentoEscolhido = '12';
            } else if (this.dadosPagina.tipoDeRecorrencia == RECORRENCIA_ANUAL){
                this.montarMapDeParcelas(1, 12); 
                this.tiposPagamento = [
                    { label: CARTAO_CREDITO_PARCELADO , value: CARTAO_CREDITO_PARCELADO ,helpText: TEXTO_AJUDA_CARTAO_CREDITO_PARCELADO}
                ]
                this.planoPagamentoEscolhido = CARTAO_CREDITO_PARCELADO;
                this.recorrenciaEscolhida = CICLO_ANUAL;
                this.parcelamentoEscolhido = this.dadosPagina.parcelamento;
            }    
        } else if (this.dadosPagina.planoPagamentoEscolhido == DEBITO_CONTA){
            this.montarMapDeParcelas(12, 12); 
            this.tiposPagamento = [
                { label: DEBITO_CONTA, value: DEBITO_CONTA ,helpText: TEXTO_AJUDA_DEBITO_CONTA}
            ]
            this.planoPagamentoEscolhido = DEBITO_CONTA;
            this.recorrenciaEscolhida = CICLO_MENSAL;
            this.parcelamentoEscolhido = '12';
            this.mostrarTelaPagamentoCartao = false;
            this.mostrarTelaPagamentoDebito = true;
        } else if (this.dadosPagina.planoPagamentoEscolhido == PIX){
            this.montarMapDeParcelas(1, 1); 
            this.tiposPagamento = [
                { label: PIX, value: PIX ,helpText: TEXTO_AJUDA_PIX}
            ]
            this.planoPagamentoEscolhido = PIX;
            this.recorrenciaEscolhida = CICLO_ANUAL;
            this.parcelamentoEscolhido = '1';
            this.mostrarTelaPagamentoCartao = false;
            this.mostrarTelaPagamentoDebito = false;
        } else if (this.dadosPagina.planoPagamentoEscolhido == BB_REALIZA){
            this.montarMapDeParcelas(1, 1); 
            this.tiposPagamento = [
                { label: BB_REALIZA, value: BB_REALIZA ,helpText: TEXTO_AJUDA_BB_REALIZA }
            ]
            this.planoPagamentoEscolhido = BB_REALIZA;
            this.recorrenciaEscolhida = CICLO_ANUAL;
            this.parcelamentoEscolhido = '1';
            this.mostrarTelaPagamentoCartao = false;
            this.mostrarTelaPagamentoDebito = false;
        }
    }

    retirarMascaras() {
        this.dadosPagina.dadosCadastrais.numeroDocumento = retirarMascara(this.dadosPagina.dadosCadastrais.numeroDocumento);
        this.dadosPagina.dadosCadastrais.celular = retirarMascara(this.dadosPagina.dadosCadastrais.celular);
        this.dadosPagina.dadosCadastrais.cep = retirarMascara(this.dadosPagina.dadosCadastrais.cep);
        this.dadosPagina.dadosPagamento.numeroCartao = retirarMascara(this.dadosPagina.dadosPagamento.numeroCartao);
    }

    definirPlanoPagamentoEscolhido() {
        this.dadosPagina.dadosPagamento.tipoPagamento = this.planoPagamentoEscolhido;
        
        if(this.planoPagamentoEscolhido.includes(CARTAO_CREDITO)){
            this.dadosPagina.dadosPagamento.tipoPagamento = CARTAO_CREDITO;
        }
        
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
        let dataInicial = this.adicionarDias(new Date(), 10);
        let dataFinal = this.adicionarDias(new Date(), 40);

        this.dataVencimentoMinima = converterParaFormatoAmericano(dataInicial);
        this.dataVencimentoMaxima = converterParaFormatoAmericano(dataFinal);
    }

    adicionarDias(data, dias) {
        const novaData = new Date(data)
        novaData.setDate(data.getDate() + dias)
        return novaData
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

    validarNumeroDocumento(event) {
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

    validarValidadeCartao(event) {
        const validadeCartao = event.target.value;
        const divValidadeCartao = this.template.querySelector('.divValidadeCartao');
        const erroValidadeCartao = this.template.querySelector('.erroValidadeCartao');

        if (!validadeCartao) {
            $(divValidadeCartao).addClass('slds-has-error');
            $(erroValidadeCartao).html('Preencha esse campo.');
            $(erroValidadeCartao).show();
        } else {
            if (this.cartaoExpirado(validadeCartao)) {
                $(divValidadeCartao).addClass('slds-has-error');
                $(erroValidadeCartao).html('Insira um valor válido.');
                $(erroValidadeCartao).show();
            } else {
                $(divValidadeCartao).removeClass('slds-has-error');
                $(erroValidadeCartao).hide();
            }
        }
    }

    cartaoExpirado(mesSelecionado) {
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

    validarAgencia(event) {
        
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

    validarContaCorrente(event) {
        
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

    removerHifen(event) {
        let value = event.target.value;
        
        if (event.keyCode === 8 && value.endsWith('-')) {
            event.target.value = value.replace('-', '');
        }
    }
}