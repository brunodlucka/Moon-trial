import { api, LightningElement, track, wire } from 'lwc';
import gerarExtrato from '@salesforce/apex/ExtratoDiariasController.gerarExtrato';
import enviarEmail from '@salesforce/apex/ExtratoDiariasController.enviarEmail';
import { CloseActionScreenEvent } from 'lightning/actions';
import { CurrentPageReference } from 'lightning/navigation';
import { toastErro, toastAviso, toastSucesso } from 'c/showToast';
import { loadScript } from 'lightning/platformResourceLoader';
import downloadjs from '@salesforce/resourceUrl/downloadjs';

const NOME_ARQUIVO = "montreal-extrato-diarias.pdf";
const DATA_APPLICATION = "data:application/pdf;base64,";
const TIPO_CONTEUDO = "application/pdf";
const DOWNLOAD = "download";
const EMAIL = "email";
const CANCELAR = "cancelar";
const DATA_INICIO = "dataInicio";
const DATA_FIM = "dataFim";
const EXCECAO = "excecao";
const ERRO_INESPERADO_MSG = "Ocorreu um erro inesperado.";
const DIARIAS_NAO_ENCONTRADAS_MSG = "Não foram encontradas diárias para o período escolhido.";
const EMAIL_ENVIADO_MSG = "Extrato enviado com sucesso para o email cadastrado na Conta.";
const DATAS_INVALIDAS_MSG = "A data de início não pode ser maior que a data fim.";
const ESCOLHA_DATA_INICIO_MSG = "Escolha uma data de início.";
const ESCOLHA_DATA_FIM_MSG = "Escolha uma data fim.";



export default class ExtratoDiariasPdf extends LightningElement {

    @api recordId;
    @track dataInicio;
    @track dataFim;
    @track loadSpinner = false;

    @wire(CurrentPageReference)
    getStateParameters(currentPageReference) {
        if (currentPageReference) {
            this.recordId = currentPageReference.state.recordId;
        }
    }

    renderedCallback() {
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
        if(event.target.name == CANCELAR) {
            this.dispatchEvent(new CloseActionScreenEvent());
            return;
        }

        if(this.dataInicio == null) {
            toastAviso(ESCOLHA_DATA_INICIO_MSG, this);
            return;
        }

        if(this.dataFim == null) {
            toastAviso(ESCOLHA_DATA_FIM_MSG, this);
            return;
        }

        if(this.dataInicio > this.dataFim) {
            toastAviso(DATAS_INVALIDAS_MSG, this);
            return;
        }

        if(event.target.name == DOWNLOAD) {
            this.gerarExtrato();
        }
        else if(event.target.name = EMAIL) {
            this.enviarEmail();
        }
    }

    gerarExtrato() {
        this.loadSpinner = true;
        gerarExtrato ({recordId : this.recordId, dataInicio : this.dataInicio, dataFim : this.dataFim})

        .then(result => {

            if(result === EXCECAO) {
                toastErro(ERRO_INESPERADO_MSG, this, null);
                return;
            }

            if(result === null || result === '') {
                toastAviso(DIARIAS_NAO_ENCONTRADAS_MSG, this);
                return;
            }

            var strFile = DATA_APPLICATION + result;
            window.download(strFile, NOME_ARQUIVO, TIPO_CONTEUDO);

        }).catch(error => {
            toastErro(ERRO_INESPERADO_MSG, this, error);

        }).finally(() => {
            this.loadSpinner = false;
        });
    }

    enviarEmail() {
        this.loadSpinner = true;
        enviarEmail ({recordId : this.recordId, dataInicio : this.dataInicio, dataFim : this.dataFim})

        .then(result => {

            if(!result) {
                toastErro(ERRO_INESPERADO_MSG, this, null);
                return;
            }

            toastSucesso(EMAIL_ENVIADO_MSG, this);

        }).catch(error => {
            toastErro(ERRO_INESPERADO_MSG, this, error);

        }).finally(() => {
            this.loadSpinner = false;
        });
    }
}