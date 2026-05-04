import { LightningElement, api, wire } from 'lwc';
import { getRecord, getFieldValue } from 'lightning/uiRecordApi';
import { getFocusedTabInfo, refreshTab } from 'lightning/platformWorkspaceApi';
import realizarTransferenciaConversa from '@salesforce/apex/TransferirConversaParaBotController.realizarTransferenciaConversa';
import { NavigationMixin } from 'lightning/navigation';

import Id from "@salesforce/user/Id";

// Import message service features required for publishing and the message channel
import { publish, MessageContext } from "lightning/messageService";
import transferirConversaMC from "@salesforce/messageChannel/TransferenciaConversaMessageChannel__c";

import { toastErro } from 'c/showToast';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

import ID_OWNER_FIELD from "@salesforce/schema/MessagingSession.OwnerId";
import ID_CONVERSATION_FIELD from "@salesforce/schema/MessagingSession.Conversation.ConversationIdentifier";
import NAME_FIELD from '@salesforce/schema/MessagingSession.Name';
import STATUS_FIELD from '@salesforce/schema/MessagingSession.Status';
import ID_LEAD_FIELD from '@salesforce/schema/MessagingSession.LeadId';

import labelBotaoEncerrarChatComNPS from '@salesforce/label/c.labelBotaoEncerrarChatComNPS';

export default class ConversationCustom extends NavigationMixin(LightningElement) {
    @api recordId;

    conversationId;
    leadId;
    loadSpinner = false;
    direcionado = false;

    userId = Id;

    labels = {
        labelBotaoEncerrarChatComNPS
    }

    @wire(getRecord, {
        recordId: '$recordId',
        fields: [STATUS_FIELD, ID_CONVERSATION_FIELD, ID_OWNER_FIELD, NAME_FIELD, ID_LEAD_FIELD]
    })
    messagingSession;

    @wire(MessageContext)
    messageContext;

    get desabilitaAcoes() {
        var desabilitaAcoesVar = (getFieldValue(this.messagingSession.data, STATUS_FIELD) !== 'Active') || 
                                 (getFieldValue(this.messagingSession.data, STATUS_FIELD) === 'Active' && 
                                  getFieldValue(this.messagingSession.data, ID_OWNER_FIELD) != this.userId);

        this.direcionaParaLead(desabilitaAcoesVar);

        return desabilitaAcoesVar;
    }

    transferirParaMelHandler() {
        this.loadSpinner = true;

        /** publica mensagem no ouvinte AURA para realizar closeWork do Agente */
        const payload = { workItemId: this.recordId };
<<<<<<< HEAD
=======
        console.log(payload);
>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65
        publish(this.messageContext, transferirConversaMC, payload);

        this.conversationId = getFieldValue(this.messagingSession.data, ID_CONVERSATION_FIELD);
        
        /** realiza transferencia (via API) da conversa para o BOT Mel NPS realizar a pesquisa */
        realizarTransferenciaConversa({ messagingSessionId: this.recordId, conversationId: this.conversationId })
        .then(result => {
            if (result) {
                this.fecharJanelaDaConversa();
            }
        }).catch(error => {
            toastErro('Não foi possível realizar a transferência para Mel NPS', this, error);
            console.error(JSON.stringify(error));
        }).finally(() => {
            this.loadSpinner = false;
        });
    }

    fecharJanelaDaConversa() {
        let nomeSessao = getFieldValue(this.messagingSession.data, NAME_FIELD);
        let msg = `A sessão do Chat ${nomeSessao} foi encerrada com sucesso!`;

        getFocusedTabInfo().then((tabInfo) => {
            refreshTab(tabInfo.tabId);
            this.showToastSucesso(msg);
        }).catch((error) => {
            console.error(error);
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

    direcionaParaLead(desabilitaAcoesVar){
        this.leadId = getFieldValue(this.messagingSession.data, ID_LEAD_FIELD);

        if(this.leadId && this.direcionado == false && !desabilitaAcoesVar){

            this.direcionado = true;

            this[NavigationMixin.Navigate]({
                type: 'standard__recordPage',
                attributes: {
                    recordId: this.leadId,
                    objectApiName: 'Lead',
                    actionName: 'view'
                }
            });
        }
        
    }

}