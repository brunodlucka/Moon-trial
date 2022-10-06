import { api, LightningElement, track } from "lwc";

export default class SelecionarQuartosOmnibees extends LightningElement {
    @api camposParaPreenchimentoAutomaticoPesquisa;
    counterAdulto = 1;
    counterCrianca = 0;
    counterQuarto = 1;
    arrayCriancas = [];
    reservas = [];

    janelaFoiClicada = null;


    @track statusTitleQuartos = 'Selecione quantidade de pessoas e quartos';
    @track quartosVisivel = false;

    get options() {
        const opcoes = [];

        for (let idade = 1; idade < 18; idade++) {
            let rotulo;

            if (idade == 1) {
                rotulo = '1 ano';
            } else {
                rotulo = `${idade} anos`;
            }

            opcoes.push({
                label: rotulo,
                value: idade.toString(),
            });
        }

        return opcoes;
    }

    get exibirBotaoExcluirQuarto() {
        if(this.reservas.length > 1) {
            return true;
        }
        return false;
    }

    connectedCallback() {
        this.adicionarEventoDeFechamentoDoMenu();
        this.definirEstruturaInicialDeSelecaoQuartos();
        this.definicaoAutomatica();
        
    }

    disconnectedCallback() {
        this.removerEventoDeFechamentoDoMenu();
    }

    adicionarEventoDeFechamentoDoMenu() {
        this.janelaFoiClicada = () => this.close();

        window.addEventListener('click', this.janelaFoiClicada);
    }

    removerEventoDeFechamentoDoMenu() {
        window.removeEventListener('click', this.janelaFoiClicada);
    }

    definirEstruturaInicialDeSelecaoQuartos() {
        let reserva = {};

        reserva.adulto = this.counterAdulto;
        reserva.crianca = this.counterCrianca;
        reserva.criancas = this.arrayCriancas;

        this.reservas.push(reserva);

        this.gerarIndice();
    }

    gerarIndice() {
        this.reservas.forEach((reserva, index) => {
            reserva.number = index + 1;
        });
    }

    definicaoAutomatica() {
        if(!this.camposParaPreenchimentoAutomaticoPesquisa || !this.camposParaPreenchimentoAutomaticoPesquisa.hospedesAutomaticamente) {  
            return;  
        }

        let hospedesAutomaticamente = JSON.parse(JSON.stringify(this.camposParaPreenchimentoAutomaticoPesquisa.hospedesAutomaticamente));
        let counterQuarto = hospedesAutomaticamente.length;
        let counterAdulto = 0;
        let counterCrianca = 0;
        
        hospedesAutomaticamente.forEach((reserva, index) => {;
            counterCrianca = counterCrianca + reserva.criancas.length;
            counterAdulto = counterAdulto + reserva.adultos;
        });

        this.reservas = hospedesAutomaticamente;
        this.counterAdulto = counterAdulto;
        this.counterCrianca = counterCrianca;
        this.counterQuarto = counterQuarto;

    }

    close() {
        this.quartosVisivel = false;
        this.statusTitleQuartos = 'Selecione quantidade de pessoas e quartos';
        this.dispararEventoDeSelecaoDeQuarto();
    }

    dispararEventoDeSelecaoDeQuarto() {
        const eventoDeSelecaoDeQuartos = new CustomEvent('inputselecaoquartos', {
            detail: {
                inputAdulto: this.counterAdulto,
                inputCrianca: this.counterCrianca,
                inputQuarto: this.counterQuarto,
                listaQuartos: this.reservas
            }
        });

        this.dispatchEvent(eventoDeSelecaoDeQuartos);
    }

    idadeDaCriancaFoiAlterada(event) {
        const idadeDaCrianca = event.target.value;
        const numeroDaCrianca = event.target.dataset.recordFilho;

        for (let i = 0; i < this.reservas.length; i++) {
            for (let j = 0; j < this.reservas[i].criancas.length; j++) {
                if (numeroDaCrianca == this.reservas[i].criancas[j].numero) {
                    this.reservas[i].criancas[j].idade = idadeDaCrianca;
                }
            }
        }

        this.dispararEventoDeSelecaoDeQuarto();
    }

