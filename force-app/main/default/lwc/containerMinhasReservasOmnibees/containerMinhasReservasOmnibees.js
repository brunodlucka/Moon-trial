import { LightningElement, track, api, wire } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';
import UserId from '@salesforce/user/Id';
import { getRecord } from 'lightning/uiRecordApi';
import { label  } from 'c/minhasReservasCustomLabels';
import UserNameFld from '@salesforce/schema/User.Name';
import ObterInformacoesDaTela from '@salesforce/apex/InformacoesTelaInicialController.obter';
import FORM_FACTOR from '@salesforce/client/formFactor';

const TELA_INICIAL = 'TELA_INICIAL';
const TELA_CONSULTA_RESERVAS = 'TELA_CONSULTA_RESERVAS';
const TEXTO_EXIBIR_FILTROS = 'Ver filtros';
const TEXTO_OCULTAR_FILTROS = 'Ocultar Filtros'
export default class ContainerMinhasReservasOmnibees extends NavigationMixin(LightningElement) {
    @track labels = label;
    userName; 

    textoBotaoExibirOcultarFiltros = TEXTO_EXIBIR_FILTROS;
    quantidadeDeAssinaturasAtivas;
    quantidadeDeDiariasDisponiveis; 
    quantidadeDeResgatesConfirmados; 
    tela = null;
    numeroDaReserva;
    showFiltros = false;
    labelBtnExibirFiltros = TEXTO_EXIBIR_FILTROS;
    @track minhasReservas;
    @track carregouDados = false;

    @api recordId;

    get exibirTelaInicial() {
        return this.tela === TELA_INICIAL;
    }

    get exibirTelaDeConsultaReservas() {
        return this.tela === TELA_CONSULTA_RESERVAS;
    }

    get isMobile() {
        return FORM_FACTOR === 'Small';
    }

    connectedCallback() {
        console.log('idDoCaso ' + this.recordId);
        this.definirTela(TELA_INICIAL);
        this.verificarTipoDeTela();
    }

    verificarTipoDeTela() {
        if(this.isMobile) {
            this.classeEstruturaTela = 'slds-grid slds-grid_align-center slds-wrap estruturaMobile';
        }
        else {
            this.classeEstruturaTela = 'slds-grid slds-grid_align-center slds-wrap estruturaDesktop';
        }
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
        console.log('this.minhasReservas ' + JSON.stringify(this.minhasReservas))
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

    filtrosOnClick() {
        if (!this.showFiltros) {
            this.template.querySelector('[data-id="divfiltros"]').className='slds-hide_medium';
            this.labelBtnExibirFiltros = TEXTO_OCULTAR_FILTROS;
            this.showFiltros = true;
        } else {
            this.template.querySelector('[data-id="divfiltros"]').className='slds-show_medium';
            this.labelBtnExibirFiltros = TEXTO_EXIBIR_FILTROS;
            this.showFiltros = false;
        }
    }
}