import telaDeResgateDiariasTitulo from'@salesforce/label/c.telaDeResgateDiariasTitulo';
import telaDeResgateDiariasPalavraAdultos from'@salesforce/label/c.telaDeResgateDiariasPalavraAdultos';
import telaDeResgateDiariasPalavraCriancas from'@salesforce/label/c.telaDeResgateDiariasPalavraCriancas';
import telaDeResgateDiariasPalavraQuartos from'@salesforce/label/c.telaDeResgateDiariasPalavraQuartos';
import telaDeResgateDiariasPagamento from'@salesforce/label/c.telaDeResgateDiariasPagamento'; 
import telaAlterarReservaMensagemSuaReserva from'@salesforce/label/c.telaAlterarReservaMensagemSuaReserva'; 
import telaDeResgateDiariasPalavraPontos from'@salesforce/label/c.telaDeResgateDiariasPalavraPontos'; 
import telaDeResgateDiariasTabelaColunaAssinatura from'@salesforce/label/c.telaDeResgateDiariasTabelaColunaAssinatura'; 
import telaDeResgateDiariasTabelaColunaPlano from'@salesforce/label/c.telaDeResgateDiariasTabelaColunaPlano'; 
import telaDeResgateDiariasTabelaColunaValidadeDiarias from'@salesforce/label/c.telaDeResgateDiariasTabelaColunaValidadeDiarias'; 
import telaDeResgateDiariasTabelaColunaDiariasDisponiveis from'@salesforce/label/c.telaDeResgateDiariasTabelaColunaDiariasDisponiveis'; 
import telaDeResgateDiariasTabelaColunaDiariasSelecionadas from'@salesforce/label/c.telaDeResgateDiariasTabelaColunaDiariasSelecionadas'; 
import telaDeResgateDiariasTabelaColunaPontosEquivalentes from'@salesforce/label/c.telaDeResgateDiariasTabelaColunaPontosEquivalentes'; 
import telaDeResgateDiariasMensagemEstouDeAcordo from'@salesforce/label/c.telaDeResgateDiariasMensagemEstouDeAcordo'; 
import telaDeResgateDiariasPalavraDiarias from'@salesforce/label/c.telaDeResgateDiariasPalavraDiarias'; 
import telaDeResgateDiariasMensagemMinhaAssinatura from'@salesforce/label/c.telaDeResgateDiariasMensagemMinhaAssinatura'; 
import telaDeResgateDiariasMensagemPontosTotais from'@salesforce/label/c.telaDeResgateDiariasMensagemPontosTotais'; 
import telaAlterarReservaPontuacaoPontosInsuficientes from'@salesforce/label/c.telaAlterarReservaPontuacaoPontosInsuficientes'; 
import telaAlterarReservaPontuacaoPontosSuficientes from'@salesforce/label/c.telaAlterarReservaPontuacaoPontosSuficientes'; 
import botaoAlterarReservaDatas from'@salesforce/label/c.botaoAlterarReservaDatas'; 
import telaDeAlterarReservaTabelaColunaDiariasNecessarias from'@salesforce/label/c.telaDeAlterarReservaTabelaColunaDiariasNecessarias';
import msgAguardeCarregarSpinner from '@salesforce/label/c.msgAguardeCarregarSpinner';

 
import FORM_FACTOR from '@salesforce/client/formFactor';

import { LightningElement, api, track } from 'lwc';
import obterAssinaturasAtivas from '@salesforce/apex/AlterarDataReservaController.obterAssinaturasAtivas';
import { toastErro } from 'c/showToast';

export default class TelaAlterarReservaPontuacao extends LightningElement {
    @api informacoesDaReserva = [];
    @api hoteis = [];
    @api hotel = {};
    @api informacoesadicionaisdohotel = {};
    @api selecaoquartos = {};
    @api hospedes;
    @api checkin;
    @api checkout;
    @api quartosescolhidos = [];
    @track assinaturasAtivasDTO  = [];
    @api valorTotalReserva; 
    @api diferencaValorReserva; 
    @track loadSpinner = false;
    @api mostrarDetalhesDoHotelOmnibees;
    @api resgate;
    
