import { api, LightningElement, track, wire } from 'lwc';
import consultarAssinaturas from '@salesforce/apex/ConverterDiariasController.consultarAssinaturas';
import vincularAssetsEscolhidosAoResgate from '@salesforce/apex/ConverterDiariasController.vincularAssetsEscolhidosAoResgate';
import { CloseActionScreenEvent } from 'lightning/actions';
import { CurrentPageReference } from 'lightning/navigation';
import { toastErro, toastAviso } from 'c/showToast';

const ERRO_INESPERADO_MSG = "Ocorreu um erro inesperado";
const MAXIMO_DIARIAS_MSG = "Atingiu o máximo de diárias disponíveis";
const MINIMO_DIARIAS_MSG = "É necessária a inclusão de ao menos uma diária para a conversão";
const NAO_POSSUI_DIARIAS_DISPONIVEIS_MSG = 'O cliente não possui diárias disponíveis para Conversão. Consulte a carência no Contrato Pai.'
const SALVAR = "salvar";

export default class ConverterDiarias extends LightningElement {
    @api recordId;
    @track detalhesAssinaturaDTO;
    @track carregouDados = false;
    @track loadSpinner = false;
    @track isDialogVisible = false;

    @wire(CurrentPageReference)
    getStateParameters(currentPageReference) {
        if (currentPageReference) {
            this.recordId = currentPageReference.state.recordId;
        }
    }

    connectedCallback() {
        this.consultarAssinaturas();
    }

    consultarAssinaturas() {
        this.loadSpinner = true;
        consultarAssinaturas ({resgateId : this.recordId})

        .then(result => {
            if(result.naoPossuiDiariasDisponiveis) {
                toastAviso(NAO_POSSUI_DIARIAS_DISPONIVEIS_MSG, this);
                this.dispatchEvent(new CloseActionScreenEvent());
                return;
            }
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
        if(isIncremento && assinatura.diariasAUtilizar == assinatura.diariasDisponiveis) {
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
            if(this.detalhesAssinaturaDTO.valorCreditoTotal == 0) {
                toastAviso(MINIMO_DIARIAS_MSG, this);
                return;
            }
            this.vincularAssetsEscolhidosAoResgate();
            this.isDialogVisible = true;
        } else {
            this.dispatchEvent(new CloseActionScreenEvent());
        }
    }

    closeModalClick(event) {
        if(event.detail !== 1) {
            this.isDialogVisible = false;
            this.dispatchEvent(new CloseActionScreenEvent());
            eval("$A.get('e.force:refreshView').fire();");
        }
    }

    vincularAssetsEscolhidosAoResgate() {
        this.loadSpinner = true;
        vincularAssetsEscolhidosAoResgate ({detalhesAssinaturaDTO : this.detalhesAssinaturaDTO, resgateId : this.recordId})

        .then(() => {
            this.carregouDados = true;

        }).catch(error => {
            toastErro(ERRO_INESPERADO_MSG, this, error);

        }).finally(() => {
            this.loadSpinner = false;
        });
    }
}