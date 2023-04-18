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
import telaDeResgateDiariasMensagemHelpText from '@salesforce/label/c.telaDeResgateDiariasMensagemHelpText';
import telaDeResgateDiariasResumoInformativo from '@salesforce/label/c.telaDeResgateDiariasResumoInformativo';
import telaDeResgateDiariasResumoInformativo2 from '@salesforce/label/c.telaDeResgateDiariasResumoInformativo2';
import telaDeResgateDiariasResumoEntrada from '@salesforce/label/c.telaDeResgateDiariasResumoEntrada';
import botaoAlterarReservaDatas from'@salesforce/label/c.botaoAlterarReservaDatas'; 
import telaDeAlterarReservaTabelaColunaDiariasNecessarias from'@salesforce/label/c.telaDeAlterarReservaTabelaColunaDiariasNecessarias';

 
import FORM_FACTOR from '@salesforce/client/formFactor';

import { LightningElement, api, track } from 'lwc';
import obterAssinaturasAtivas from '@salesforce/apex/AlterarDataReservaController.obterAssinaturasAtivas';
import { toastErro, toastAviso } from 'c/showToast';

export default class TelaAlterarReservaPontuacao extends LightningElement 
{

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
    @api pontuacao; 
    @api diferencaPontuacao; 
    @track loadSpinner = false;
    @api mostrarDetalhesDoHotelOmnibees;
    @api pontostotaisquartosselecionados;

    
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
    pontostotaisquartosselecionadosformatado;

    varianteBotao = "success";
    testePropriedade = false;
    totalDiariasSelecionadas = 0;
    totalAssinaturasSelecionadas = 0;
    pontosSuficientesReserva = false;
    pontosEquivalentesPorAssinatura = 0;
    pontosEquivalentesTotais = 0;
    pontosEquivalentesTotaisFormatado;
    totalDiariasNecessarias = 0;
    labels = 
    {telaDeResgateDiariasTitulo, telaDeResgateDiariasPalavraAdultos,
        telaDeResgateDiariasPalavraCriancas, telaDeResgateDiariasPalavraQuartos, telaDeResgateDiariasPagamento, 
        telaAlterarReservaMensagemSuaReserva, telaDeResgateDiariasPalavraPontos, 
        telaDeResgateDiariasTabelaColunaAssinatura, telaDeResgateDiariasTabelaColunaPlano,
        telaDeResgateDiariasTabelaColunaValidadeDiarias, telaDeResgateDiariasTabelaColunaDiariasDisponiveis,
        telaDeResgateDiariasTabelaColunaDiariasSelecionadas, telaDeResgateDiariasTabelaColunaPontosEquivalentes,
        telaDeResgateDiariasMensagemEstouDeAcordo, telaDeResgateDiariasMensagemHelpText, telaDeResgateDiariasPalavraDiarias, telaDeResgateDiariasResumoInformativo, telaDeResgateDiariasResumoInformativo2, 
        telaDeResgateDiariasMensagemMinhaAssinatura, telaDeResgateDiariasMensagemPontosTotais, telaDeResgateDiariasResumoEntrada,
        telaAlterarReservaPontuacaoPontosInsuficientes, telaAlterarReservaPontuacaoPontosSuficientes,
        botaoAlterarReservaDatas, telaDeAlterarReservaTabelaColunaDiariasNecessarias
     };

     get isMobile() {
        return FORM_FACTOR === 'Small';
    }

