import { LightningElement, api, wire } from 'lwc';
import { getRecord, getFieldValue } from 'lightning/uiRecordApi';
import { getFocusedTabInfo, refreshTab } from 'lightning/platformWorkspaceApi';
import realizarTransferenciaConversa from '@salesforce/apex/TransferirConversaParaBotController.realizarTransferenciaConversa';

import Id from "@salesforce/user/Id";

// Import message service features required for publishing and the message channel
import { publish, MessageContext, subscribe, unsubscribe, APPLICATION_SCOPE } from "lightning/messageService";
import transferirConversaMC from "@salesforce/messageChannel/TransferenciaConversaMessageChannel__c";
import fecharJanelaChatMC from "@salesforce/messageChannel/FecharJanelaChatMessageChannel__c";

import { toastErro } from 'c/showToast';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

import ID_OWNER_FIELD from "@salesforce/schema/MessagingSession.OwnerId";
import ID_CONVERSATION_FIELD from "@salesforce/schema/MessagingSession.Conversation.ConversationIdentifier";
import ID_CONTA_FIELD from "@salesforce/schema/MessagingSession.Conta__c";
import ID_CONTATO_FIELD from "@salesforce/schema/MessagingSession.Id_Contato__c";
import ID_PROTOCOLO_FIELD from "@salesforce/schema/MessagingSession.Protocolo__c";
import ID_AGENTE_FIELD from "@salesforce/schema/MessagingSession.Agente__c";
import NAME_FIELD from '@salesforce/schema/MessagingSession.Name';
import STATUS_FIELD from '@salesforce/schema/MessagingSession.Status';

import labelBotaoEncerrarChatComNPS from '@salesforce/label/c.labelBotaoEncerrarChatComNPS';

export default class ConversationCustom extends LightningElement {
    @api recordId;

    subscription = null;

    conversationId;
    contaId;
    loadSpinner = false;

    userId = Id;

    labels = {
        labelBotaoEncerrarChatComNPS
    }

    @wire(getRecord, {
        recordId: '$recordId',
        fields: [ID_CONTATO_FIELD, ID_PROTOCOLO_FIELD, STATUS_FIELD, ID_CONVERSATION_FIELD, 
                    ID_OWNER_FIELD, ID_AGENTE_FIELD, ID_CONTA_FIELD, NAME_FIELD]
    })
    messagingSession;

    @wire(MessageContext)
    messageContext;

    get desabilitaAcoes() {
        return (getFieldValue(this.messagingSession.data, STATUS_FIELD) !== 'Active') || 
                !getFieldValue(this.messagingSession.data, ID_PROTOCOLO_FIELD) ||
                !getFieldValue(this.messagingSession.data, ID_CONTATO_FIELD) ||
                (getFieldValue(this.messagingSession.data, STATUS_FIELD) === 'Active' && 
                 getFieldValue(this.messagingSession.data, ID_OWNER_FIELD) != this.userId);
    }

    transferirParaMelHandler() {
        this.loadSpinner = true;
        this.conversationId = getFieldValue(this.messagingSession.data, ID_CONVERSATION_FIELD);
        this.contaId = getFieldValue(this.messagingSession.data, ID_CONTA_FIELD);
        
        realizarTransferenciaConversa({ messagingSessionId: this.recordId, conversationId: this.conversationId, contaId: this.contaId })
        .then(result => {
            if (result) {
                console.log('REALIZOU A TRANSF........');
                this.subscribeToFecharJanelaChatMessageChannel();
                const payload = { workItemId: this.recordId };
                console.log(payload);
                publish(this.messageContext, transferirConversaMC, payload);
            }
        }).catch(error => {
            toastErro('Não foi possível realizar a transferência para a Mel', this, error);
            console.error(JSON.stringify(error));
        }).finally(() => {
            this.loadSpinner = false;
        });
    }

    fecharJanelaDaConversa(message) {
        console.log('chegou no evento final...');

        let nomeSessao = getFieldValue(this.messagingSession.data, NAME_FIELD);
        let msg = `A sessão do Chat ${nomeSessao} foi encerrada com sucesso!`;

        getFocusedTabInfo().then((tabInfo) => {
            refreshTab(tabInfo.tabId);
            this.showToastSucesso(msg);
        }).catch((error) => {
            console.log('nao foi possivel recuperar a aba...');
            console.error(error);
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