    naoAceitouAcordo = true;
    modalAlterarReservaDataMsgIsOpen = false;
    iniciarAlteracao = false;
    idDoCaso;
    dataDeCheckIn;
    dataDeCheckOut;

    @api hospedesAdultos;
    @api hospedesCriancas;
    @api quantidadeQuartos;
    listaHospedesEQuartos;

    varianteBotao = "success";
    testePropriedade = false;
    totalDiariasSelecionadas = 0;
    totalAssinaturasSelecionadas = 0;
    valorSuficienteReserva = false;
    valorConsumidoTotal = 0;
    totalDiariasNecessarias = 0;
    labels = { telaDeResgateDiariasTitulo, telaDeResgateDiariasPalavraAdultos,
        telaDeResgateDiariasPalavraCriancas, telaDeResgateDiariasPalavraQuartos, telaDeResgateDiariasPagamento, 
        telaAlterarReservaMensagemSuaReserva, telaDeResgateDiariasPalavraPontos, 
        telaDeResgateDiariasTabelaColunaAssinatura, telaDeResgateDiariasTabelaColunaPlano,
        telaDeResgateDiariasTabelaColunaValidadeDiarias, telaDeResgateDiariasTabelaColunaDiariasDisponiveis,
        telaDeResgateDiariasTabelaColunaDiariasSelecionadas, telaDeResgateDiariasTabelaColunaPontosEquivalentes,
        telaDeResgateDiariasMensagemEstouDeAcordo, telaDeResgateDiariasPalavraDiarias, 
        telaDeResgateDiariasMensagemMinhaAssinatura, telaDeResgateDiariasMensagemPontosTotais,
        telaAlterarReservaPontuacaoPontosInsuficientes, telaAlterarReservaPontuacaoPontosSuficientes,
        botaoAlterarReservaDatas, telaDeAlterarReservaTabelaColunaDiariasNecessarias, msgAguardeCarregarSpinner
    };

    get isMobile() {
        return FORM_FACTOR === 'Small';
    }

    async connectedCallback() {
        try {
            console.log('NOVO VALOR DA RESERVA >>> ');
            console.log(this.valorTotalReserva);
            console.log('======');
            console.log('VALOR DO RESGATE ATUAL >>> ');
            console.log(this.resgate.Valor__c);
            console.log('======');
            console.log('DIFERENÇA >>> ');
            console.log(this.diferencaValorReserva);
            console.log('======');

            await this.obterAssinaturasAtivas();
            this.inserirDatasFormatadasEmPtBr();
            this.idDoCaso = this.informacoesDaReserva.Caso__c;
            this.buscarDiariasNecessariasAoIniciar();  
        } catch(error) {
            console.error(JSON.stringify(error));
            toastErro('Erro inesperado', this, error);
        }
    }

    alterarReservaAction() {
        this.modalAlterarReservaDataMsgIsOpen = true;
        this.iniciarAcaoAlterarReserva = true;
    }
    
    alterarReservaEvent(event) {
        this.closeCalendario = true;
        this.dataDeCheckIn = null;
        this.dataDeCheckOut = null;

        setTimeout(() => {
            this.msgRetorno = null;
            this.closeCalendario = false;
            this.modalAlterarReservaDataMsgIsOpen = false;
            this.showCloseButton = true;
        }, 0);
    }
 
    async obterAssinaturasAtivas() {
        this.loadSpinner = true;

        await obterAssinaturasAtivas({ idConta: this.informacoesDaReserva.idConta, checkin: this.checkin, idResgate: this.resgate.Id })
        .then(result => {
            this.assinaturasAtivasDTO = result;
        }).catch(error => {
            console.error(JSON.stringify(error));
            toastErro('Erro inesperado', this, error);
        }).finally(() => {
            this.loadSpinner = false;
        });
    }

    handleDecrement(event) {
        this.verificarBotoesHabilitadosOuDesabilitados();

        let assinaturaId = event.target.dataset.id;
        let idBotaoSomar = assinaturaId+'idBotaoSomar';
        let botaoSomar = this.template.querySelector(`[data-id="${idBotaoSomar}"]`);
        if (botaoSomar != null && botaoSomar) {
            botaoSomar.disabled = false;
            let iconeBotao = botaoSomar.firstChild;
            iconeBotao.variant = "success";
        }

        this.calcularDiarias(event, false);
    }