    async connectedCallback() {
        try
        {
            await this.obterAssinaturasAtivas();
            this.inserirDatasFormatadasEmPtBr();
            this.idDoCaso = this.informacoesDaReserva.Caso__c;
            this.buscarDiariasNecessariasAoIniciar();  

        } 
        catch(error) {
            console.error('erro 79 ', error);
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
        await obterAssinaturasAtivas({idConta : this.informacoesDaReserva.idConta, checkin:this.checkin})
        .then(result => 
        {
            this.assinaturasAtivasDTO = result;
        })
        .catch(error => {
            console.error('erro 95 ', error);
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
        if(botaoSomar != null && botaoSomar)
        {
            botaoSomar.disabled = false;
            let iconeBotao = botaoSomar.firstChild;
            iconeBotao.variant = "success";
        }
        this.calcularDiarias(event, false);

        // const assinaturaIndex = this.assinaturasAtivasDTO.listaAssinaturas.findIndex(assinatura => assinatura.id === assinaturaId);
        // let assinatura = this.assinaturasAtivasDTO.listaAssinaturas[assinaturaIndex];
        // this.calcularPontosEquivalentesPorAssinatura(assinatura, assinaturaIndex, false, event);
    }

    // handleIncrement(event) {
    //     let assinaturaId = event.target.dataset.id;
    //     const assinaturaIndex = this.assinaturasAtivasDTO.listaAssinaturas.findIndex(assinatura => assinatura.id === assinaturaId);
    //     let assinatura = this.assinaturasAtivasDTO.listaAssinaturas[assinaturaIndex];
    //     this.calcularPontosEquivalentesPorAssinatura(assinatura, assinaturaIndex, true, event);
    // }

    handleIncrement(event) {
        this.calcularDiarias(event, true);
    }

    calcularDiarias(event, isSoma) {
        let assinaturaId = event.target.dataset.id;
        const assinaturaIndex = this.assinaturasAtivasDTO.listaAssinaturas.findIndex(assinatura => assinatura.id === assinaturaId);
        // recupera o item da lista ao qual o usuario clicou no botao de adicionar
        let assinatura = this.assinaturasAtivasDTO.listaAssinaturas[assinaturaIndex];

        this.calcularPontosEquivalentesPorAssinatura(assinatura, assinaturaIndex, isSoma, event);
        this.assinaturasAtivasDTO.listaAssinaturas.forEach((assinatura, assinaturaIndex) => {
        assinatura.totalDiariasNecessarias = Math.ceil((this.diferencaPontuacao - this.pontosEquivalentesTotais)/assinatura.pontosEquivalentes);
        if(assinatura.totalDiariasNecessarias < 0){
            assinatura.totalDiariasNecessarias = 0;
        }
        this.assinaturasAtivasDTO.listaAssinaturas.splice(assinaturaIndex, 1, assinatura);
        });
    }

    calcularPontosEquivalentesPorAssinatura(assinatura, assinaturaIndex, isIncremento, event) {
        if(!isIncremento && assinatura.diariasSelecionadas == 0) {
            return;
        }

        if(isIncremento) {
            if(isIncremento && assinatura.diariasSelecionadas == assinatura.diariasDisponiveis) {
                let iconeBotaoSomar = event.target; 
                this.desabilitarIndividualmenteBotaoSomarDiarias(iconeBotaoSomar);
            }
            else {
                assinatura.diariasSelecionadas += 1;
            }
        } else {
            assinatura.diariasSelecionadas -= 1;
        }

        assinatura.pontosEquivalentesPorAssinatura = (assinatura.pontosEquivalentes * assinatura.diariasSelecionadas).toLocaleString('pt-BR');

        this.calcularPontosEquivalentesTotal();

        if(isIncremento && assinatura.diariasSelecionadas == assinatura.diariasDisponiveis) {
            let iconeBotaoSomar = event.target; 
            this.desabilitarIndividualmenteBotaoSomarDiarias(iconeBotaoSomar);
        }
        this.assinaturasAtivasDTO.listaAssinaturas.splice(assinaturaIndex, 1, assinatura);
    }

    calcularPontosEquivalentesTotal() {
        this.pontosEquivalentesTotais = 0;
        this.assinaturasAtivasDTO.listaAssinaturas.forEach(assinatura => {
        let pontosPorAssinaturaStringMetodo = (assinatura.pontosEquivalentesPorAssinatura).toString();
        let pontosSemString = pontosPorAssinaturaStringMetodo.replace(/[^0-9]/g, '');
        let pontosNumber = parseInt(pontosSemString);
        this.pontosEquivalentesTotais += pontosNumber;
        });
        this.pontosEquivalentesTotaisFormatado = this.pontosEquivalentesTotais.toLocaleString('pt-BR');
        this.verificarPontosSuficientesReserva();
    }

    verificarPontosSuficientesReserva() {
        if(parseInt(this.pontosEquivalentesTotais) >= parseInt(this.diferencaPontuacao)) {
            this.pontosSuficientesReserva = true;
            this.desabilitarTodosBotoesSomarDiarias();
        }
        else{
            this.pontosSuficientesReserva = false;  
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

        if(this.pontosSuficientesReserva){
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
        if(diariasSelecionadas == diariasDisponiveis) {
            const botao = this.template.querySelector(`[data-id="${idBotaoSomar}"]`);
            botao.disabled = true;
            let iconeBotao = botao.firstChild;
            iconeBotao.variant = "";
            return;
        }
    }

    inserirDatasFormatadasEmPtBr() {
        try {
            this.pontostotaisquartosselecionadosformatado = this.diferencaPontuacao.toLocaleString('pt-BR');
            this.dataDeCheckIn = this.checkin;
            this.dataDeCheckOut = this.checkout;
            this.checkout = this.formatarData(this.checkout);
            this.checkin = this.formatarData(this.checkin);
        } catch (erro) {
            console.error('erro 263 ', erro);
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
            assinatura.totalDiariasNecessarias = Math.ceil((this.diferencaPontuacao - this.pontosEquivalentesTotais)/assinatura.pontosEquivalentes);
            if(assinatura.totalDiariasNecessarias < 0){
                assinatura.totalDiariasNecessarias = 0;
            }
        });       
    } 

}