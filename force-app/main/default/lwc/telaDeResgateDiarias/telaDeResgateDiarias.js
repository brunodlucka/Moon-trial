import telaDeResgateDiariasTitulo from'@salesforce/label/c.telaDeResgateDiariasTitulo';
import telaDeResgateDiariasPalavraAdultos from'@salesforce/label/c.telaDeResgateDiariasPalavraAdultos';
import telaDeResgateDiariasPalavraCriancas from'@salesforce/label/c.telaDeResgateDiariasPalavraCriancas';
import telaDeResgateDiariasPalavraQuartos from'@salesforce/label/c.telaDeResgateDiariasPalavraQuartos';
import telaDeResgateDiariasPagamento from'@salesforce/label/c.telaDeResgateDiariasPagamento';
import telaDeResgateDiariasMensagemSuaReserva from'@salesforce/label/c.telaDeResgateDiariasMensagemSuaReserva';
import telaDeResgateDiariasPalavraPontos from'@salesforce/label/c.telaDeResgateDiariasPalavraPontos';
import telaDeResgateDiariasTabelaColunaAssinatura from'@salesforce/label/c.telaDeResgateDiariasTabelaColunaAssinatura';
import telaDeResgateDiariasTabelaColunaStatus from'@salesforce/label/c.telaDeResgateDiariasTabelaColunaStatus';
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
import telaDeResgateDiariasAceiteDiariasFuturas from'@salesforce/label/c.telaDeResgateDiariasAceiteDiariasFuturas';
import caracteristicasHotel from '@salesforce/label/c.SecaoCaracteristicaHotel';
import { LightningElement, api, track } from 'lwc';
import obterAssinaturasAtivas from '@salesforce/apex/TelaDeResgateDiariasController.obterAssinaturasAtivas';
import { toastErro } from 'c/showToast';
import { formatarDataUTCParaYYYYMMDD,converterYYYYMMDDParaDataUTC } from 'c/dateUtils';
import telaDeResgateDiariasMensagemUpgrade from'@salesforce/label/c.telaDeResgateDiariasMensagemUpgrade';
import msgAguardeCarregarSpinner from '@salesforce/label/c.msgAguardeCarregarSpinner';
<<<<<<< HEAD


=======
import { atribuirOrdemDeClassificacaoDoHotel } from 'c/utils';

>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65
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
    @api valortotalreserva;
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

    varianteBotao = "success";
    testePropriedade = false;
    totalDiariasSelecionadas = 0;
    totalAssinaturasSelecionadas = 0;
    valorSuficienteReserva = false;
    valorConsumidoTotal = 0;
    totalDiariasNecessarias = 0;
<<<<<<< HEAD
=======
    jaRendenizouPopUpComplemento = false;
    txtPopUpcompleto = false;
    
