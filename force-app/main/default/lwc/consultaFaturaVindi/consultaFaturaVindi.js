import { api, LightningElement, track, wire } from 'lwc';
import consultarFaturas from '@salesforce/apex/GerenciaFaturaVindiController.consultarFaturas';
import reemitirCobranca from '@salesforce/apex/GerenciaFaturaVindiController.reemitirCobranca';
import enviarEmailBoleto from '@salesforce/apex/GerenciaFaturaVindiController.enviarEmailBoleto';
import obterContratoPaiDaConta from '@salesforce/apex/GerenciaFaturaVindiController.obterContratoPaiDaConta';
import {refreshApex} from '@salesforce/apex';
import { toastErro, toastSucesso } from 'c/showToast';
import FORM_FACTOR from '@salesforce/client/formFactor';
import templateDesktop from './consultaFaturaVindi.html';
import templateMobile from './consultaFaturaVindiMobile.html';
import { copyTextToClipboard } from 'c/utils';
import { loadStyle } from 'lightning/platformResourceLoader';
import successAnimation from '@salesforce/resourceUrl/successAnimation';
import msgConfirmarGeracaoBoleto from '@salesforce/label/c.msgConfirmarGeracaoBoleto';
import msgAlertaCobrancaDuplicada from '@salesforce/label/c.msgAlertaCobrancaDuplicada';


const ERRO_INESPERADO_MSG = "Ocorreu um erro inesperado";
// const CONFIRMAR_GERACAO_BOLETO_MSG = "Confirmar geração de boleto para pagamento desta fatura?";
// const CONFIRMAR_GERACAO_BOLETO_MSG = msgConfirmarGeracaoBoleto;
// const ALERTA_COBRANCA_DUPLICADA_MSG = "Essa parcela já está em processamento bancário. Emitir um novo boleto pode gerar uma cobrança duplicada.";
// const ALERTA_COBRANCA_DUPLICADA_MSG = msgAlertaCobrancaDuplicada;
const OPEN_CONFIRMATION = 'openConfirmation';
const BOLETO = 'bank_slip';
const CONFIRM_MODAL = 'confirmModal';
const CONFIRMAR = 'confirm';
const CANCELAR = 'cancel';
const ENVIAR_EMAIL = 'enviar-email';
const MOSTRAR_NA_TELA = 'mostrar-tela';
const CANCELAR_ACAO = 'cancelarAcao';
const ANTERIOR = 'anterior';
const CONCLUIR = 'concluir';

// Somente mobile
const CODIGO_COPIADO_MSG = "O código de barras foi copiado!";
const ERRO_ACESSAR_FATURA_MSG = "'Ocorreu um erro ao acessar a fatura";
const COPIAR_CODIGO_BARRAS = 'copiar-codigo-barras';
// Somente mobile


export default class ConsultaFaturaVindi extends LightningElement {
    @api recordId;
    @api accountId;
    @track fatura;
    @track detalhesFatura;
    @track cobranca;
    @track carregouDados = false;
    @track mostrarAcao = false;
    @track loadSpinner = false;
    @track boletoEnviado = false;
    idCobrancaSelecionado = '';

    @track isDialogConfirmacaoVisible = false;
    @track originalMessage;
    @track displayMessage;
    @track showCancelButton = true;
    isCommunity;
    @track msgGeracaoBoleto;

    labels = {
        msgConfirmarGeracaoBoleto, msgAlertaCobrancaDuplicada
    };

    // Somente mobile
    @track exibirListagemDeFaturas = true;
    @track exibirDetalhesDaFatura = false;
    @track faturaAExibir = {};
    @track activeSections = [];
    carregouCssExterno = false;
    // Somente mobile

    render() {
        return this.isMobile ? templateMobile : templateDesktop;
    }

    get isMobile() {
        return FORM_FACTOR === 'Small';
    }

    async connectedCallback() {
        try{
            this.isCommunity = this.recordId == null;
            if(this.accountId){
                this.recordId = await obterContratoPaiDaConta({'idConta' : this.accountId});
            }
            this.consultarFaturas();
            this.exibirListagemDeFaturas = true;
        }catch(ex){
            console.error(ex);
        }
    }

    renderedCallback() {
        this.carregarCssExterno();
    }

    consultarFaturas() {
        this.loadSpinner = true;
        consultarFaturas({idContratoPai : this.recordId})
        .then(result => {
            this.detalhesFatura = result;
            this.carregouDados = true;

        }).catch(error => {
            console.error(error)
        }).finally(() => {
            this.loadSpinner = false;
        });
    }

    exibirDetalhesClick(element) {
        let id = element.target.getAttribute("data-id");
        let exibirDetalhes = element.target.getAttribute("data-collapse");
        if (exibirDetalhes == 'true') {
            exibirDetalhes = false;
        } else {
            exibirDetalhes = true;
        }
        element.target.setAttribute("data-collapse", exibirDetalhes);
        let icons = this.template.querySelectorAll("lightning-icon[data-id=" + "\"" + id + "\"" + "]");
        icons.forEach(elemento => {
            if (exibirDetalhes) {
                elemento.iconName = "utility:chevronup";
            } else {
                elemento.iconName = "utility:chevrondown";
                elemento.variant = '';
            }
        });
        let elementos = this.template.querySelectorAll("td[data-id=" + "\"" + id + "\"" + "]");
        elementos.forEach(elemento => {
            if (exibirDetalhes) {
                elemento.classList.remove('primeira-linha');
                elemento.classList.add('primeira-linha-selecionada');
            } else {
                elemento.classList.add('primeira-linha');
                elemento.classList.remove('primeira-linha-selecionada');
            }
        });
        let detalhes = this.template.querySelectorAll("tr[data-id=" + "\"" + id + "\"" + "]");
        detalhes.forEach(elemento => {
            if (exibirDetalhes) {
                elemento.classList.remove('slds-hide');
            } else {
                elemento.classList.add('slds-hide');
            }
        });
    }

