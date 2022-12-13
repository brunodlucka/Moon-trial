import { LightningElement, api } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';  
// import { toastAviso, toastErro } from 'c/showToast';
import {  mascaraCpf } from 'c/mascaras';
import login from '@salesforce/apex/FormularioLoginCustomizadoController.login';


export default class FormularioLoginCustomizado extends NavigationMixin(LightningElement) {

    @api inputsColor;
    @api buttonColor;
    @api textButtonColor;
    @api textButton;
    @api esqueciMinhaSenha;
    @api msgErroCpfVazio;
    @api msgErroSenhaVazia;
    @api msgErroFalhaLogin;

    cpf;
    senha;
    startUrl = '';
    exibirMensagemDeErro = false;
    mensagemDeErro;

    renderedCallback() {
        this.preencherCores();
    }

    preencherCores() {
        this.preencherCoresDosCamposDeInput();
        this.preencherCoresDoBotaoDeLogin();
    }

    preencherCoresDosCamposDeInput() {
        this.template.querySelectorAll(".slds-input").forEach(input => {
            input.style = `background: ${this.inputsColor};`;
        });
    }

    preencherCoresDoBotaoDeLogin() {
        this.template.querySelector(".slds-button").style =
        `background: ${this.buttonColor};` +
        `border-color: ${this.buttonColor};` +
        `color: ${this.textButtonColor};`
    }

    alteracaoDadosHandle(event) {
        let name = event.target.name;
        let value = event.target.value;

        if(name === 'cpf') {
            event.target.value = mascaraCpf(value);
            this.cpf = event.target.value;
        }
        else if(name === 'senha') {
            this.senha = value;
        }
    }

    loginClick() {
        this.exibirMensagemDeErro = false;
        console.log('cpf >>> ' + this.cpf);

        if(!this.cpf) {
            this.mensagemDeErro = this.msgErroCpfVazio;
            this.exibirMensagemDeErro = true;
            return;
        }

        if(!this.senha) {
            this.mensagemDeErro = this.msgErroSenhaVazia;
            this.exibirMensagemDeErro = true;
            return;
        }

        this.definirUrlDeInicio();
        this.efetuarLogin();
    }

    definirUrlDeInicio() {
        var url = new URL(window.location.href);
        var link = url.searchParams.get('startURL');
        console.log('link >>>', link);

        this.startUrl = link;
    }

    efetuarLogin() {
        login({cpf : this.cpf, password : this.senha, startUrl: this.startUrl})
        .then (result => {
            console.log('result >>> ' + JSON.stringify(result));
            if(!result.logouComSucesso) {
                console.log('Entrou no if de erro');
                this.mensagemDeErro = this.msgErroFalhaLogin;
                this.exibirMensagemDeErro = true;
                return;
            }

            window.location.href = result.url;

            console.log('Logou');
        })
        .catch(error => {
            console.error('erro: ' + error);
            console.log('erro >>>> ' + JSON.stringify(error));
        })
    }

    navegarParaEsqueciMinhaSenha() {
        this[NavigationMixin.Navigate]({
            type: 'comm__namedPage',
            attributes: {
                name: 'Forgot_Password'
            }
        });
    }

}