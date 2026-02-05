import { api, track } from 'lwc';
import LightningModal from 'lightning/modal';

export default class ModalSurveyMontreal extends LightningModal {
    @api title; 
    @api content; 
    @api label;
    @api okLabel; 
    @api variant; 
    @api resgateId;
    @api caseId;
    @api protocolId;

    @track iconName;
    @track iconAlternativeText;
    @track iconTitle;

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

    get exibirSurvey() {
        return this.variant === 'success' && this.resgateId;
    }

    handleOkay() {
        this.close(true);
    }
}