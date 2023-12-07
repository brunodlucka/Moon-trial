import { LightningElement, api } from 'lwc';
import CABECALHO_2_LWC_SUBFLOW_REDUCAO_DE_DIARIAS from '@salesforce/label/c.cabecalho2LWCSubflowReducaoDeDiarias';
import CABECALHO_LWC_SUBFLOW_REDUCAO_DE_DIARIAS from '@salesforce/label/c.cabecalhoLWCSubflowReducaoDeDiarias';

export default class CancelamentoAssinaturasValores extends LightningElement {
    @api ReducaoAssinaturaModel;

    cabecalhoLWCSubflowReducaoDeDiarias = CABECALHO_LWC_SUBFLOW_REDUCAO_DE_DIARIAS;
    cabecalho2LWCSubflowReducaoDeDiarias = CABECALHO_2_LWC_SUBFLOW_REDUCAO_DE_DIARIAS;

}