import { LightningElement, api } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';  
import {  mascaraCpf } from 'c/mascaras';
import login from '@salesforce/apex/FormularioLoginCustomizadoController.login';


export default class FormularioLoginCustomizado extends NavigationMixin(LightningElement) {

    @api inputsColor;
    @api buttonColor;
    @api textButtonColor;
    @api textButton;
    @api errorTextColor;
    @api errorBackgroudColor;
    @api esqueciMinhaSenha;
    @api msgErroCpfVazio;
    @api msgErroSenhaVazia;
    @api msgErroFalhaLogin;

    cpf;
    senha;
    startUrl = '';
    exibirMensagemDeErro = false;
    mensagemDeErro;
    iconName = "utility:preview";

    renderedCallback() {
        this.preencherCores();
    }

    preencherCores() {
        this.preencherCoresDosCamposDeInput();
        this.preencherCoresDoBotaoDeLogin();
        this.preencherCoresDasMensagensDeErro();
    }

    preencherCoresDosCamposDeInput() {
        this.template.querySelectorAll(".slds-input").forEach(input => {
            input.style = `background: ${this.inputsColor};`;
        });
    }

    preencherCoresDoBotaoDeLogin() {
        this.template.querySelector(".botao-login").style =
        `background: ${this.buttonColor};` +
        `border-color: ${this.buttonColor};` +
        `color: ${this.textButtonColor};`;
    }

    preencherCoresDasMensagensDeErro() {
        const mensagemDeErro = this.template.querySelector(".mensagem-de-erro");
        if(mensagemDeErro) {
            mensagemDeErro.style = 
            `color: ${this.errorTextColor};` +
            `background: ${this.errorBackgroudColor};`;
        }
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
        try {
            this.exibirMensagemDeErro = false;
            this.esconderSenha(this.obterInputDeSenha());

            if(!this.cpf) {
                this.exibirMensagemDeErroParaCpfVazio();
                return;
            }

            if(!this.senha) {
                this.exibirMensagemDeErroParaSenhaVazia();
                return;
            }

            this.definirUrlDeInicio();
            this.efetuarLogin();
        } 
        catch (error) {
            console.error(error);
        }
    }

    exibirMensagemDeErroParaCpfVazio() {
        this.mensagemDeErro = this.msgErroCpfVazio;
        this.exibirMensagemDeErro = true;
    }

    exibirMensagemDeErroParaSenhaVazia() {
        this.mensagemDeErro = this.msgErroSenhaVazia;
        this.exibirMensagemDeErro = true;
    }

    definirUrlDeInicio() {
        var url = new URL(window.location.href);
        var link = url.searchParams.get('startURL');
        this.startUrl = link;
    }

    efetuarLogin() {
        login({cpf : this.cpf, password : this.senha, startUrl: this.startUrl})
        .then (result => {
            if(!result.logouComSucesso) {
                this.exibirMensagemDeErroParaFalhaDeLogin();
                return;
            }
            window.location.href = result.url;
        })
        .catch(error => {
            console.error(error);
        })
    }

    exibirMensagemDeErroParaFalhaDeLogin() {
        this.mensagemDeErro = this.msgErroFalhaLogin;
        this.exibirMensagemDeErro = true;
    }

    exibirEsconderSenhaClick() {
        try {
            const inputSenha = this.obterInputDeSenha();
            if(inputSenha.type === 'password') {
                this.exibirSenha(inputSenha);
            }
            else {
                this.esconderSenha(inputSenha);
            }
        }
        catch (error) {
            console.error(error);
        }
    }

    obterInputDeSenha() {
        return this.template.querySelector('[data-id="inputSenha"]');
    }

    exibirSenha(inputSenha) {
        inputSenha.type = 'text';
        this.iconName = 'utility:hide';
    }

    esconderSenha(inputSenha) {
        inputSenha.type = 'password';
        this.iconName = 'utility:preview';
    }

    navegarParaEsqueciMinhaSenha() {
        try {
            this[NavigationMixin.Navigate]({
                type: 'comm__namedPage',
                attributes: {
                    name: 'Forgot_Password'
                }
            });
        } 
        catch (error) {
            console.error(error);
        }
    }

<<<<<<< HEAD
}
=======
}
>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65
