import { LightningElement, track, api, wire } from 'lwc';
import UserId from '@salesforce/user/Id';
import { getRecord } from 'lightning/uiRecordApi';
import UserNameFld from '@salesforce/schema/User.Name';
import { toastAviso, toastErro } from 'c/showToast';
import AccountName from '@salesforce/schema/Case.Account.Name';
import ObterInformacoesDaTela from '@salesforce/apex/InformacoesTelaInicialController.obter';

export default class TelaInicialOmnibees extends LightningElement {
    @track hoje;
    @track dataLimiteDisponivel;

    quantidadeDeAssinaturasAtivas;
    quantidadeDeDiariasDisponiveis;
    quantidadeDeResgatesConfirmados;

    @api
    recordId;

    userName;

    @wire(getRecord, { recordId: '$recordId', fields: [AccountName]}) 
    caseDetails({error, data}) {
        if (data) {
            this.userName = data.fields.Account.displayValue;
        } 
        else if (error) {
            console.error(error);
        }
    }

    @wire(getRecord, { recordId: UserId, fields: [UserNameFld]}) 
    userDetails({error, data}) {
        if (data && !this.recordId) {
            this.userName = data.fields.Name.value;
        } 
        else if (error) {
            console.error(error);
         }
    }

    connectedCallback() {
        try {
            this.obterDataAtual();
            this.obterDataLimiteDisponivel();
            this.obterInformacoesDaTela();
        } catch (erro) {
            toastErro("Erro innesperado", this, erro);
        }
    }

    obterInformacoesDaTela() {
        ObterInformacoesDaTela({casoId : this.recordId})
        .then(result => {
            this.quantidadeDeAssinaturasAtivas = result.quantidadeDeAssinaturasAtivas;
            this.quantidadeDeDiariasDisponiveis = result.quantidadeDeDiariasDisponiveis;
            this.quantidadeDeResgatesConfirmados = result.quantidadeDeReservasConfirmadas;
            console.log('resultadoTesteAssAtivas'+ JSON.stringify(this.assinaturasAtivas));
        })
    }

    obterDataAtual() {
        let fulldate = new Date();
        this.hoje = this.formatarData(fulldate);
    }

    obterDataLimiteDisponivel() {
        this.dataLimiteDisponivel = new Date();
        this.dataLimiteDisponivel.setDate(this.dataLimiteDisponivel.getDate() + 90);
        this.dataLimiteDisponivel = this.formatarData(this.dataLimiteDisponivel);
    }

    formatarData(data){
        let tempo = data.getDate()+'/'+(data.getMonth()+1)+'/'+data.getFullYear();
        let texto = tempo.toString();
        let convertTexto = texto.replace(/\/(\d)\//, '/0$1/');
        return convertTexto;
    }
}