/**
 * Descrição: Modal reutilizável para exibir alertas e confirmações no padrão Montreal.
 * Autor: Leonardo Barão
 * Data: 25/07/2023
 */
import { api, track } from 'lwc';
import LightningModal from 'lightning/modal';

export default class ModalMontreal extends LightningModal {
    @api title; // texto do cabeçalho do modal
    @api content; // texto do conteúdo do modal
    @api cancelLabel; // texto do botão de fechar o modal
    @api okLabel; // texto de confirmação da ação do modal
    @api variant; // tipo de ícone exibido ao lado do conteúdo da mensagem [info, error, success, question]

    @track iconName;
    @track iconAlternativeText;
    @track iconTitle;

    get spaceBetweenButtons() { 
        return this.cancelLabel && this.okLabel ? 'slds-p-right_large' : '';
    }

    connectedCallback() {
        switch (this.variant) {
            case 'success':
                this.iconName = 'action:approval';
                this.iconAlternativeText = 'Sucesso';
                this.iconTitle = 'Sucesso';
                break;
            case 'error':
                this.iconName = 'action:close';
                this.iconAlternativeText = 'Erro';
                this.iconTitle = 'Erro';
                break;
            case 'info':
                this.iconName = 'action:info';
                this.iconAlternativeText = 'Informação';
                this.iconTitle = 'Informação';
                break;          
            case 'question':
                this.iconName = 'action:question_post_action';
                this.iconAlternativeText = 'Pergunta';
                this.iconTitle = 'Pergunta';
                break;                       
            default:
                console.warn('Variante não reconhecida para determinar o ícone da mensagem');
        }
    }

    handleOkay() {
        this.close(true);
    }

    handleCancel() {
        this.close();
    }
}