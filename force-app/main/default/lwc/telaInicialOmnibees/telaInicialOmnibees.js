import { LightningElement, track, api, wire } from 'lwc';
import UserId from '@salesforce/user/Id';
import { getRecord } from 'lightning/uiRecordApi';
import UserNameFld from '@salesforce/schema/User.Name';
import { toastErro } from 'c/showToast';
import AccountName from '@salesforce/schema/Case.Account.Name';
import ObterInformacoesDaTela from '@salesforce/apex/InformacoesTelaInicialController.obter';
import limiteMaximoCheckIn from '@salesforce/apex/ConfiguracaoEmpresaUtils.obterLimiteMaximoCheckIn';
import limiteMaximoCheckOut from '@salesforce/apex/ConfiguracaoEmpresaUtils.obterLimiteMaximoCheckOut';
import agendarUpdateDoCarrinho from '@salesforce/apex/CarrinhoDeReservaAgendarUpdateUseCase.agendarUpdateCarrinho';
import FORM_FACTOR from '@salesforce/client/formFactor';
import { NavigationMixin } from 'lightning/navigation';
import { CurrentPageReference } from 'lightning/navigation';
<<<<<<< HEAD
import { obterDataHojeYYYYMMDD, somarDiasNaDataYYYYMMDD, converterYYYYMMDDParaDDMMYYYY } from 'c/dateUtils';
=======
>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65

export default class TelaInicialOmnibees extends NavigationMixin(LightningElement) {
    @track hoje;
    @track dataLimiteDisponivel;

    quantidadeDeAssinaturasAtivas;
    quantidadeDeDiariasDisponiveis;
    quantidadeDeResgatesConfirmados;
    classeEstruturaTela;
    limiteCheckIn;
    limiteCheckOut;
    buscarCarrinho = false;
    currentPageReference = null;
    urlParams = {};
    carrinhoIdentificado = false;
    enviadoParaAgendamento = false;

    @wire(CurrentPageReference)
    setCurrentPageReference(pageRef) {
        this.currentPageReference = pageRef;
    }

    @api
    recordId;

    userName;

    handleClickCarrinho() {
        this.buscarCarrinho = true;
    }

    showTooltip() {
        this.template.querySelector('.custom-tooltip').hidden = false;
    }

    hideTooltip() {
        this.template.querySelector('.custom-tooltip').hidden = true;
    }

    get isMobile() {
        return FORM_FACTOR === 'Small';
    }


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

            if (this.currentPageReference) {
                this.urlParams = this.currentPageReference.state;
                if(this.urlParams.token != undefined){
                    this.carrinhoIdentificado = true;
                    if(this.enviadoParaAgendamento == false){
                        this.enviarParaAgendamento(this.urlParams.token);
                        this.enviadoParaAgendamento = true;
                    }   
                }
            }

            this.obterDataAtual();
            this.obterLimiteMaximoCheckIn();
            this.obterInformacoesDaTela();
            this.verificarTipoDeTela();

        } catch (erro) {
            toastErro("Erro innesperado", this, erro);
        }
    }

    enviarParaAgendamento(token){
        agendarUpdateDoCarrinho({ token: token })
                    .then(() => {})
                    .catch(error => {
                    });
    }

    obterLimiteMaximoCheckIn() {
        limiteMaximoCheckIn()
        .then((result) => {
            this.limiteCheckIn = result;
            this.obterLimiteMaximoCheckOut();
        })
    }

    obterLimiteMaximoCheckOut() {
        limiteMaximoCheckOut()
        .then((result) => {
            this.limiteCheckOut = result;
            this.obterDataLimiteDisponivel();
        })
    }

    verificarTipoDeTela() {
        if(this.isMobile) {
            this.classeEstruturaTela = 'slds-grid slds-grid_align-center slds-wrap estruturaMobile';
        }
        else {
            this.classeEstruturaTela = 'slds-grid slds-grid_align-center slds-wrap estruturaDesktop';
        }
    }

    obterInformacoesDaTela() {
        ObterInformacoesDaTela({casoId : this.recordId})
        .then(result => {
            this.quantidadeDeAssinaturasAtivas = result.quantidadeDeAssinaturasAtivas;
            this.quantidadeDeDiariasDisponiveis = result.quantidadeDeDiariasDisponiveis;
            this.quantidadeDeResgatesConfirmados = result.quantidadeDeReservasConfirmadas;
        })
    }

    obterDataAtual() {
        this.hoje = converterYYYYMMDDParaDDMMYYYY(obterDataHojeYYYYMMDD());
    }

    obterDataLimiteDisponivel() {
<<<<<<< HEAD
        const hoje = obterDataHojeYYYYMMDD();
        const dataLimite = somarDiasNaDataYYYYMMDD(hoje, this.limiteCheckIn);
        this.dataLimiteDisponivel = converterYYYYMMDDParaDDMMYYYY(dataLimite);
=======
        this.dataLimiteDisponivel = new Date();
        this.dataLimiteDisponivel.setDate(this.dataLimiteDisponivel.getDate() + this.limiteCheckIn);
        this.dataLimiteDisponivel = this.formatarData(this.dataLimiteDisponivel);
    }

    formatarData(data){
        let tempo = data.getDate()+'/'+(data.getMonth()+1)+'/'+data.getFullYear();
        let texto = tempo.toString();
        let convertTexto = texto.replace(/\/(\d)\//, '/0$1/');
        return convertTexto;
>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65
    }
}