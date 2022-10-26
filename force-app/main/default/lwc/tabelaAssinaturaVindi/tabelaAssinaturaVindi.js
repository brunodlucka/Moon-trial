import { LightningElement, api, track } from 'lwc';
const columns = [
    { label: 'Número Assinatura', fieldName: 'numeroDaAssinatura' },
    { label: 'Nome Produto', fieldName: 'nomeProduto' },
    { label: 'Valor Mensal', fieldName: 'valorMensalDaAssinatura' },
    { label: 'Ciclo', fieldName: 'ciclo' }
]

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