>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65
    horarioCheckInFormatado;
    horarioCheckOutFormatado;
    labels =
    {telaDeResgateDiariasTitulo, telaDeResgateDiariasPalavraAdultos,
        telaDeResgateDiariasPalavraCriancas, telaDeResgateDiariasPalavraQuartos, telaDeResgateDiariasPagamento,
        telaDeResgateDiariasMensagemSuaReserva, telaDeResgateDiariasPalavraPontos,
        telaDeResgateDiariasTabelaColunaAssinatura, telaDeResgateDiariasTabelaColunaStatus, telaDeResgateDiariasTabelaColunaPlano,
        telaDeResgateDiariasTabelaColunaValidadeDiarias, telaDeResgateDiariasTabelaColunaDiariasDisponiveis,
        telaDeResgateDiariasTabelaColunaDiariasSelecionadas, telaDeResgateDiariasTabelaColunaPontosEquivalentes,
        telaDeResgateDiariasMensagemEstouDeAcordo, telaDeResgateDiariasPalavraDiarias,
        telaDeResgateDiariasMensagemMinhaAssinatura, telaDeResgateDiariasMensagemPontosTotais,
        telaDeResgateDiariasPontosInsuficientes, telaDeResgateDiariasPontosSuficientes, caracteristicasHotel,
        telaDeResgateDiariasTabelaColunaDiariasNecessarias, telaDeResgateDiariasMensagemUpgrade, msgAguardeCarregarSpinner, telaDeResgateDiariasAceiteDiariasFuturas

     };

    dtCheckIn;
    dtCheckOut;
    dtCheckInFormatada;
    dtCheckOutFormatada;

    // complemento
    quantidadeParcelasComplemento;
    valorTotalComplemento;
    valorComplementoMenorQueTarget = false;

    possuiDiariasVigentesSuficientes = false;
    possuiDiariasFuturasSuficientes = false;
    exibirPopUp = false;
    txtDiariasFuturas = false;
    txtDiariasRenovadas = false;
    assinaturasRenovadas = '';
    diariasFuturasUtilizadas = 0;

    get diariasFuturasForamSelecionadas() {
        return this.diariasFuturasUtilizadas > 0;
    }

    get obterDataProximoVencimento() {
        return this.assinaturasAtivasDTO ? this.assinaturasAtivasDTO.dtProximoVencimento : null;
    }

    get renderizaComplemento() {
        return this.assinaturasAtivasDTO && this.assinaturasAtivasDTO.dtProximoVencimento && this.assinaturasAtivasDTO.qtdNoites && this.quantidadeQuartos &&
                this.totalDiariasSelecionadas >= (this.assinaturasAtivasDTO.qtdNoites * this.quantidadeQuartos) &&
                !this.valorSuficienteReserva && !this.valorComplementoMenorQueTarget;
    }
    
    get podeAvancarParaProximaEtapa() {
        return this.valorSuficienteReserva || this.quantidadeParcelasComplemento;
    }

    get mostrarAceiteComplemento() {
        return this.quantidadeParcelasComplemento;
    }

    get textoDinamicoAceite() {
        if (this.quantidadeParcelasComplemento && this.quantidadeParcelasComplemento > 0) {
            return `<b>Concordo com o uso de <span style="color: red;">${this.totalDiariasSelecionadas} ${this.totalDiariasSelecionadas == 1 ? 'diária' : 'diárias'}</span> do meu plano 
                    e o pagamento de <span style="color: red;">R$ ${this.valorTotalComplemento.toLocaleString('pt-BR', { minimumFractionDigits: 2, maximumFractionDigits: 2 })}</span> 
                    em <span style="color: red;">${this.quantidadeParcelasComplemento} ${this.quantidadeParcelasComplemento == 1 ? 'vez' : 'vezes'}</span> 
                    para turbinar minha experiência.</b>`;
        }
        
        return `<b>Concordo com o uso de <span style="color: red;">${this.totalDiariasSelecionadas} ${this.totalDiariasSelecionadas == 1 ? 'diária' : 'diárias'}</span> do meu plano.`;
    }

    get textoTargetComplemento() {
        return `<b>Parabéns! Você acabou de economizar uma diária do seu plano!<br>
                Seriam necessárias ${this.totalDiariasSelecionadas + 1} diárias para se hospedar nessa acomodação, mas nós complementamos para você.</b>`
    }

    get assinaturaVenceAntesDataCheckin() {
        return new Date(this.assinaturasAtivasDTO.dtProximoVencimento) <= new Date(converterYYYYMMDDParaDataUTC(this.checkin));
    }

    get cssDinamicoAceite() {
        return this.quantidadeParcelasComplemento ? 'width: 768px;' : '';
    }

<<<<<<< HEAD
=======
    get textoDinamicoComplementoPop() {

        const valorParaExibir = this.valorTotalComplemento ? this.valorTotalComplemento : 0;

        return `Agora que você selecionou <b style="color: #E62638;">${this.totalDiariasSelecionadas} diária(s)</b>, você pode escolher entre <b style="color: #E62638;">pagar um complemento de R$ ${valorParaExibir.toLocaleString('pt-BR', { minimumFractionDigits: 2, maximumFractionDigits: 2 })}</b> ou utilizar mais diárias do seu plano para marcar esta reserva.<br><br>Confira as opções! <br>`;
    }

    get exibirAvisoClassificacaoHotel(){
        if( !this.assinaturaVenceAntesDataCheckin){
            if(!this.hotel || !this.assinaturasAtivasDTO || !this.assinaturasAtivasDTO.listaAssinaturas ){    
                return false
            }
            return false
        }
    
        const userClasificacao = this.assinaturasAtivasDTO.listaAssinaturas.map(a =>
            atribuirOrdemDeClassificacaoDoHotel(a.nomeProduto)
        ).filter(rank => rank !== undefined)

        const selectedClassificacoes = this.quartosescolhidos.flatMap(quarto => quarto.tarifas.map(tarifa => tarifa.classificacao));
        const selectedRanks = selectedClassificacoes.map(classificacao => atribuirOrdemDeClassificacaoDoHotel(classificacao)).filter(rank => rank !== null && rank !== undefined);
        const selectedMax = selectedRanks.length > 0 ? Math.max(...selectedRanks) : 0;
        const usarClasificacaoMaxima = userClasificacao.length > 0 ? Math.max(...userClasificacao) : 0

        return (usarClasificacaoMaxima < selectedMax);
    }

    get exibirAvisoClassificacaoHotelTexto(){
        return `Você escolheu um hotel de categoria superior ao seu plano, você pode utilizar mais diárias ou pagar um complemento nesta reserva. <b style="color: #E62638;">Ao selecionar ${this.assinaturasAtivasDTO.qtdNoites} diária(s)</b>, as opções serão apresentadas para você decidir.`;
    }