    handleClick(event){
        try {
            if(event.target.name === OPEN_CONFIRMATION) {
                this.preencherMensagemDeGeracaoDeBoleto(event.target.dataset.faturaid);

                this.idCobrancaSelecionado = event.target.dataset.cobranca;
                if(event.target.dataset.formapagamento == BOLETO) {
                    this.exibirDetalhesDaFatura = false;
                    this.exibirListagemDeFaturas = false;
                    this.mostrarAcao = true;
                    this.preencherInformacoesDaCobranca(event);
                }
                else {
                    this.isDialogConfirmacaoVisible = true;
                }
            }
            else if(event.target.name === CONFIRM_MODAL) {
                if(event.detail !== 1) {
                    if(event.detail.status === CONFIRMAR) {
                        this.isDialogConfirmacaoVisible = false;
                        this.reemitirCobranca();
                    }
                    else if(event.detail.status === CANCELAR){
                        this.idCobrancaSelecionado = '';
                    }
                }
                this.isDialogConfirmacaoVisible = false;
            }
        } catch (error) {
            console.error(error);
        }
    }

    preencherMensagemDeGeracaoDeBoleto(faturaId) {
        let fatura = this.detalhesFatura.faturas.find(fatura => fatura.id == faturaId);

        if(fatura.cobrancaEmProcessamentoBancario && !this.isCommunity) {
            this.msgGeracaoBoleto = this.labels.msgAlertaCobrancaDuplicada + ' ' + this.labels.msgConfirmarGeracaoBoleto;
            return;
        }

        this.msgGeracaoBoleto = this.labels.msgConfirmarGeracaoBoleto;
    }

    preencherInformacoesDaCobranca(event) {
        this.cobranca = { 
            urlBoleto : event.target.dataset.urlboleto, 
            idCobrancaBoleto : event.target.dataset.cobranca,
            codigoDeBarras : event.target.dataset.codigobarras
        };
    }

    reemitirCobranca() {
        this.loadSpinner = true;
        reemitirCobranca({idCobrancaAberta : this.idCobrancaSelecionado})
        .then(result => {

            if(result.ocorreuExcecao) {
                toastErro(ERRO_INESPERADO_MSG, this, null);
                return;
            }
            this.cobranca = result;
            this.exibirListagemDeFaturas = false;
            this.exibirDetalhesDaFatura = false;
            this.mostrarAcao = true;
        })
        .catch(error => {
            toastErro(ERRO_INESPERADO_MSG, this, error);
        })
        .finally(() => {
            this.loadSpinner = false;
            this.idCobrancaSelecionado = '';
        });
    }

    iniciarAcao(event) {
        if(event.target.name === ENVIAR_EMAIL) {
            this.mostrarAcao = false;
            this.enviarEmailBoleto();
        }
        else if (event.target.name === MOSTRAR_NA_TELA) {
            window.open(this.cobranca.urlBoleto, '_blank');
        }
        else if(event.target.name === COPIAR_CODIGO_BARRAS) {
            this.copiarCodigoDeBarras();
        }
        else if(event.target.name === CANCELAR_ACAO) {
            this.mostrarAcao = false;
            refreshApex(this.connectedCallback());
        }
    }

    enviarEmailBoleto() {
        this.loadSpinner = true;
        enviarEmailBoleto ({
            idContratoPai : this.recordId, 
            urlBoleto : this.cobranca.urlBoleto,
            codigoDeBarras : this.cobranca.codigoDeBarras
        })
        .then(() => {
            this.boletoEnviado = true;
        })
        .catch(error => {
            toastErro(ERRO_INESPERADO_MSG, this, error);
        })
        .finally(() => {
            this.loadSpinner = false;
        });
    }

    closeModalClick(event) {
        if(event.target.name === ANTERIOR) {
            this.boletoEnviado = false;
            this.mostrarAcao = true;
        }
        else if(event.target.name === CONCLUIR) {
            this.boletoEnviado = false;
            refreshApex(this.connectedCallback());
        }
    }

    // Somente mobile
    carregarCssExterno() {
        if(!this.isMobile) {return;}
        if(this.carregouCssExterno) {return;}

        Promise.all([
            loadStyle(this, successAnimation)
        ])
        .then(() => {
            this.carregouCssExterno = true;
        })
        .catch((error) => {
            console.error('erro: ', error);
        })
    }

    copiarCodigoDeBarras() {
        const codigo = this.cobranca.codigoDeBarras;
        if(codigo) {
            copyTextToClipboard(codigo);
            toastSucesso(CODIGO_COPIADO_MSG, this);
        }
    }

    voltarClick() {
        this.boletoEnviado = false;
        this.mostrarAcao = false;
        this.exibirDetalhesDaFatura = false;
        this.exibirListagemDeFaturas = true;
    }

    exibirDetalhesDaFaturaClick(event) {
        this.loadSpinner = true;
        const faturaId = event.target.dataset.id;
        if(!faturaId) {
            this.loadSpinner = false;
            toastErro(ERRO_ACESSAR_FATURA_MSG, this, error);
            return;
        }
        this.faturaAExibir = this.detalhesFatura.faturas.find(fatura => fatura.id === faturaId);

        this.boletoEnviado = false;
        this.mostrarAcao = false;
        this.exibirListagemDeFaturas = false;
        this.exibirDetalhesDaFatura = true;
        this.loadSpinner = false;
    }
    // Somente mobile

}
