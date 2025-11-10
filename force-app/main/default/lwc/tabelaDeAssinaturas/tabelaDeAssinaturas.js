import { LightningElement, track } from 'lwc';
import obterFonteDeDadosDaTabelaDeAssinaturasLWC from '@salesforce/apex/QueryParametrizadaController.obterFonteDeDadosDaTabelaDeAssinaturasLWC';

import telaDeResgateDiariasTabelaColunaStatus from'@salesforce/label/c.telaDeResgateDiariasTabelaColunaStatus';
import txtTabelaDeAssinaturasCabecalhoAssinatura from '@salesforce/label/c.txtTabelaDeAssinaturasCabecalhoAssinatura';
import txtTabelaDeAssinaturasCabecalhoPlano from '@salesforce/label/c.txtTabelaDeAssinaturasCabecalhoPlano';
import txtTabelaDeAssinaturasCabecalhoValidadeDiarias from '@salesforce/label/c.txtTabelaDeAssinaturasCabecalhoValidadeDiarias';
import txtTabelaDeAssinaturasCabecalhoValidade from '@salesforce/label/c.txtTabelaDeAssinaturasCabecalhoValidade';
import txtTabelaDeAssinaturasCabecalhoDiariasContratadas from '@salesforce/label/c.txtTabelaDeAssinaturasCabecalhoDiariasContratadas';
import txtTabelaDeAssinaturasCabecalhoDiariasDisponiveis from '@salesforce/label/c.txtTabelaDeAssinaturasCabecalhoDiariasDisponiveis';
import txtTabelaDeAssinaturasCabecalhoTipoDeAssinatura from '@salesforce/label/c.txtTabelaDeAssinaturasCabecalhoTipoDeAssinatura';
import txtTabelaDeAssinaturasToolTipDiariasDisponiveis from '@salesforce/label/c.txtTabelaDeAssinaturasToolTipDiariasDisponiveis';
import txtTabelaDeAssinaturasToolTipTipoDeAssinatura from '@salesforce/label/c.txtTabelaDeAssinaturasToolTipTipoDeAssinatura';

export default class TabelaDeAssinaturas extends LightningElement {
    @track assinaturas = [];

    label = {
        txtTabelaDeAssinaturasCabecalhoAssinatura,
        txtTabelaDeAssinaturasCabecalhoPlano,
        txtTabelaDeAssinaturasCabecalhoValidadeDiarias,
        txtTabelaDeAssinaturasCabecalhoValidade,
        txtTabelaDeAssinaturasCabecalhoDiariasContratadas,
        txtTabelaDeAssinaturasCabecalhoDiariasDisponiveis,
        txtTabelaDeAssinaturasCabecalhoTipoDeAssinatura,
        telaDeResgateDiariasTabelaColunaStatus,
        txtTabelaDeAssinaturasToolTipDiariasDisponiveis,
        txtTabelaDeAssinaturasToolTipTipoDeAssinatura
    };

    async connectedCallback() {
        await this.obterAssinaturas();
        this.updateAssinaturas();
    }

    async obterAssinaturas() {
        await obterFonteDeDadosDaTabelaDeAssinaturasLWC()
        .then(result =>
        {
            this.assinaturas = result;
        })
        .catch(error => {
            console.error(error);
        });
    }

    updateAssinaturas() {

        const cores = {
            'FUTURA': 'amarelo',
            'RENOVADA': 'vermelho',
            'VIGENTE \'(NÃO RENOVÁVEL\')': 'verde',
            'VIGENTE': 'verde'
        };

        this.assinaturas = this.assinaturas.map((assinatura) => {
            let diariasDisponiveis = [...assinatura.SBQQ__CoveredAssets__r].filter(ativo => ativo.Status == 'Disponível').length;

            let ativosOrdenados = [...assinatura.SBQQ__CoveredAssets__r].sort((a, b) => {
                return new Date(b.Data_Validade_Fim__c) - new Date(a.Data_Validade_Fim__c)
            });

            let tipoAssinatura = assinatura.Vigencia__c;
            
            let corEstilo = cores[tipoAssinatura.toUpperCase()] || '';
            let estiloClasse = 'slds-cell-wrap slds-truncate slds-text-align_center ' + corEstilo;

            let dataInicioFormatada = ativosOrdenados[0].Data_Validade_Inicio__c.split('-').reverse().join('/');
            let dataFimFormatada = ativosOrdenados[0].Data_Validade_Fim__c.split('-').reverse().join('/');

            return {
                ...assinatura,
                vigenciaDiarias: `${dataInicioFormatada} a ${dataFimFormatada}`,
                tipoAssinatura,
                diariasDisponiveis,
                estiloClasse
            }
        });
    }
}