    handleIncrement(event) {
        this.calcularDiarias(event, true);
    }

    calcularDiarias(event, isSoma) {
        let assinaturaId = event.target.dataset.id;
        const assinaturaIndex = this.assinaturasAtivasDTO.listaAssinaturas.findIndex(assinatura => assinatura.id === assinaturaId);

        // recupera o item da lista ao qual o usuario clicou no botao de adicionar
        let assinatura = this.assinaturasAtivasDTO.listaAssinaturas[assinaturaIndex];

        this.calcularValorConsumidoPorAssinatura(assinatura, assinaturaIndex, isSoma, event);

        this.assinaturasAtivasDTO.listaAssinaturas.forEach((assinatura, assinaturaIndex) => {
            assinatura.totalDiariasNecessarias = Math.ceil((this.valorTotalReserva - this.valorConsumidoTotal) / assinatura.valorMaximoProduto);

            if (assinatura.totalDiariasNecessarias < 0) {
                assinatura.totalDiariasNecessarias = 0;
            }

            this.assinaturasAtivasDTO.listaAssinaturas.splice(assinaturaIndex, 1, assinatura);
        });
    }

    calcularValorConsumidoPorAssinatura(assinatura, assinaturaIndex, isIncremento, event) {
        if (!isIncremento && assinatura.diariasSelecionadas == 0) {
            return;
        }

        if (isIncremento) {
            if(isIncremento && assinatura.diariasSelecionadas == assinatura.diariasDisponiveis) {
                let iconeBotaoSomar = event.target; 
                this.desabilitarIndividualmenteBotaoSomarDiarias(iconeBotaoSomar);
            } else {
                assinatura.diariasSelecionadas += 1;
            }
        } else {
            assinatura.diariasSelecionadas -= 1;
        }

        assinatura.valorProdutoConsumido = (assinatura.valorMaximoProduto * assinatura.diariasSelecionadas);

        this.calcularValorConsumidoTotal();

        console.log('=====');
        console.log('ATUALIZANDO VALORES >>>> ');
        console.log(assinatura.nomeProduto);
        console.log('VALOR MAXIMO PRODUTO: ' + assinatura.valorMaximoProduto);
        console.log('VALOR PRODUTO CONSUMIDO: ' + assinatura.valorProdutoConsumido);
        console.log('VALOR CONSUMIDO TOTAL: ' + this.valorConsumidoTotal);
        console.log('=====');

        if (isIncremento && assinatura.diariasSelecionadas == assinatura.diariasDisponiveis) {
            let iconeBotaoSomar = event.target; 
            this.desabilitarIndividualmenteBotaoSomarDiarias(iconeBotaoSomar);
        }

        this.assinaturasAtivasDTO.listaAssinaturas.splice(assinaturaIndex, 1, assinatura);
    }

    calcularValorConsumidoTotal() {
        this.valorConsumidoTotal = 0;

        this.assinaturasAtivasDTO.listaAssinaturas.forEach(assinatura => {
            this.valorConsumidoTotal += assinatura.valorProdutoConsumido;
        });

        this.verificarValorConsumidoSuficienteParaReserva();
    }

    verificarValorConsumidoSuficienteParaReserva() {
        if (this.valorConsumidoTotal >= this.valorTotalReserva) {
            this.valorSuficienteReserva = true;
            this.desabilitarTodosBotoesSomarDiarias();
        }
        else {
            this.valorSuficienteReserva = false;  
        }

        this.calcularDiariasSelecionadasTotal();
    }

    calcularDiariasSelecionadasTotal() {
        this.totalDiariasSelecionadas = 0;

        this.assinaturasAtivasDTO.listaAssinaturas.forEach(assinatura => {
           this.totalDiariasSelecionadas += assinatura.diariasSelecionadas;
        });

        this.verificarCheckboxDeAcordoDiarias();
        this.calcularTotalAssinaturasSelecionadas();
    }
    
