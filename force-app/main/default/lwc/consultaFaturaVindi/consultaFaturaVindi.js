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


const ERRO_INESPERADO_MSG = "Ocorreu um erro inesperado";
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

    // Somente mobile
    @track exibirListagemDeFaturas = true;
    @track exibirDetalhesDaFatura = false;
    @track faturaAExibir = {};
    @track activeSections = [];
    // @track statusClass = 'defaultStatusClass';
    // Somente mobile

    render() {
        return this.isMobile ? templateMobile : templateDesktop;
    }

    get isMobile() {
        return FORM_FACTOR === 'Small';
    }

    async connectedCallback() {
        if(this.accountId){
            this.recordId = await obterContratoPaiDaConta({'idConta' : this.accountId});
        }
        this.consultarFaturas();
        this.exibirListagemDeFaturas = true;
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
        if(event.target.name === OPEN_CONFIRMATION) {
            console.log('Entrou no primeiro if');
            this.idCobrancaSelecionado = event.target.dataset.cobranca;
            if(event.target.dataset.formapagamento == BOLETO) {
                console.log('Entrou no segundo if');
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
    }

    preencherInformacoesDaCobranca(event) {
        if(this.isMobile) {
            this.cobranca = { 
                urlBoleto : event.target.dataset.urlboleto, 
                idCobrancaBoleto : event.target.dataset.cobranca,
                codigoDeBarras : event.target.dataset.codigobarras
            };
        }
        else {
            this.cobranca = {
                urlBoleto : event.target.dataset.urlboleto, 
                idCobrancaBoleto : event.target.dataset.cobranca
            }
        }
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
        else if(event.target.name === 'copiar-codigo-barras') {
            this.copiarCodigoDeBarras();
        }
        else if(event.target.name === CANCELAR_ACAO) {
            this.mostrarAcao = false;
            refreshApex(this.connectedCallback());
        }
    }

    enviarEmailBoleto() {
        this.loadSpinner = true;
        enviarEmailBoleto({idContratoPai : this.recordId, urlBoleto : this.cobranca.urlBoleto})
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

    copiarCodigoDeBarras() {
        console.log('Entrou no if do copyTextToClipboard');
        console.log('Codigo de barras >>> ' + this.cobranca.codigoDeBarras);
        console.log('Cobrança >>>> ' + JSON.stringify(this.cobranca));
        const codigo = this.cobranca.codigoDeBarras;
        if(codigo) {
            copyTextToClipboard(codigo);
            toastSucesso('O código de barras foi copiado!', this);
        }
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
    voltarClick() {
        this.boletoEnviado = false;
        this.mostrarAcao = false;
        this.exibirDetalhesDaFatura = false;
        this.exibirListagemDeFaturas = true;
    }

    exibirDetalhesDaFaturaClick(event) {
        this.loadSpinner = true;
        // console.log('teste gabriel');
        console.log('event.target.dataset.id >>> ' + event.target.dataset.id);
        const faturaId = event.target.dataset.id;
        if(!faturaId) {
            this.loadSpinner = false;
            toastErro('Ocorreu um erro ao acessar a fatura', this, error);
            return;
        }
        this.faturaAExibir = this.detalhesFatura.faturas.find(fatura => fatura.id ===  faturaId);
        console.log('faturaAExibir >>> ' + JSON.stringify(this.faturaAExibir));

        this.boletoEnviado = false;
        this.mostrarAcao = false;
        this.exibirListagemDeFaturas = false;
        this.exibirDetalhesDaFatura = true;
        this.loadSpinner = false;
    }
    // Somente mobile

}