import { LightningElement, api } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';  
import {  mascaraCpf } from 'c/mascaras';
import esqueciMinhaSenha from '@salesforce/apex/EsqueciMinhaSenhaController.executar';


export default class EsqueciMinhaSenha extends NavigationMixin(LightningElement) {

    @api inputColor;
    @api buttonColor;
    @api textButtonColor;
    @api textButton;
    @api errorTextColor;
    @api errorBackgroudColor;
    @api msgErroCpfVazio;
    @api msgErroFalhaAoEnviarEmail;

    cpf;
    exibirMensagemDeErro = false;
    mensagemDeErro;

    renderedCallback() {
        this.preencherCores();
    }

    preencherCores() {
        this.preencherCorDoInputDeCpf();
        this.preencherCoresDoBotaoDeResetar();
        this.preencherCoresDasMensagensDeErro();
    }

    preencherCorDoInputDeCpf() {
        this.template.querySelector(".slds-input").style = `background: ${this.inputColor};`;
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
        let value = event.target.value;

        if(name === 'cpf') {
            event.target.value = mascaraCpf(value);
            this.cpf = event.target.value;
        }
    }

    resetarSenhaClick() {
        try {
            this.exibirMensagemDeErro = false;

            if(!this.cpf) {
                this.exibirMensagemDeErroParaCpfVazio();
                return;
            }

            this.efetuarOperacoesDeEsqueciASenha();
        }
        catch (error) {
            console.error('erro: ' + error);
        }
    }

    exibirMensagemDeErroParaCpfVazio() {
        this.mensagemDeErro = this.msgErroCpfVazio;
        this.exibirMensagemDeErro = true;
    }

    efetuarOperacoesDeEsqueciASenha() {
        esqueciMinhaSenha({cpf : this.cpf})
        .then (result => {
            console.log('result >>> ' + JSON.stringify(result));
            if(!result) {
                this.exibirMensagemDeErroParaFalhaNoEnvioDoEmail();
                return;
            }

            this.navegarParaComponenteDeVerificarEmail();
        })
        .catch(error => {
            console.error('erro: ' + error);
            console.log('erro >>>> ' + JSON.stringify(error));
        })
    }

    exibirMensagemDeErroParaFalhaNoEnvioDoEmail() {
        this.mensagemDeErro = this.msgErroFalhaAoEnviarEmail;
        this.exibirMensagemDeErro = true;
    }

    navegarParaComponenteDeVerificarEmail() {
        try {
            this[NavigationMixin.Navigate]({
                type: 'comm__namedPage',
                attributes: {
                    name: 'Check_Password'
                }
            });
        }
        catch (error) {
            console.error('erro: ' + error);
        }
    }

}