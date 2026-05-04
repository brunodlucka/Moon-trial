import { LightningElement, api, track } from 'lwc';
import { toastErro } from 'c/showToast';

import gerarInfoComplementoReserva from '@salesforce/apex/ComplementoReservaController.gerarInfoComplementoReserva';

export default class ComplementoReserva extends LightningElement {
    @api valorTotalReserva;
    @api dtCheckIn;
    @api dtProximoVencimento;
    @api valorConsumidoReserva;
    @api assinaturaVenceAntesDataCheckin;

    valorTotalComplemento;
    quantidadeMaximaParcelas;

    parcelamentoEscolhido = null;
    @track parcelamentoOpcoes = [];

    loadSpinner = false;
    get renderizaComplemento(){
        return Boolean(this.valorTotalComplemento) && this.assinaturaVenceAntesDataCheckin;
    }

    get textoDinamicoComplemento() {
        return `Selecione mais diárias do seu plano ou pague um adicional de <b style="color: red;">R$ ${this.valorTotalComplemento.toLocaleString('pt-BR', { minimumFractionDigits: 2, maximumFractionDigits: 2 })}</b>,<br>
                que pode ser dividido em até <b style="color: red;">${this.quantidadeMaximaParcelas} ${this.quantidadeMaximaParcelas == 1 ? 'vez' : 'vezes'}</b>. Simule abaixo:`
<<<<<<< HEAD
    }
=======
            }

>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65

    @api limparComboDeParcelas(valorConsumido) {
        this.valorConsumidoReserva = valorConsumido;
        this.parcelamentoEscolhido = null;
        this.parcelamentoOpcoes = [];

        this.popularComboParcelas();
    }

    connectedCallback() {        
        this.popularComboParcelas();
    }

    popularComboParcelas() {
        this.loadSpinner = true;

        let payload = this.montarPayloadController();
        
        gerarInfoComplementoReserva({ payload })
        .then(response => {
            this.valorTotalComplemento = response.valorTotalComplemento;
            this.quantidadeMaximaParcelas = response.quantidadeMaximaParcelas;
            this.valorTargetRecebimento = response.valorTargetRecebimento;
            
<<<<<<< HEAD
=======
            this.dispatchEvent(new CustomEvent('valorcarregado', {
                detail: { valor: response.valorTotalComplemento },
                bubbles: true,
                composed: true
            }));


>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65
            if (response.quantidadeMaximaParcelas) {
                this.gerarItensComboParcelas(1, response.quantidadeMaximaParcelas, response.valorTotalComplemento);
            } else {
                this.parcelamentoHandleChange(null);
            }
        })
        .catch(error => {
            console.error(JSON.stringify(error));
            toastErro(JSON.stringify(error), this, error);
        })
        .finally(() => {
            this.loadSpinner = false;
        })
    }    

    gerarItensComboParcelas(minimoParcelas, maximoParcelas, valorTotalComplemento) {        
        let options = [];

        for (let i = minimoParcelas; i <= maximoParcelas; i++) {
            let parcela = i.toString() + 'x de R$ ' + (Math.floor((valorTotalComplemento / i) * 100) / 100).toLocaleString('pt-BR', { minimumFractionDigits: 2, maximumFractionDigits: 2 });
            let novaOpcao = { label: parcela, value: i.toString() };
            options.push(novaOpcao);
        }

        this.parcelamentoOpcoes = [...options];
    }

    montarPayloadController() {
        return {
            valorTotalReserva: this.valorTotalReserva,
            valorConsumidoReserva: this.valorConsumidoReserva,
            dtCheckIn: this.dtCheckIn,
            dtProximoVencimento: this.dtProximoVencimento
        }
    }

<<<<<<< HEAD
=======

>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65
    parcelamentoHandleChange(event) {
        const parcelas = event ? event.target.value : 0;
        this.parcelamentoEscolhido = parcelas;

        const complemento = {
            parcelas,
            valorTotalComplemento: this.valorTotalComplemento
        }

        const changeEvent = new CustomEvent('parcelacomplementochange', {
            detail: complemento
        });

        this.dispatchEvent(changeEvent);
    }
}