>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65
    async connectedCallback() {
        try
        {
            this.loadSpinner = true;
            await this.obterAssinaturasAtivas(); 
            this.inserirHospedesEQuartos();
            this.posicionarComponenteNaTela();  
<<<<<<< HEAD
            this.buscarDiariasNecessariasAoIniciar();   
=======
            this.buscarDiariasNecessariasAoIniciar();
>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65
            this.horarioCheckInFormatado = this.formatarHoraEmPtBr(this.informacoesadicionaisdohotel.horario.horarioDeCheckIn);
            this.horarioCheckOutFormatado = this.formatarHoraEmPtBr(this.informacoesadicionaisdohotel.horario.horarioDeCheckOut);
        } catch(error) {
            toastErro('Erro inesperado', this, error);
        } finally {
            this.loadSpinner = false;

            if(this.txtDiariasRenovadas){
                this.exibirPopUp = true;
<<<<<<< HEAD
            }else{
                if(!this.possuiDiariasVigentesSuficientes && this.possuiDiariasFuturasSuficientes){
                    this.exibirPopUp = true;
                    this.txtDiariasFuturas = true;
                }
=======
            }else if(!this.possuiDiariasVigentesSuficientes && this.possuiDiariasFuturasSuficientes){
                this.exibirPopUp = true;
                this.txtDiariasFuturas = true;
>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65
            }
        }

    }

    handleValorComplementoCarregado(event) {
        this.valorTotalComplemento = event.detail.valor;

        if (this.renderizaComplemento && !this.jaRendenizouPopUpComplemento &&  Boolean(this.valorTotalComplemento) && this.assinaturaVenceAntesDataCheckin ) {
            this.exibirPopUp = true;
            this.txtPopUpcompleto = true;
            this.jaRendenizouPopUpComplemento = true;
        }
    }


    handleBackdropClick() {
        if(this.txtPopUpcompleto === true){
            this.jaRendenizouPopUpComplemento = true
        }else if(this.txtDiariasFuturas === true){
            this.txtDiariasFuturas = false;
            this.jaRendenizouPopUpDiariasFuturas = true;
        }else if(this.txtDiariasRenovadas === true){
            this.txtDiariasRenovadas = false;
        }
        this.fecharPopup();
    }

    handleStopPropagation(event) {
        event.stopPropagation(); 
    }

    posicionarComponenteNaTela() {
        const topo = this.template.querySelector('[data-id="dados-Reserva"]');
        window.scrollTo({top: topo, behavior: 'smooth'});
    }

    async obterAssinaturasAtivas() {
        await obterAssinaturasAtivas({ idCaso: this.idDoCaso, checkin: this.checkin, checkout: this.checkout })
        .then(result =>
        {
            this.assinaturasAtivasDTO = result;

            this.dtCheckIn = this.assinaturasAtivasDTO.dtCheckIn ? formatarDataUTCParaYYYYMMDD(new Date(this.assinaturasAtivasDTO.dtCheckIn)) : null;
            this.dtCheckInFormatada = this.assinaturasAtivasDTO.dtCheckInFormatada ? this.assinaturasAtivasDTO.dtCheckInFormatada : null;
            this.dtCheckOut = this.assinaturasAtivasDTO.dtCheckOut ? formatarDataUTCParaYYYYMMDD(new Date(this.assinaturasAtivasDTO.dtCheckOut)) : null;
            this.dtCheckOutFormatada = this.assinaturasAtivasDTO.dtCheckOutFormatada ? this.assinaturasAtivasDTO.dtCheckOutFormatada : null;
        })
        .catch(error => {
            toastErro('Erro inesperado checkin', this, error);
        });
    }

    handleDecrement(event) {
        this.valorComplementoMenorQueTarget = false;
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

<<<<<<< HEAD
    limparComboDeParcelasDoComponenteFilho() {
        this.quantidadeParcelasComplemento = null;
        this.valorTotalComplemento = null;

        const compReserva = this.template.querySelector('c-complemento-reserva');
        
        if (compReserva && this.renderizaComplemento) {
            compReserva.limparComboDeParcelas(this.valorConsumidoTotal);
        }
    }

    calcularDiarias(event, isSoma) {
        let assinaturaId = event.target.dataset.id;
        const assinaturaIndex = this.assinaturasAtivasDTO.listaAssinaturas.findIndex(assinatura => assinatura.id === assinaturaId);
        // recupera o item da lista ao qual o usuario clicou no botao de adicionar
        let assinatura = this.assinaturasAtivasDTO.listaAssinaturas[assinaturaIndex];

        if(assinatura.status == 'Futura'){
            if(isSoma){
                this.diariasFuturasUtilizadas ++;
            }else{
                this.diariasFuturasUtilizadas --;
            }
        }

        this.calcularValorConsumidoPorAssinatura(assinatura, isSoma, event);

        this.assinaturasAtivasDTO.listaAssinaturas.forEach((assinatura, assinaturaIndex) => {
            assinatura.totalDiariasNecessarias = Math.ceil((this.valortotalreserva - this.valorConsumidoTotal) / assinatura.valorMaximoProduto);

            if(assinatura.totalDiariasNecessarias < 0) {
                assinatura.totalDiariasNecessarias = 0;
            }

            this.assinaturasAtivasDTO.listaAssinaturas.splice(assinaturaIndex, 1, assinatura);
        });

        this.limparComboDeParcelasDoComponenteFilho();
    }

    calcularValorConsumidoPorAssinatura(assinatura, isIncremento, event) {
        if (!isIncremento && assinatura.diariasSelecionadas == 0) {
            return;
        }

=======

    limparComboDeParcelasDoComponenteFilho() {

        const complemento = this.template.querySelector('c-complemento-reserva');
        
        if (!complemento) {
            return;
        }

        this.quantidadeParcelasComplemento = null;
        this.valorTotalComplemento = null;
        this.valorComplementoMenorQueTarget = false;
        this.naoAceitouAcordo = true;

        if (complemento && this.renderizaComplemento) {
            complemento.limparComboDeParcelas(this.valorConsumidoTotal);
        }

    }


    calcularDiarias(event, isSoma) {
        let assinaturaId = event.target.dataset.id;
        const assinaturaIndex = this.assinaturasAtivasDTO.listaAssinaturas.findIndex(assinatura => assinatura.id === assinaturaId);
        // recupera o item da lista ao qual o usuario clicou no botao de adicionar
        let assinatura = this.assinaturasAtivasDTO.listaAssinaturas[assinaturaIndex];

        if(assinatura.status == 'Futura'){
            if(isSoma){
                this.diariasFuturasUtilizadas ++;
            }else{
                this.diariasFuturasUtilizadas --;
            }
        }

        this.calcularValorConsumidoPorAssinatura(assinatura, isSoma, event);

        this.assinaturasAtivasDTO.listaAssinaturas.forEach((assinaturaItem, index) => {
            assinaturaItem.totalDiariasNecessarias = Math.ceil((this.valortotalreserva - this.valorConsumidoTotal) / assinaturaItem.valorMaximoProduto);

            if(assinaturaItem.totalDiariasNecessarias < 0) {
                assinaturaItem.totalDiariasNecessarias = 0;
            }

            this.assinaturasAtivasDTO.listaAssinaturas.splice(index, 1, assinaturaItem);
        });

        this.limparComboDeParcelasDoComponenteFilho();

    }

    calcularValorConsumidoPorAssinatura(assinatura, isIncremento, event) {
        if (!isIncremento && assinatura.diariasSelecionadas == 0) {
            return;
        }

>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65
        if (isIncremento) {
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

            if (assinatura.diariasSelecionadas == 0) {
                const idbotao = assinatura.idBotaoDiminuir;
                const iconeBotao = this.template.querySelector(`[data-id="${idbotao}"]`).firstChild;
                this.desabilitarIndividualmenteBotao(iconeBotao);
            }
        }

        assinatura.valorProdutoConsumido = (assinatura.valorMaximoProduto * assinatura.diariasSelecionadas);

        this.calcularValorConsumidoTotal();

        if(isIncremento && assinatura.diariasSelecionadas == assinatura.diariasDisponiveis) {
            let iconeBotaoSomar = event.target;
            this.desabilitarIndividualmenteBotao(iconeBotaoSomar);
        }
    }

    calcularValorConsumidoTotal() {
        this.valorConsumidoTotal = 0;

        this.assinaturasAtivasDTO.listaAssinaturas.forEach(assinatura => {
            this.valorConsumidoTotal += assinatura.valorProdutoConsumido;
        });

        this.verificarValorConsumidoSuficienteParaReserva();
    }

    verificarValorConsumidoSuficienteParaReserva() {
        if (this.valorConsumidoTotal >= this.valortotalreserva) {
            this.valorSuficienteReserva = true;
            this.desabilitarTodosBotoesSomarDiarias();
        } else{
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
        const checkboxComplemento = this.template.querySelector(`[data-id="checkbox-Acordo-Complemento"]`);

        if (checkbox && !this.valorSuficienteReserva) {
            checkbox.checked = false;
            this.naoAceitouAcordo = true;
        }

        if (checkboxComplemento && !this.valorSuficienteReserva) {
            checkboxComplemento.checked = false;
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
        const checkboxComplemento = this.template.querySelector(`[data-id="checkbox-Acordo-Complemento"]`);
        const checkboxDiariasFuturas = this.template.querySelector(`[data-id="checkbox-Acordo-Diarias-Futuras"]`);

        if (checkboxComplemento) {
            if(checkboxDiariasFuturas){
                this.naoAceitouAcordo = !checkbox.checked || !checkboxComplemento.checked || !checkboxDiariasFuturas.checked;
            }else{
                this.naoAceitouAcordo = !checkbox.checked || !checkboxComplemento.checked;
            }
        } else {
            if(checkboxDiariasFuturas){
                this.naoAceitouAcordo = !checkbox.checked || !checkboxDiariasFuturas.checked;
            }else{
                this.naoAceitouAcordo = !checkbox.checked;
            }
        }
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

    estaAntesDoMeioDia(abreviacao) {return abreviacao.indexOf('AM') != -1;}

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

    get hotelLink() {
        return 'https://www.google.com/maps/search/?api=1&query=' + this.hotel.latitude + '%2C' + this.hotel.longitude;
    }

    fecharPopup() {
        this.exibirPopUp = false;
    }

    buscarDiariasNecessariasAoIniciar(){
        this.assinaturasAtivasDTO.listaAssinaturas.forEach(assinatura => {
            assinatura.valorProdutoConsumido = 0;

            assinatura.totalDiariasNecessarias = Math.ceil((this.valortotalreserva - this.valorConsumidoTotal) / assinatura.valorMaximoProduto);
            if (assinatura.totalDiariasNecessarias < 0) {
                assinatura.totalDiariasNecessarias = 0;
            }

            if(assinatura.status == 'Renovada'){
                this.txtDiariasRenovadas = true;
                this.assinaturasRenovadas = this.assinaturasRenovadas + ' ' + assinatura.nomeAssinatura;
            }

            if(assinatura.diariasDisponiveis >= assinatura.totalDiariasNecessarias){
                if(assinatura.status != 'Futura'){
                    this.possuiDiariasVigentesSuficientes = true;
                }else{
                    this.possuiDiariasFuturasSuficientes = true;
                }
                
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
            quartosEscolhidos : this.quartosescolhidos,
            checkinFormatado : this.dtCheckInFormatada,
            checkoutFormatado : this.dtCheckOutFormatada,
            qtdAdulto : this.hospedesAdultos,
            qtdCrianca : this.hospedesCriancas,
            qtdQuartos : this.quantidadeQuartos,
            horarioEntrada : this.horarioCheckInFormatado,
            horarioSaida : this.horarioCheckOutFormatado,
            assinaturasAtivas : this.assinaturasAtivasDTO,
            qtdDiarias : this.totalDiariasSelecionadas,
            qtdAssinaturas : this.totalAssinaturasSelecionadas,
            qtdParcelasComplemento : this.quantidadeParcelasComplemento,
            valorTotalComplemento : this.valorTotalComplemento,
            dtProximoVencimento : this.assinaturasAtivasDTO.dtProximoVencimento
        };
        this.dispatchEvent(new CustomEvent("exibirinformarhospedesreserva", { detail: objetoParam }));
    }

    parcelamentoChange(event) {
        this.quantidadeParcelasComplemento = event.detail.parcelas;
        this.valorTotalComplemento = event.detail.valorTotalComplemento;

        if (this.quantidadeParcelasComplemento == 0) {
            this.valorComplementoMenorQueTarget = true;
            this.valorSuficienteReserva = true;
            this.desabilitarTodosBotoesSomarDiarias();
        }
    }
}