    verificarCheckboxDeAcordoDiarias() {
        const checkbox = this.template.querySelector(`[data-id="checkbox-Acordo-Diarias"]`);

        if(this.valorSuficienteReserva){
            checkbox.disabled = false;
        } else {
            checkbox.checked = false;
            checkbox.disabled = true;
            this.naoAceitouAcordo = true;
        }
    }

    calcularTotalAssinaturasSelecionadas() {
        this.totalAssinaturasSelecionadas = 0;
        this.assinaturasAtivasDTO.listaAssinaturas.forEach(assinatura => {
           if(assinatura.diariasSelecionadas >0)
           this.totalAssinaturasSelecionadas += 1;
        });
    }
 
    verificarBotaoConfirmarReserva() {
        const checkbox = this.template.querySelector(`[data-id="checkbox-Acordo-Diarias"]`);
        this.naoAceitouAcordo = !checkbox.checked;
    }

    verificarBotoesHabilitadosOuDesabilitados() {
        this.assinaturasAtivasDTO.listaAssinaturas.forEach(assinatura => {
            this.habilitarIndividualmenteBotaoSomarDiarias(assinatura.idBotaoSomar);
            this.verificarQtdDiariasSelecionadasPorAssinatura(assinatura.diariasSelecionadas, assinatura.diariasDisponiveis, assinatura.idBotaoSomar);
         });
    }

    desabilitarTodosBotoesSomarDiarias() {
        this.assinaturasAtivasDTO.listaAssinaturas.forEach(assinatura => {
            const idbotao = assinatura.idBotaoSomar;
            const botao = this.template.querySelector(`[data-id="${idbotao}"]`);
            botao.disabled = true;
            let iconeBotao = botao.firstChild;
            iconeBotao.variant = "";
         });
    }

    desabilitarIndividualmenteBotaoSomarDiarias(iconeBotaoSomar) {
        iconeBotaoSomar.disabled = true;
        iconeBotaoSomar.variant = "";
        const botaoSomar = iconeBotaoSomar.parentNode;
        botaoSomar.disabled = true;
        return;
    }

    habilitarIndividualmenteBotaoSomarDiarias(idBotaoSomar) {
        const botao = this.template.querySelector(`[data-id="${idBotaoSomar}"]`);
        botao.disabled = false;
        let iconeBotao = botao.firstChild;
        iconeBotao.variant = "success";
    }

    verificarQtdDiariasSelecionadasPorAssinatura(diariasSelecionadas, diariasDisponiveis, idBotaoSomar) {
        if (diariasSelecionadas == diariasDisponiveis) {
            const botao = this.template.querySelector(`[data-id="${idBotaoSomar}"]`);
            botao.disabled = true;
            let iconeBotao = botao.firstChild;
            iconeBotao.variant = "";
            return;
        }
    }

    inserirDatasFormatadasEmPtBr() {
        try {
            this.dataDeCheckIn = this.checkin;
            this.dataDeCheckOut = this.checkout;
            this.checkout = this.formatarData(this.checkout);
            this.checkin = this.formatarData(this.checkin);
        } catch (erro) {
            console.error(JSON.stringify(erro));
            toastErro("Erro inesperado", this, erro);
        }
    }

    estaAntesDoMeioDia(abreviacao) {return abreviacao.indexOf('AM') != -1;}

    formatarData(data) {
        let dia  = data.getDate().toString().padStart(2, '0'),
            mes  = (data.getMonth()+1).toString().padStart(2, '0'),
            ano  = data.getFullYear();
        let convertTexto = dia+"/"+mes+"/"+ano;
        return convertTexto;
    }

    buscarDiariasNecessariasAoIniciar(){
        this.assinaturasAtivasDTO.listaAssinaturas.forEach(assinatura => {
            assinatura.valorProdutoConsumido = 0;

            assinatura.totalDiariasNecessarias = Math.ceil((this.valorTotalReserva - this.valorConsumidoTotal) / assinatura.valorMaximoProduto);
            if (assinatura.totalDiariasNecessarias < 0) {
                assinatura.totalDiariasNecessarias = 0;
            }
        });         
    } 
}