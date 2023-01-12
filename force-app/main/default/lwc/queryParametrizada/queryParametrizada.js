import { LightningElement, track, api } from 'lwc';

import getCount from '@salesforce/apex/QueryParametrizadaController.getCount';
import getSum from '@salesforce/apex/QueryParametrizadaController.getSum';
import getDate from '@salesforce/apex/QueryParametrizadaController.getDate';
import getAccountidCommunity from '@salesforce/apex/QueryParametrizadaController.getAccountidCommunity';

export default class QueryParametrizada extends LightningElement {
    @api recordId;
    @api query;
    @api titulo = 'Titulo';
    @api cardColor;
    @api textColor;
    @api queryData;
    @track valor;
    @track data;
    @track error;
    @track mostrarSpinner = false;
    @track communityRecordId;
    @track mostrarData = false;

    connectedCallback(){
        this.iniciar();
    }

    renderedCallback(){
        this.atualizarCores();
    }

    handleRefresh(){
        this.atualizarValor();
        if(this.mostrarData)
            this.atualizarData();
    }

    async iniciar(){
        if(!this.recordId){
            this.communityRecordId = await getAccountidCommunity();
        }
        if(this.query){
            this.query = this.reestruturarQuery(this.query);
            this.atualizarValor();
        }
        if(this.queryData){
            this.mostrarData = true;
            this.queryData = this.reestruturarQuery(this.queryData);
            this.atualizarData();
        }
    }

    atualizarValor(){
        this.mostrarSpinner = true;
        if(this.query.includes('COUNT(')){
            getCount({query: this.query})
            .then(result => {
                this.valor = result;
                this.mostrarSpinner = false;
            })
            .catch(error => {
                this.error = error;
                console.error('erro => '+this.error.body.message);
                this.valor = 'Ocorreu um erro, contate o administrador.'
                this.mostrarSpinner = false;
            });
        }
        else if(this.query.includes('SUM(')) {
            getSum({query: this.query})
            .then(result => {
                this.valor = result;
                this.mostrarSpinner = false;
            })
            .catch(error => {
                this.error = error;
                console.error('erro => '+this.error.body.message);
                this.valor = 'Ocorreu um erro, contate o administrador.'
                this.mostrarSpinner = false;
            });
        }
    }

    atualizarData(){
        this.mostrarSpinner = true;
        getDate({query: this.queryData})
        .then(result => {
            this.data = result;
            this.mostrarSpinner = false;
            if(!this.data)
                this.mostrarData = false;
        })
        .catch(error => {
            this.error = error;
            this.mostrarData = false;
            console.error('erro => '+this.error.body.message);
            this.data = 'Ocorreu um erro, contate o administrador.'
            this.mostrarSpinner = false;
        });
    }

    reestruturarQuery(query){
        if(!this.recordId){
            query = query
                .replace(/:recordId/ig, '\''+this.communityRecordId+'\'')
                .replace(/"/g, '\'')
                .replace(/ count?/i, ' COUNT')
                .replace(/ sum?/i, ' SUM');
        }
        else {
            query = query
                .replace(/:recordId/ig, '\''+this.recordId+'\'')
                .replace(/"/g, '\'')
                .replace(/ count?/i, ' COUNT')
                .replace(/ sum?/i, ' SUM');
        }
        return query;
    }

    atualizarCores(){
        this.template.querySelectorAll("p").forEach(p => {
            p.style = 'color: ' + this.textColor;
        });

        this.template.querySelectorAll(".hr").forEach(p => {
            p.style = 'border-top: 1px solid '+ this.textColor;
        });
        
        this.template.querySelectorAll(".slds-card").forEach(p => {
            p.style = 'background: ' + this.cardColor;
        });
    }
}