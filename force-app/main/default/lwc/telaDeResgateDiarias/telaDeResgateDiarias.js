import telaDeResgateDiariasTitulo from'@salesforce/label/c.telaDeResgateDiariasTitulo';
import telaDeResgateDiariasPalavraAdultos from'@salesforce/label/c.telaDeResgateDiariasPalavraAdultos';
import telaDeResgateDiariasPalavraCriancas from'@salesforce/label/c.telaDeResgateDiariasPalavraCriancas';
import telaDeResgateDiariasPalavraQuartos from'@salesforce/label/c.telaDeResgateDiariasPalavraQuartos';
import telaDeResgateDiariasPagamento from'@salesforce/label/c.telaDeResgateDiariasPagamento';
import telaDeResgateDiariasMensagemSuaReserva from'@salesforce/label/c.telaDeResgateDiariasMensagemSuaReserva';
import telaDeResgateDiariasPalavraPontos from'@salesforce/label/c.telaDeResgateDiariasPalavraPontos';
import telaDeResgateDiariasTabelaColunaAssinatura from'@salesforce/label/c.telaDeResgateDiariasTabelaColunaAssinatura';
import telaDeResgateDiariasTabelaColunaPlano from'@salesforce/label/c.telaDeResgateDiariasTabelaColunaPlano';
import telaDeResgateDiariasTabelaColunaValidadeDiarias from'@salesforce/label/c.telaDeResgateDiariasTabelaColunaValidadeDiarias';
import telaDeResgateDiariasTabelaColunaDiariasDisponiveis from'@salesforce/label/c.telaDeResgateDiariasTabelaColunaDiariasDisponiveis';
import telaDeResgateDiariasTabelaColunaDiariasSelecionadas from'@salesforce/label/c.telaDeResgateDiariasTabelaColunaDiariasSelecionadas';
import telaDeResgateDiariasTabelaColunaPontosEquivalentes from'@salesforce/label/c.telaDeResgateDiariasTabelaColunaPontosEquivalentes';
import telaDeResgateDiariasTabelaColunaDiariasNecessarias from'@salesforce/label/c.telaDeResgateDiariasTabelaColunaDiariasNecessarias';
import telaDeResgateDiariasMensagemEstouDeAcordo from'@salesforce/label/c.telaDeResgateDiariasMensagemEstouDeAcordo';
import telaDeResgateDiariasPalavraDiarias from'@salesforce/label/c.telaDeResgateDiariasPalavraDiarias';
import telaDeResgateDiariasMensagemMinhaAssinatura from'@salesforce/label/c.telaDeResgateDiariasMensagemMinhaAssinatura';
import telaDeResgateDiariasMensagemPontosTotais from'@salesforce/label/c.telaDeResgateDiariasMensagemPontosTotais';
import telaDeResgateDiariasPontosInsuficientes from'@salesforce/label/c.telaDeResgateDiariasPontosInsuficientes';
import telaDeResgateDiariasPontosSuficientes from'@salesforce/label/c.telaDeResgateDiariasPontosSuficientes';
import caracteristicasHotel from '@salesforce/label/c.SecaoCaracteristicaHotel';
import { LightningElement, api, track } from 'lwc';
import obterAssinaturasAtivas from '@salesforce/apex/TelaDeResgateDiariasController.obterAssinaturasAtivas';
import { toastErro } from 'c/showToast';
import telaDeResgateDiariasMensagemUpgrade from'@salesforce/label/c.telaDeResgateDiariasMensagemUpgrade';
import msgAguardeCarregarSpinner from '@salesforce/label/c.msgAguardeCarregarSpinner';


export default class TelaDeResgateDiarias extends LightningElement
{
    @api hotel = {};
    @api informacoesadicionaisdohotel = {};
    @api selecaoquartos = {};
    @api hospedes;
    @api checkin;
    @api checkout;
    @api quartosescolhidos = [];
    @track assinaturasAtivasDTO  = [];
    @api idDoCaso;
    @api pontostotaisquartosselecionados;
    loadSpinner = false;
    @api mostrarDetalhesDoHotelOmnibees
    modo = 2;
    naoAceitouAcordo = true;
    activeSections = ['A'];
    activeSectionsMessage = '';

