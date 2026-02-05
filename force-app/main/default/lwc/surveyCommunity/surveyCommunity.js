import { LightningElement, api, track } from 'lwc';
import { toastAviso } from 'c/showToast';
import saveSurvey from '@salesforce/apex/SurveyController.saveSurvey';
import getOptions from '@salesforce/apex/SurveyController.getOptions';

export default class SurveyCommunity extends LightningElement {
    @api surveyExternalId;
    @api protocolId;
    @api resgateId;
    @api caseId;

    @track questions = [];
    @track responses = {};
    carregando = true;
    sucesso = false;
    
    get deveRenderizarSurvey(){
        return !this.carregando && this.questions.length > 0 && !this.sucesso;
    }

    connectedCallback(){
        this.fetchQuestions();
    }

    async fetchQuestions() {
        try {
            this.carregando = true;
            const result = await getOptions({ surveyExternalId: this.surveyExternalId });
            this.questions = result.map(q => {
                return {
                    ...q,
                    choices: q.Choices__c ? q.Choices__c.split('\n').map(choice => choice.trim()) : [],
                    required: q.Required__c
                };
            });
            console.log('Questions fetched and parsed:', this.questions);
        } catch (error) {
            console.error('Erro ao buscar perguntas:', error);
        } finally {
            this.carregando = false;
        }
    }

    handleChange(event) {
        const questionExtId = event.target.dataset.idexterno;
        const value = event.target.value;
        this.responses = { ...this.responses, [questionExtId]: value };
    }

    async handleSave() {
        if (!this.validarCamposObrigatorios()) {
            return;
        }

        try {
            this.carregando = true;
            await saveSurvey({
                caseId: this.caseId,
                protocolId: this.protocolId,
                resgateId: this.resgateId,
                surveyExternalId: this.surveyExternalId,
                responsesMap: this.responses
            });
            this.sucesso = true;
            const redirectEvent = new CustomEvent('surveycompleted');
            this.dispatchEvent(redirectEvent);
        } catch (error) {
            console.error('Erro ao salvar survey:', error);
        } finally {
            this.carregando = false;
        }
    }

    validarCamposObrigatorios() {
        let isValid = true;
        this.questions.forEach(q => {
            if (q.required && !this.responses[q.IdExterno__c]) {
                isValid = false;
            }
        });

        if (!isValid) {
            toastAviso('Por favor, responda todas as questões obrigatórias.', this);
        }

        return isValid;
    }
}