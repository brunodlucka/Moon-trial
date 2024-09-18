import { api, LightningElement, track, wire } from 'lwc';
import gerarExtrato from '@salesforce/apex/ExtratoFinanceiroController.gerarExtrato';
import enviarEmail from '@salesforce/apex/ExtratoFinanceiroController.enviarEmail';
import isCommunity from '@salesforce/apex/ExtratoFinanceiroController.isCommunity';
import { CloseActionScreenEvent } from 'lightning/actions';
import { CurrentPageReference } from 'lightning/navigation';
import { toastErro, toastAviso, toastSucesso } from 'c/showToast';
import { loadScript } from 'lightning/platformResourceLoader';
import downloadjs from '@salesforce/resourceUrl/downloadjs';

import msgExtratoFinanceiroFaturasNaoEncontradas from'@salesforce/label/c.msgExtratoFinanceiroFaturasNaoEncontradas';
import msgExtratoFinanceiroPdfGerado from'@salesforce/label/c.msgExtratoFinanceiroPdfGerado';
import msgExtratoFinanceiroEnviadoPorEmail from'@salesforce/label/c.msgExtratoFinanceiroEnviadoPorEmail';
import msgExtratoFinanceiroDatasInvalidas from'@salesforce/label/c.msgExtratoFinanceiroDatasInvalidas';
import msgExtratoFinanceiroEscolherDataInicio from'@salesforce/label/c.msgExtratoFinanceiroEscolherDataInicio';
import msgExtratoFinanceiroEscolherDataFim from'@salesforce/label/c.msgExtratoFinanceiroEscolherDataFim';

const NOME_ARQUIVO = "montreal-extrato-financeiro.pdf";
const DATA_APPLICATION = "data:application/pdf;base64,";
const TIPO_CONTEUDO = "application/pdf";
const DOWNLOAD = "download";
const EMAIL = "email";
const CANCELAR = "cancelar";
const DATA_INICIO = "dataInicio";
const DATA_FIM = "dataFim";
const EXCECAO = "excecao";
const ERRO_INESPERADO_MSG = "Ocorreu um erro inesperado.";
const FATURAS_NAO_ENCONTRADAS_MSG = msgExtratoFinanceiroFaturasNaoEncontradas;
const PDF_GERADO_MSG = msgExtratoFinanceiroPdfGerado;
const EMAIL_ENVIADO_MSG = msgExtratoFinanceiroEnviadoPorEmail;
const DATAS_INVALIDAS_MSG = msgExtratoFinanceiroDatasInvalidas;
const ESCOLHA_DATA_INICIO_MSG = msgExtratoFinanceiroEscolherDataInicio;
const ESCOLHA_DATA_FIM_MSG = msgExtratoFinanceiroEscolherDataFim;

export default class ExtratoFinanceiro extends LightningElement {
    @api recordId;
    @track loadSpinner = false;
    
    comunidade;
    
    dataInicio;
    dataFim;

    mensagemDataFormatoInvalido = 'Sua entrada não corresponde ao formato permitido DD/MM/AAAA';

    @wire(CurrentPageReference)
    getStateParameters(currentPageReference) {
        if (currentPageReference) {
            console.log('currentPageReference.state.recordId --> ' + currentPageReference.state.recordId);
            this.recordId = currentPageReference.state.recordId != null ? currentPageReference.state.recordId : this.recordId;
        }
    }

    renderedCallback() {

        this.comunidade = this.isCommunity();

        console.log('this.comunidade --> ' + this.comunidade);

        loadScript(this, downloadjs)
        .then(() => {})
        .catch(error => toastErro(ERRO_INESPERADO_MSG, this, error));
    }

    filtrosDataHandle(event) {
        let name = event.target.name;
        let value = event.target.value;

        if(name == DATA_INICIO) {
            this.dataInicio = value;
        }
        else if(name == DATA_FIM) {
            this.dataFim = value;
        }
    }

    handleClick(event) {        

        console.log('event.target.name -----> ' + event.target.name);

        if (event.target.name == CANCELAR) {
            const evento = new CustomEvent('fecharmodal', {
                detail: { mensagem: 'Fechar' }
            });
            this.dispatchEvent(evento);
            this.dispatchEvent(new CloseActionScreenEvent());
            return;
        }

        if (!this.validarPreenchimentoDasDatas()) {
            toastAviso('Data inválida', this);
            return;
        }

        if (this.dataFim && !this.dataInicio) {
            toastAviso(ESCOLHA_DATA_INICIO_MSG, this);
            return;
        }

        if (this.dataInicio && !this.dataFim) {
            toastAviso(ESCOLHA_DATA_FIM_MSG, this);
            return;
        }
        
        if (this.dataInicio && this.dataFim) {
            if (new Date(this.dataInicio) > new Date(this.dataFim)) {
                toastAviso(DATAS_INVALIDAS_MSG, this);
                return;
            }
        }

        if (event.target.name == DOWNLOAD) {
            this.gerarExtrato();
        } else if (event.target.name == EMAIL) {
            this.enviarEmail();
        }
    }

    isCommunity(){
        isCommunity().then(result => {
            return result;
        })
    }

    validarPreenchimentoDasDatas() {
        let datasValidas = true;
        let elements = this.template.querySelectorAll('.w-380');
        elements.forEach(element => {
            if (!element.checkValidity()) {
                element.reportValidity();
                datasValidas = false;
            }
        });
        
        return datasValidas;
    }

    gerarExtrato() {
        this.loadSpinner = true;
        console.log('this.recordId ---> ' + this.recordId);

        console.log('this.dataInicio ---> ' + this.dataInicio);
        console.log('this.dataFim ---> ' + this.dataFim);

        gerarExtrato({recordId : this.recordId, dataInicio : this.dataInicio, dataFim : this.dataFim})
        .then(result => {
            if(result === EXCECAO) {
                toastErro(ERRO_INESPERADO_MSG, this, null);
                return;
            }

            if(result === null || result === '') {
                toastAviso(FATURAS_NAO_ENCONTRADAS_MSG, this);
                return;
            }

            var strFile = DATA_APPLICATION + result;
            window.download(strFile, NOME_ARQUIVO, TIPO_CONTEUDO);
            toastSucesso(PDF_GERADO_MSG, this);
        }).catch(error => {
            toastErro(ERRO_INESPERADO_MSG, this, error);
        }).finally(() => {
            this.loadSpinner = false;
        });
    }

    enviarEmail() {
        this.loadSpinner = true;
        enviarEmail({recordId : this.recordId, dataInicio : this.dataInicio, dataFim : this.dataFim})
        .then(result => {
            if(!result) {
                toastAviso(FATURAS_NAO_ENCONTRADAS_MSG, this);
                return;
            }

            toastSucesso(EMAIL_ENVIADO_MSG, this);
        }).catch(error => {
            console.error(error);
            toastErro(ERRO_INESPERADO_MSG, this, error);
        }).finally(() => {
            this.loadSpinner = false;
        });
    }
}