    hospedesAdultos;
    hospedesCriancas;
    quantidadeQuartos;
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
    horarioCheckInFormatado;
    horarioCheckOutFormatado;
    labels =
    {telaDeResgateDiariasTitulo, telaDeResgateDiariasPalavraAdultos,
        telaDeResgateDiariasPalavraCriancas, telaDeResgateDiariasPalavraQuartos, telaDeResgateDiariasPagamento,
        telaDeResgateDiariasMensagemSuaReserva, telaDeResgateDiariasPalavraPontos,
        telaDeResgateDiariasTabelaColunaAssinatura, telaDeResgateDiariasTabelaColunaPlano,
        telaDeResgateDiariasTabelaColunaValidadeDiarias, telaDeResgateDiariasTabelaColunaDiariasDisponiveis,
        telaDeResgateDiariasTabelaColunaDiariasSelecionadas, telaDeResgateDiariasTabelaColunaPontosEquivalentes,
        telaDeResgateDiariasMensagemEstouDeAcordo, telaDeResgateDiariasPalavraDiarias,
        telaDeResgateDiariasMensagemMinhaAssinatura, telaDeResgateDiariasMensagemPontosTotais,
        telaDeResgateDiariasPontosInsuficientes, telaDeResgateDiariasPontosSuficientes, caracteristicasHotel,
        telaDeResgateDiariasTabelaColunaDiariasNecessarias, telaDeResgateDiariasMensagemUpgrade, msgAguardeCarregarSpinner

     };

    async connectedCallback() {
        try
        {
            console.log('LB Debug telaDeResgate...');
            console.log(JSON.stringify(this.quartosescolhidos));
            console.log(this.pontostotaisquartosselecionados);

            this.loadSpinner = true;
            await this.obterAssinaturasAtivas(); 
            this.converterPontuacaoParaPtBr();
            this.inserirDatasFormatadasEmPtBr();
            this.inserirHospedesEQuartos();
            this.posicionarComponenteNaTela();  
            this.buscarDiariasNecessariasAoIniciar();   
            this.horarioCheckInFormatado = this.formatarHoraEmPtBr(this.informacoesadicionaisdohotel.horario.horarioDeCheckIn);
            this.horarioCheckOutFormatado = this.formatarHoraEmPtBr(this.informacoesadicionaisdohotel.horario.horarioDeCheckOut);
        } catch(error) {
            toastErro('Erro inesperado', this, error);
        } finally {
            this.loadSpinner = false;
        }
    }

    posicionarComponenteNaTela() {
        const topo = this.template.querySelector('[data-id="dados-Reserva"]');
        window.scrollTo({top: topo, behavior: 'smooth'});
    }

