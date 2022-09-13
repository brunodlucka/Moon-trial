import { LightningElement, track, api, wire } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';
import UserId from '@salesforce/user/Id';
import { getRecord } from 'lightning/uiRecordApi';
import { label  } from 'c/minhasReservasCustomLabels';
import UserNameFld from '@salesforce/schema/User.Name';
import ObterInformacoesDaTela from '@salesforce/apex/InformacoesTelaInicialController.obter';

const TELA_INICIAL = 'TELA_INICIAL';
const TELA_CONSULTA_RESERVAS = 'TELA_CONSULTA_RESERVAS';

export default class ContainerMinhasReservasOmnibees extends NavigationMixin(LightningElement) {
    @track labels = label;
    userName; 

    quantidadeDeAssinaturasAtivas;
    quantidadeDeDiariasDisponiveis; 
    quantidadeDeResgatesConfirmados; 
    tela = null;
    numeroDaReserva;

    @track minhasReservas;
    @track carregouDados = false;

    @api recordId;

    get exibirTelaInicial() {
        return this.tela === TELA_INICIAL;
    }

    get exibirTelaDeConsultaReservas() {
        return this.tela === TELA_CONSULTA_RESERVAS;
    }

    connectedCallback() {
        console.log('idDoCaso ' + this.recordId);
        this.definirTela(TELA_INICIAL);
    }


    @wire(getRecord, { recordId: UserId, fields: [UserNameFld]}) 
    userDetails({error, data}) {
        if (data) {
            this.userName = data.fields.Name.value;
        } 
        else if (error) {
            console.error(error);
        }
    };

    obterInformacoesDaTela() {
        ObterInformacoesDaTela({casoId : this.recordId})
        .then((result) => {
            this.quantidadeDeAssinaturasAtivas = result.quantidadeDeAssinaturasAtivas;
            this.quantidadeDeDiariasDisponiveis = result.quantidadeDeDiariasDisponiveis;
            this.quantidadeDeResgatesConfirmados = result.quantidadeDeReservasConfirmadas;
        })
    }

    handleMinhasReservas(event) {
        this.minhasReservas = event.detail;
        this.obterInformacoesDaTela();
        this.carregouDados = true;
    }

    voltarTelaEvent() {
        this.definirTela(TELA_INICIAL);
    }

    reservaSelecionada(event) {
        this.numeroDaReserva = event.detail.numeroReserva;
        console.log('this.numeroDaReserva ' + this.numeroDaReserva);
        this.definirTela(TELA_CONSULTA_RESERVAS);
    }

    definirTela(tela) {
        this.tela = tela;
    }
}