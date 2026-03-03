import { api, LightningElement, track, wire } from 'lwc';
import consultarAssinaturas from '@salesforce/apex/ConverterDiariasController.consultarAssinaturasRenovadas';
import vincularAssetsEscolhidosAoResgate from '@salesforce/apex/ConverterDiariasController.vincularAssetsEscolhidosAoResgate';
import realizarAbatimentoDeFaturasEmAberto from '@salesforce/apex/ConverterDiariasController.realizarAbatimentoDeFaturasEmAberto';
import { CloseActionScreenEvent } from 'lightning/actions';
import { CurrentPageReference } from 'lightning/navigation';
import { toastErro, toastAviso } from 'c/showToast';
import { NavigationMixin } from 'lightning/navigation';

const ERRO_INESPERADO_MSG = "Ocorreu um erro inesperado";
const MAXIMO_DIARIAS_MSG = "Atingiu o máximo de diárias disponíveis";
const MAXIMO_DIARIAS_ABATIMENTO_MSG = "As diárias selecionadas já cobrem o valor para abatimento!";
const MINIMO_DIARIAS_MSG = "É necessária a inclusão de ao menos uma diária para o abatimento";
const NAO_POSSUI_DIARIAS_DISPONIVEIS_MSG = 'O cliente não possui diárias disponíveis para Abatimento. Consulte as Assinaturas Renovadas.'
const SALVAR = "salvar";

export default class ConverterDiariasAbatimento extends NavigationMixin(LightningElement) {

    @api inputResgateId; // vindo do Flow
    @api inputCasoId; // vindo do Flow
    @api inputValorParaAbater; // vindo do Flow

    @track detalhesAssinaturaDTO;
    @track carregouDados = false;
    @track loadSpinner = false;
    @track isDialogVisible = false;

    @track abrirModalConfirmacao = false;

    isLoading = false;

    connectedCallback() {
        this.consultarAssinaturas();
    }

    consultarAssinaturas() {
        this.loadSpinner = true;
        consultarAssinaturas ({resgateId : this.inputResgateId})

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

        console.log('[atualizarDiariasAUtilizar] isIncremento -> ' + isIncremento);
        console.log('[atualizarDiariasAUtilizar] this.inputValorParaAbater -> ' + this.inputValorParaAbater);
        console.log('[atualizarDiariasAUtilizar] this.detalhesAssinaturaDTO.valorCreditoTotal -> ' + this.detalhesAssinaturaDTO.valorCreditoTotal);
        console.log('[atualizarDiariasAUtilizar] assinatura.diariasAUtilizar -> ' + assinatura.diariasAUtilizar);
        console.log('[atualizarDiariasAUtilizar] assinatura.diariasDisponiveis -> ' + assinatura.diariasDisponiveis);

        if(!isIncremento && assinatura.diariasAUtilizar == 0) {
            return;
        }
        if(isIncremento && (assinatura.diariasAUtilizar == assinatura.diariasDisponiveis || this.detalhesAssinaturaDTO.valorCreditoTotal >= this.inputValorParaAbater)) {
            if(assinatura.diariasAUtilizar == assinatura.diariasDisponiveis) toastAviso(MAXIMO_DIARIAS_MSG, this);
            if(this.detalhesAssinaturaDTO.valorCreditoTotal >= this.inputValorParaAbater) toastAviso(MAXIMO_DIARIAS_ABATIMENTO_MSG, this);
            return;
        }
        if(isIncremento) {
            assinatura.diariasAUtilizar += 1;
        } else {
            assinatura.diariasAUtilizar -= 1;
        }

        assinatura.valorCredito = assinatura.valorUnitario * assinatura.diariasAUtilizar;
        assinatura.valorCreditoEmString = assinatura.valorCredito.toLocaleString('pt-BR', { style: 'currency', currency: 'BRL' });

        console.log('[atualizarDiariasAUtilizar] assinatura.valorCredito -> ' + assinatura.valorCredito);
        console.log('[atualizarDiariasAUtilizar] assinatura -> ' + assinatura);

        this.detalhesAssinaturaDTO.assinaturasDTO.splice(assinaturaIndex, 1, assinatura);

        console.log('[atualizarDiariasAUtilizar] 2 assinatura -> ' + assinatura);

        this.calcularValorCreditoTotal();
    }

    calcularValorCreditoTotal() {

        console.log('[calcularValorCreditoTotal] this.detalhesAssinaturaDTO.valorCreditoTotal -> ' + this.detalhesAssinaturaDTO.valorCreditoTotal);

        this.detalhesAssinaturaDTO.valorCreditoTotal = 0;
        this.detalhesAssinaturaDTO.assinaturasDTO.forEach(assinatura => {
            console.log('[calcularValorCreditoTotal] assinatura.valorCredito -> ' + assinatura.valorCredito);
            this.detalhesAssinaturaDTO.valorCreditoTotal += assinatura.valorCredito;
        });
        this.detalhesAssinaturaDTO.valorCreditoTotalEmString = this.detalhesAssinaturaDTO.valorCreditoTotal.toLocaleString('pt-BR', { style: 'currency', currency: 'BRL' });
        console.log('[calcularValorCreditoTotal] 2 this.detalhesAssinaturaDTO.valorCreditoTotal -> ' + this.detalhesAssinaturaDTO.valorCreditoTotal);
    }

    confirmarClick() {

        if(this.detalhesAssinaturaDTO.valorCreditoTotal == 0) {
            toastAviso(MINIMO_DIARIAS_MSG, this);
            return;
        }

        this.abrirModalConfirmacao = true;

    }

    closeModal() {
        this.abrirModalConfirmacao = false;
        this.isLoading = false;
    }

    handleCancel() {
        if (this.isLoading) return;
        this.closeModal();
    }

    async handleConfirm() {

        try {
            this.isLoading = true;

            this.vincularAssetsEscolhidosAoResgate();

            await this.realizarAbatimentoDeFaturasEmAberto();

            this.closeModal();
        } catch (error) {
            console.error('Erro ao executar ação:', error);
            toastErro(ERRO_INESPERADO_MSG, this, error);
        } finally {
            this.isLoading = false;
        }
    }

    realizarAbatimentoDeFaturasEmAberto() {
        this.loadSpinner = true;

        console.log('<<<<<<[realizarAbatimentoDeFaturasEmAberto]>>>>>>');

        realizarAbatimentoDeFaturasEmAberto ({detalhesAssinaturaDTO : this.detalhesAssinaturaDTO, resgateId : this.inputResgateId, casoId : this.inputCasoId})

        .then(result => {
            this[NavigationMixin.Navigate]({
                type: 'standard__recordPage',
                attributes: {
                    recordId: result,
                    actionName: 'view'
                }
            });
        }

        ).catch(error => {
            toastErro(ERRO_INESPERADO_MSG, this, error);

        }).finally(() => {
            this.loadSpinner = false;
        });
    }

    vincularAssetsEscolhidosAoResgate() {
        this.loadSpinner = true;
        vincularAssetsEscolhidosAoResgate ({detalhesAssinaturaDTO : this.detalhesAssinaturaDTO, resgateId : this.inputResgateId})

        .then(() => {
            this.carregouDados = true;

        }).catch(error => {
            toastErro(ERRO_INESPERADO_MSG, this, error);

        }).finally(() => {
            this.loadSpinner = false;
        });
    }

}