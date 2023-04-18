import { LightningElement, api, track } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';  
import alterarSenhaExec from '@salesforce/apex/AlterarSenhaController.executar';

import telaAlterarSenhaPlaceholderConfirmarNovaSenha from '@salesforce/label/c.telaAlterarSenhaPlaceholderConfirmarNovaSenha';
import telaAlterarSenhaPlaceholderNovaSenha from '@salesforce/label/c.telaAlterarSenhaPlaceholderNovaSenha';
import telaAlterarSenhaPlaceholderSenhaAtual from '@salesforce/label/c.telaAlterarSenhaPlaceholderSenhaAtual';
import telaAlterarSenhaRequerLetra from '@salesforce/label/c.telaAlterarSenhaRequerLetra';
import telaAlterarSenhaRequerNumero from '@salesforce/label/c.telaAlterarSenhaRequerNumero';
import telaAlterarSenhaRequerOitoCaracteres from '@salesforce/label/c.telaAlterarSenhaRequerOitoCaracteres';

export default class AlterarSenha extends NavigationMixin(LightningElement) {

    label = {
        telaAlterarSenhaPlaceholderConfirmarNovaSenha,
        telaAlterarSenhaPlaceholderNovaSenha,
        telaAlterarSenhaPlaceholderSenhaAtual,
        telaAlterarSenhaRequerLetra,
        telaAlterarSenhaRequerNumero,
        telaAlterarSenhaRequerOitoCaracteres
    };

    @track dialogMessage;
    @track isDialogVisible;
    @track spinner = {mostrarSpinner : false};

    @api inputColor;
    @api buttonColor;
    @api textButtonColor;
    @api textButton;
    @api errorTextColor;
    @api errorBackgroudColor;

    senhaAtual;
    novaSenha;
    novaSenha2;
    exibirMensagemDeErro = false;
    mensagemDeErro;

    renderedCallback() {
        this.preencherCores();
    }

    preencherCores() {
        this.preencherCorDoInputDeSenha();
        this.preencherCoresDoBotaoDeResetar();
        this.preencherCoresDasMensagensDeErro();
    }

    preencherCorDoInputDeSenha() {
        this.template.querySelectorAll(".slds-input").forEach(el => el.style = `background: ${this.inputColor};`);
    }

    preencherCoresDoBotaoDeResetar() {
        this.template.querySelector(".botao-resetar").style =
        `background: ${this.buttonColor};` +
        `border-color: ${this.buttonColor};` +
        `color: ${this.textButtonColor};`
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

        if(name === 'senhaAtual') {
            this.senhaAtual = event.target.value;
        }
        if(name === 'novaSenha') {
            this.novaSenha = event.target.value;
        }
        if(name === 'novaSenha2') {
            this.novaSenha2 = event.target.value;
        }
    }

    alterarSenhaClick() {
        try {
            this.exibirMensagemDeErro = false;
            this.efetuarOperacoesDeAlterarSenha();
        }
        catch (error) {
            console.error('erro: ' + error);
        }
    }

    efetuarOperacoesDeAlterarSenha() {
        this.spinner.mostrarSpinner = true;
        alterarSenhaExec({ senhaAtual : this.senhaAtual, novaSenha : this.novaSenha, confirmarNovaSenha : this.novaSenha2 })
        .then (resposta => {
            if (resposta === 'OK') {
                this.showDialog('Sua senha foi alterada com sucesso.');
                return;
            }

            this.exibirMensagemDeErroFunc(resposta);
        })
        .catch(error => {
            console.error('erro: ' + JSON.stringify(error));
        }).finally(() => {
            this.spinner.mostrarSpinner = false;
        });
    }

    exibirMensagemDeErroFunc(mensagem) {
        this.mensagemDeErro = mensagem;
        this.exibirMensagemDeErro = true;
    }

    navegarParaPaginaInicial() {
        try {
            this[NavigationMixin.Navigate]({
                type: 'comm__namedPage',
                attributes: {
                    name: 'Home'
                }
            });
        }
        catch (error) {
            console.error('erro: ' + error);
        }
    }    

    submitDetails() {
        this.isDialogVisible = false;
        this.navegarParaPaginaInicial();
    }

    showDialog(message) {
        this.dialogMessage = message;
        this.isDialogVisible = true;
    }

    validarSenha() {
        let pwdInput = this.template.querySelector(".pwdInput");
        let letter = this.template.querySelector(".letter");
        let number = this.template.querySelector(".number");
        let length = this.template.querySelector(".length");

        const lowerCaseLetters = /[a-z]/g;
        const upperCaseLetters = /[A-Z]/g;

        /* valida se possui alguma letra */
        if (pwdInput.value.match(lowerCaseLetters) || pwdInput.value.match(upperCaseLetters)) {  
            letter.classList.remove("invalid");
            letter.classList.add("valid");
        } else {
            letter.classList.remove("valid");
            letter.classList.add("invalid");
        }

        /* valida se possui algum numero */
        const numbers = /[0-9]/g;
        if (pwdInput.value.match(numbers)) {  
            number.classList.remove("invalid");
            number.classList.add("valid");
        } else {
            number.classList.remove("valid");
            number.classList.add("invalid");
        }

        /* valida se tem pelo menos 8 caracteres */
        if (pwdInput.value.length >= 8) {
            length.classList.remove("invalid");
            length.classList.add("valid");
        } else {
            length.classList.remove("valid");
            length.classList.add("invalid");
        }        
    }

    exibirEsconderSenhaClick(event) {
        try {
            const inputSenhaId = event.target.getAttribute("data-id");
            const inputSenha = this.obterInputDeSenha(inputSenhaId);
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

    obterInputDeSenha(inputSenhaId) {
        return this.template.querySelector(`[data-id="${inputSenhaId}"]`);
    }

    exibirSenha(inputSenha) {
        inputSenha.type = 'text';
        const dataId = inputSenha.getAttribute('data-id');
        this.toggleIcon(dataId);
    }

    esconderSenha(inputSenha) {
        inputSenha.type = 'password';
        const dataId = inputSenha.getAttribute('data-id');
        this.toggleIcon(dataId);
    }

    toggleIcon(dataId) {
        let iconShow = this.template.querySelector(`.${dataId}Show`);
        let iconHide = this.template.querySelector(`.${dataId}Hide`);
        iconShow.classList.toggle("hidden");
        iconHide.classList.toggle("hidden");
    }
}