    async obterAssinaturasAtivas() {
        console.log('checkin' + this.checkin);
        await obterAssinaturasAtivas({idCaso : this.idDoCaso, checkin:this.checkin})
        .then(result =>
        {
            this.assinaturasAtivasDTO = result;
        })
        .catch(error => {
            toastErro('Erro inesperado checkin', this, error);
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
    }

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
            assinatura.totalDiariasNecessarias = Math.ceil((this.pontostotaisquartosselecionados - this.pontosEquivalentesTotais)/assinatura.pontosEquivalentes);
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
            this.habilitarIndividualmenteBotao(assinatura.idBotaoDiminuir, false);

            if(isIncremento && assinatura.diariasSelecionadas == assinatura.diariasDisponiveis) {
                let iconeBotaoSomar = event.target;
                this.desabilitarIndividualmenteBotao(iconeBotaoSomar);
            }
            else {
                assinatura.diariasSelecionadas += 1;
            }
        } else {
            assinatura.diariasSelecionadas -= 1;
            if(assinatura.diariasSelecionadas == 0) {
                const idbotao = assinatura.idBotaoDiminuir;
                const iconeBotao = this.template.querySelector(`[data-id="${idbotao}"]`).firstChild;
                this.desabilitarIndividualmenteBotao(iconeBotao);
            }
        }

        assinatura.pontosEquivalentesPorAssinatura = (assinatura.pontosEquivalentes * assinatura.diariasSelecionadas).toLocaleString('pt-BR');

        this.calcularPontosEquivalentesTotal();

        if(isIncremento && assinatura.diariasSelecionadas == assinatura.diariasDisponiveis) {
            let iconeBotaoSomar = event.target;
            this.desabilitarIndividualmenteBotao(iconeBotaoSomar);
        }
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
        if(parseInt(this.pontosEquivalentesTotais) >= parseInt(this.pontostotaisquartosselecionados)) {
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

    verificarCheckboxDeAcordoDiarias()
    {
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

    verificarBotaoConfirmarReserva(){
        const checkbox = this.template.querySelector(`[data-id="checkbox-Acordo-Diarias"]`);
        this.naoAceitouAcordo = !checkbox.checked;
    }

    verificarBotoesHabilitadosOuDesabilitados() {
        this.assinaturasAtivasDTO.listaAssinaturas.forEach(assinatura => {
            this.habilitarIndividualmenteBotao(assinatura.idBotaoSomar, true);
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

    desabilitarIndividualmenteBotao(iconeBotao) {
        iconeBotao.disabled = true;
        iconeBotao.variant = "";
        const botaoSomar = iconeBotao.parentNode;
        botaoSomar.disabled = true;
        return;
    }

    habilitarIndividualmenteBotao(idBotao, increment) {
        const botao = this.template.querySelector(`[data-id="${idBotao}"]`);
        botao.disabled = false;
        let iconeBotao = botao.firstChild;
        iconeBotao.variant = increment ? "success" : "error";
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

    converterPontuacaoParaPtBr() {
        this.pontostotaisquartosselecionadosformatado = this.pontostotaisquartosselecionados.toLocaleString('pt-BR');
    }

    inserirDatasFormatadasEmPtBr() {
        this.checkout = this.formatarData(this.checkout);
        this.checkin = this.formatarData(this.checkin);
    }

    estaAntesDoMeioDia(abreviacao) {return abreviacao.indexOf('AM') != -1;}

    formatarData(data) {
        let dia  = data.getDate().toString().padStart(2, '0'),
            mes  = (data.getMonth()+1).toString().padStart(2, '0'),
            ano  = data.getFullYear();
        let convertTexto = dia+"/"+mes+"/"+ano;

        return convertTexto;
    }

    inserirHospedesEQuartos() {
        const hospede =  {adulto:0, crianca:0 };

        this.hospedes.forEach(hospedeQuarto => {
            hospede.adulto += parseInt(JSON.stringify(hospedeQuarto.adultos));
            hospede.crianca += parseInt(JSON.stringify(hospedeQuarto.criancas.length));
            });
        this.hospedesAdultos = hospede.adulto;
        this.hospedesCriancas = hospede.crianca;
        this.quantidadeQuartos = this.hospedes.length;
    }

    handleSectionToggle(event) {
        const openSections = event.detail.openSections;
        console.log('openSections ' + openSections);

        if (openSections.length === 0) {
            this.activeSectionsMessage = 'All sections are closed';
        } else {
            this.activeSectionsMessage =
                'Open sections: ' + openSections.join(', ');
        }
    }

    get hotelLink() {
        return 'https://www.google.com/maps/search/?api=1&query=' + this.hotel.latitude + '%2C' + this.hotel.longitude;
    }

    buscarDiariasNecessariasAoIniciar(){
        this.assinaturasAtivasDTO.listaAssinaturas.forEach(assinatura => {
            assinatura.totalDiariasNecessarias = Math.ceil((this.pontostotaisquartosselecionados - this.pontosEquivalentesTotais)/assinatura.pontosEquivalentes);
            if(assinatura.totalDiariasNecessarias < 0){
                assinatura.totalDiariasNecessarias = 0;
            }
        });       
    }  
    
    formatarHoraEmPtBr(hora) {
        const splitTime = hora.split(" ");
        const splitTime2 = splitTime[0].split(':');
        const abreviacao = splitTime[1];

        let horaSemMinutos = splitTime2[0];
        let intHoraSemMinutos = parseInt(horaSemMinutos);
        let minutos = splitTime2[1];

        let horaFormatada;

        if(this.estaAntesDoMeioDia(abreviacao)) {
            if(intHoraSemMinutos == 12) {
                horaFormatada = '00' + ':' + minutos;
                return horaFormatada;
            }
            horaFormatada = horaSemMinutos + ':' + minutos;
            return horaFormatada;
        }

        if(intHoraSemMinutos == 12) {
            horaFormatada = intHoraSemMinutos + ':' + minutos;
            return horaFormatada;
        }
        horaFormatada = (intHoraSemMinutos + 12) + ':' + minutos;
        return horaFormatada;
    }
    
    confirmarHospedesClickHandler() {
        let objetoParam = {
            totalPontosQuartos : this.pontostotaisquartosselecionados,
            quartosEscolhidos : this.quartosescolhidos,
            checkinFormatado : this.checkin,
            checkoutFormatado : this.checkout,
            qtdAdulto : this.hospedesAdultos,
            qtdCrianca : this.hospedesCriancas,
            qtdQuartos : this.quantidadeQuartos,
            horarioEntrada : this.horarioCheckInFormatado,
            horarioSaida : this.horarioCheckOutFormatado,
            assinaturasAtivas : this.assinaturasAtivasDTO,
            qtdDiarias : this.totalDiariasSelecionadas,
            qtdAssinaturas : this.totalAssinaturasSelecionadas
        };
        this.dispatchEvent(new CustomEvent("exibirinformarhospedesreserva", { detail: objetoParam }));
    }
}