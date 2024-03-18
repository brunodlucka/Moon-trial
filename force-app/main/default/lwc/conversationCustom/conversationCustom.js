import { LightningElement, api, wire, track } from 'lwc';
import { getRecord, getFieldValue, updateRecord } from 'lightning/uiRecordApi';
import { getFocusedTabInfo, closeTab } from 'lightning/platformWorkspaceApi';
import realizarTransferenciaConversa from '@salesforce/apex/TransferirConversaParaBotController.realizarTransferenciaConversa';

// Import message service features required for publishing and the message channel
import { publish, MessageContext, subscribe, unsubscribe, APPLICATION_SCOPE } from "lightning/messageService";
import transferirConversaMC from "@salesforce/messageChannel/TransferenciaConversaMessageChannel__c";
import fecharJanelaChatMC from "@salesforce/messageChannel/FecharJanelaChatMessageChannel__c";

import { toastErro, toastSucesso } from 'c/showToast';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

import ID_FIELD from "@salesforce/schema/MessagingSession.Id";
import ID_OWNER_FIELD from "@salesforce/schema/MessagingSession.OwnerId";
import ID_CONVERSATION_FIELD from "@salesforce/schema/MessagingSession.Conversation.ConversationIdentifier";
import ID_CONTA_FIELD from "@salesforce/schema/MessagingSession.Conta__c";
import ID_CONTATO_FIELD from "@salesforce/schema/MessagingSession.Id_Contato__c";
import ID_PROTOCOLO_FIELD from "@salesforce/schema/MessagingSession.Protocolo__c";
import ID_AGENTE_FIELD from "@salesforce/schema/MessagingSession.Agente__c";
import NAME_FIELD from '@salesforce/schema/MessagingSession.Name';
import STATUS_FIELD from '@salesforce/schema/MessagingSession.Status';

import lblDominioSalesforce from '@salesforce/label/c.DominioPublico_Salesforce';
import lblSurveyIdChat from '@salesforce/label/c.SurveyId_AvaliacaoAtendimentoTelefoniaChat';

export default class ConversationCustom extends LightningElement {
    @api recordId;

    subscription = null;

    conversationId;
    contaId;
    loadSpinner = false;

    @wire(getRecord, {
        recordId: '$recordId',
        fields: [ID_CONTATO_FIELD, ID_PROTOCOLO_FIELD, STATUS_FIELD, 
                    ID_CONVERSATION_FIELD, ID_OWNER_FIELD, ID_CONTA_FIELD, NAME_FIELD]
    })
    messagingSession;

    @wire(MessageContext)
    messageContext;

    get desabilitaAcoes() {
        return getFieldValue(this.messagingSession.data, STATUS_FIELD) === 'Ended';
    }

    connectedCallback() {
        console.log('entrou no connectedCallback...');
        this.subscribeToFecharJanelaChatMessageChannel();
        console.log(JSON.stringify(this.subscription));
    }

    renderedCallback() {
        // console.log('procurando button group no renderedCallback...');
        // const body = this.refs.conversationToolKit.body;
        // console.log(body);
    }

    async enviarMensagemNPSHandler() {
        const toolKit = this.refs.conversationToolKit;

        await toolKit.sendTextMessage(this.recordId, { text: `Por favor, poderia avaliar o meu atendimento? Leva apenas alguns instantes, são apenas 2 perguntas. Sua opinião é muito importante para nós e nos ajuda a aprimorar nossos serviços na Montreal. Obrigado pela colaboração! 😀

        ${lblDominioSalesforce}avaliacaodeatendimento/TakeSurvey?id=${lblSurveyIdChat}&cId=${getFieldValue(this.messagingSession.data, ID_CONTATO_FIELD)}&protoId=${getFieldValue(this.messagingSession.data, ID_PROTOCOLO_FIELD)}` 
        });
    }

    transferirParaMelHandler() {
        this.loadSpinner = true;
        this.conversationId = getFieldValue(this.messagingSession.data, ID_CONVERSATION_FIELD);
        this.contaId = getFieldValue(this.messagingSession.data, ID_CONTA_FIELD);
        
        realizarTransferenciaConversa({ conversationId: this.conversationId, contaId: this.contaId })
        .then(result => {
            if (result) {
                this.updateMessagingSession();
            } else {
                toastErro('Não foi possível realizar a transferência para a Mel', this, null);
            }
        }).catch(error => {
            toastErro('Não foi possível realizar a transferência para a Mel', this, error);
        });
    }

    updateMessagingSession() {
        const fields = {};
        fields[ID_FIELD.fieldApiName] = this.recordId;
        fields[ID_AGENTE_FIELD.fieldApiName] = getFieldValue(this.messagingSession.data, ID_OWNER_FIELD);

        const recordInput = { fields };

        updateRecord(recordInput).then(() => {
            const payload = {};
            publish(this.messageContext, transferirConversaMC, payload);
        }).catch((error) => {
            toastErro('Não foi possível atualizar a sessão do Chat', this, error);
        }).finally(() => {
            this.loadSpinner = false;
        });
    }

    fecharJanelaDaConversa(message) {
        console.log('chegou no evento final...');

        let nomeSessao = getFieldValue(this.messagingSession.data, NAME_FIELD);
        let msg = `A sessão do Chat ${nomeSessao} foi encerrada com sucesso!`;

        this.showToastSucesso(msg);

        getFocusedTabInfo().then((tabInfo) => {
            closeTab(tabInfo.tabId);
        }).catch((error) => {
            console.log(error);
        }).finally(() => {
            console.log('chegou no fim do evento final...');
            this.unsubscribeToFecharJanelaChatMessageChannel();
        });
    }

    showToastSucesso(message) {
        const event = new ShowToastEvent({
            title: 'Montreal Viagens',
            message,
            variant: 'success'
        });
        this.dispatchEvent(event);
    }

    subscribeToFecharJanelaChatMessageChannel() {
        console.log('entrou no subscribe!');
        if (!this.subscription) {
            this.subscription = subscribe(this.messageContext, fecharJanelaChatMC, (message) => this.fecharJanelaDaConversa(message), { scope: APPLICATION_SCOPE });
        }
    }

    unsubscribeToFecharJanelaChatMessageChannel() {
        console.log('entrou no unsubscribe!');
        unsubscribe(this.subscription);
        this.subscription = null;
    }
}