import { LightningElement, api, track } from 'lwc';
const columns = [
    { label: 'Nome Produto', fieldName: 'nomeProduto' },
    { label: 'Número Assinatura', fieldName: 'numeroDaAssinatura' },
    { label: 'Ciclo', fieldName: 'ciclo' },
    { label: 'Valor Mensal', fieldName: 'valorMensalDaAssinatura' }
];

export default class TabelaAssinaturaVindi extends LightningElement {

    @api assinaturas;
    columns = columns;

    get _assinaturas() {
        if(this.assinaturas) {
            return JSON.parse(this.assinaturas);
        }
        return [];
    }
}