import { LightningElement, api, wire } from 'lwc';
import getAccountidCommunity from '@salesforce/apex/QueryParametrizadaController.getAccountidCommunity';
import getSubscriptions from '@salesforce/apex/QueryParametrizadaController.getSubscriptions';

export default class QueryParametrizadaPai extends LightningElement {
    @api recordId;
    @wire(getSubscriptions) subscriptions;
    @api cardColor1 = '#0070D2';
    @api cardColor2 = '#0070D2';
    @api cardColor3 = '#0070D2';
    @api textColor1 = '#FFFFFF';
    @api textColor2= '#FFFFFF';
    @api textColor3= '#FFFFFF';

    QUERY_CONTRATADAS = "SELECT COUNT() FROM Asset WHERE SBQQ__CurrentSubscription__c =:recordId AND Name LIKE 'Diária%'";
    QUERY_DISPONIVEIS = "SELECT COUNT() FROM Asset WHERE SBQQ__CurrentSubscription__c =:recordId AND Status = 'Disponível'";
    QUERY_RENOVADAS = "SELECT COUNT() FROM Asset WHERE SBQQ__CurrentSubscription__c =:RecordId AND Name LIKE 'Diária%' AND Status = 'Disponível' AND Vigencia_da_Diaria__c > 12";
    QUERY_DATA_CONTRATADAS = "SELECT Data_Validade_Fim__c FROM Asset WHERE SBQQ__CurrentSubscription__c =:recordId";
    QUERY_DATA_DISPONIVEIS = "SELECT Data_Validade_Fim__c FROM Asset WHERE SBQQ__CurrentSubscription__c =:recordId AND Status = 'Disponível'";
    QUERY_DATA_RENOVADAS = "SELECT Data_Validade_Fim__c FROM Asset WHERE SBQQ__CurrentSubscription__c =:RecordId AND Name LIKE 'Diária%' AND Status = 'Disponível' AND Vigencia_da_Diaria__c > 12";
}