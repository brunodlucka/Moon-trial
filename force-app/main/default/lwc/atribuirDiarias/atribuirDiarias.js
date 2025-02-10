import { api, LightningElement, track, wire } from 'lwc';
import consultarAssinaturas from '@salesforce/apex/AtribuirDiariasController.consultarAssinaturas';
import { CloseActionScreenEvent } from 'lightning/actions';
import { CurrentPageReference } from 'lightning/navigation';
import { toastErro, toastAviso } from 'c/showToast';

const ERRO_INESPERADO_MSG = "Ocorreu um erro inesperado";
const MAXIMO_DIARIAS_MSG = "Atingiu o máximo de diárias";
const SALVAR = "salvar";

export default class AtribuirDiarias extends LightningElement {

    @api inputValor; // Recebe um valor do Flow --> Verificar necessidade!!
    @api outputValor; // Retorna um valor ao Flow
    @api recordId;
    @track detalhesAssinaturaDTO;
    @track carregouDados = false;
    @track loadSpinner = false;
    @track isDialogVisible = false;

    connectedCallback() {
        this.consultarAssinaturas();
    }

    consultarAssinaturas() {
        this.loadSpinner = true;
        consultarAssinaturas ({resgateId : this.inputValor})

        .then(result => {
            this.detalhesAssinaturaDTO = result;
            this.carregouDados = true;

            
            this.calcularValorCreditoTotal();

        }).catch(error => {
            toastErro(ERRO_INESPERADO_MSG, this, error);

        }).finally(() => {
            this.loadSpinner = false;
        });
    }

    handleDecrement(event) {
        let assinaturaId = event.target.dataset.id;
        const assinaturaIndex = this.detalhesAssinaturaDTO.assinaturasDTO.findIndex(assinatura => assinatura.id === assinaturaId);
        let assinatura = this.detalhesAssinaturaDTO.assinaturasDTO[assinaturaIndex];

        this.atualizarDiariasAUtilizar(assinatura, assinaturaIndex, false);
    }

    handleIncrement(event) {
        let assinaturaId = event.target.dataset.id;
        const assinaturaIndex = this.detalhesAssinaturaDTO.assinaturasDTO.findIndex(assinatura => assinatura.id === assinaturaId);
        let assinatura = this.detalhesAssinaturaDTO.assinaturasDTO[assinaturaIndex];

        this.atualizarDiariasAUtilizar(assinatura, assinaturaIndex, true);
    }

    atualizarDiariasAUtilizar(assinatura, assinaturaIndex, isIncremento) {
        if(!isIncremento && assinatura.diariasAUtilizar == 0) {
            return;
        }
        if(isIncremento && assinatura.diariasAUtilizar == assinatura.diariasUtilizadas) {
            toastAviso(MAXIMO_DIARIAS_MSG, this);
            return;
        }
        if(isIncremento) {
            assinatura.diariasAUtilizar += 1;
        } else {
            assinatura.diariasAUtilizar -= 1;
        }

        assinatura.valorCredito = assinatura.valorUnitario * assinatura.diariasAUtilizar;
        assinatura.valorCreditoEmString = assinatura.valorCredito.toLocaleString('pt-BR', { style: 'currency', currency: 'BRL' });

        this.detalhesAssinaturaDTO.assinaturasDTO.splice(assinaturaIndex, 1, assinatura);

        this.calcularValorCreditoTotal();
    }

    calcularValorCreditoTotal() {
        this.detalhesAssinaturaDTO.valorCreditoTotal = 0;
        this.detalhesAssinaturaDTO.assinaturasDTO.forEach(assinatura => {
           this.detalhesAssinaturaDTO.valorCreditoTotal += assinatura.valorCredito;
        });
        this.detalhesAssinaturaDTO.valorCreditoTotalEmString = this.detalhesAssinaturaDTO.valorCreditoTotal.toLocaleString('pt-BR', { style: 'currency', currency: 'BRL' });
    }

    salvarClick(event) {
        if(event.target.name === SALVAR) {

            this.construirResultado();
            this.isDialogVisible = true;

        } else {
            this.dispatchEvent(new CloseActionScreenEvent());
        }
    }

    
    construirResultado() {
        this.loadSpinner = true;
        this.outputValor = JSON.stringify(this.detalhesAssinaturaDTO);
        this.loadSpinner = false;
    }

    closeModalClick(event) {
        if(event.detail !== 1) {
            this.isDialogVisible = false;
        }
    }

}