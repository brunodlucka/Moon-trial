import { LightningElement, api, track } from 'lwc';
import { toastErro } from 'c/showToast';

import gerarInfoComplementoReserva from '@salesforce/apex/ComplementoReservaController.gerarInfoComplementoReserva';

export default class ComplementoReserva extends LightningElement {
    @api valorTotalReserva;
    @api dtCheckIn;
    @api dtProximoVencimento;
    @api valorConsumidoReserva;

    valorTotalComplemento;
    quantidadeMaximaParcelas;

    parcelamentoEscolhido = null;
    @track parcelamentoOpcoes = [];

    loadSpinner = false;

    get textoDinamicoComplemento() {
        return `Adicione mais diárias ao seu plano ou pague um complemento de <b style="color: red;">R$ ${this.valorTotalComplemento.toLocaleString('pt-BR', { minimumFractionDigits: 2, maximumFractionDigits: 2 })}</b>,<br>
                que pode ser dividido em até <b style="color: red;">${this.quantidadeMaximaParcelas} ${this.quantidadeMaximaParcelas == 1 ? 'vez' : 'vezes'}</b>. Simule abaixo:`
    }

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
        console.log('<==================>');
        console.log('PARAMETROS PARA CALCULAR O COMPLEMENTO...');
        console.log(payload);

        gerarInfoComplementoReserva({ payload })
        .then(response => {
            console.log('<==================>');
            console.log('RETORNO DO COMPLEMENTO CALCULADO...');
            console.log(response);

            this.valorTotalComplemento = response.valorTotalComplemento;
            this.quantidadeMaximaParcelas = response.quantidadeMaximaParcelas;
            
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
            let parcela = i.toString() + 'x de R$ ' + (Math.round((valorTotalComplemento / i) * 100) / 100).toLocaleString('pt-BR', { minimumFractionDigits: 2, maximumFractionDigits: 2 });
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