    botaoInvocaQuartos() {
        const label = this.statusLableQuartos;
        const title = this.statusTitleQuartos;

        if (label === this.statusLableQuartos && title === 'Selecione quantidade de pessoas e quartos') {
            this.statusTitleQuartos = 'Show';
            this.quartosVisivel = true;

        } else if (title === 'Show') {
            this.statusTitleQuartos = 'Selecione quantidade de pessoas e quartos';
            this.quartosVisivel = false;

            this.dispararEventoDeSelecaoDeQuarto();
        }
    }

    handleDecrementAdult(event) {
        const reservaId = event.target.dataset.reservaId;

        for (let i = 0; i < this.reservas.length; i++) {
            if (reservaId == this.reservas[i].number && this.reservas[i].adulto > 1) {
                this.counterAdulto--;
                this.reservas[i].adulto = this.reservas[i].adulto - 1;
            }
        }

        
        this.dispararEventoDeSelecaoDeQuarto();
    }

    handleIncrementAdult(event) {
        this.counterAdulto++;

        const reservaId = event.target.dataset.reservaId;

        for (let i = 0; i < this.reservas.length; i++) {
            if (reservaId == this.reservas[i].number) {
                this.reservas[i].adulto = this.reservas[i].adulto + 1;
            }
        }

        
        this.dispararEventoDeSelecaoDeQuarto();
    }


    handleDecrementChild(event) {
        const reservaId = event.target.dataset.reservaId;

        for (let i = 0; i < this.reservas.length; i++) {
            if (reservaId == this.reservas[i].number && this.reservas[i].crianca > 0) {
                this.counterCrianca--;
                this.reservas[i].crianca = this.reservas[i].crianca - 1;
                this.reservas[i].criancas.pop();
            }
        }
        
        this.dispararEventoDeSelecaoDeQuarto();
    }

    handleIncrementChild(event) {
        const numeroDaCrianca = this.counterCrianca++;

        const reservaId = event.target.dataset.reservaId;

        for (let i = 0; i < this.reservas.length; i++) {
            if (reservaId == this.reservas[i].number) {
                this.reservas[i].crianca++;

                this.reservas[i].criancas.push({
                    numero: numeroDaCrianca
                });
            }
        }
        
        this.dispararEventoDeSelecaoDeQuarto();
    }

    handleAdicionarQuarto() {
        this.counterQuarto++;
        this.counterAdulto++;

        let reserva = {};
        //reserva.quarto = this.counterQuarto;
        reserva.adulto = 1;
        reserva.crianca = 0;
        reserva.criancas = [];
        this.reservas.push(reserva);
        this.gerarIndice();
        console.log('Reservas: ' + JSON.stringify(this.reservas));
        
        this.dispararEventoDeSelecaoDeQuarto();
    }

    handleRemoverQuarto(event) {
        let reservaId = event.target.getAttribute('data-reserva-id');
        if (this.counterQuarto > 1) {
            let reserva;
            for (let i = 0; i < this.reservas.length; i++) {
                if (reservaId == this.reservas[i].number) {
                    reserva = this.reservas.slice(i);
                    this.counterAdulto = this.counterAdulto - reserva[0].adulto;//subtraindo quantidade de adultos selecionados
                    this.counterCrianca = this.counterCrianca - reserva[0].crianca;//subtraindo quantidade de crianças selecionadas
                    this.reservas.splice(i, 1);
                    this.counterQuarto--;
                    this.gerarIndice();
                    // this.reservas.forEach((reserva, index) =>{
                    //     reserva.number = index + 1;
                    // });
                }
            }
        }
        
        this.dispararEventoDeSelecaoDeQuarto();
    }

    elementoFilhoFoiClicado(event) {
        event.stopPropagation();
    }

    get statusLableQuartos() {
        let labelAdulto = parseInt(this.counterAdulto) > 1 ? ' adultos - ' : ' adulto - '; 
        let labelCrianca = parseInt(this.counterCrianca) > 1  ? ' crianças - ' : ' criança - ';
        let labelQuarto = parseInt(this.counterQuarto) > 1  ? ' quartos' : ' quarto';

        return this.counterAdulto + labelAdulto + this.counterCrianca + labelCrianca + this.counterQuarto + labelQuarto;
    }
}