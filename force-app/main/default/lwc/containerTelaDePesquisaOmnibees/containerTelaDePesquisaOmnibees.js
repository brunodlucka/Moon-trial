import { LightningElement, api, track } from 'lwc';

const TELA_INICIAL = 'TELA_INICIAL';
const TELA_LISTAGEM_DE_HOTEIS = 'TELA_LISTAGEM_DE_HOTEIS';
const TELA_DETALHES_DO_HOTEL = 'TELA_DETALHES_DO_HOTEL';
const TELA_RESGATE_DIARIAS =  'TELA_RESGATE_DIARIAS';
const TELA_INFORMAR_HOSPEDES = 'TELA_INFORMAR_HOSPEDES';

const CRUMB_MARCAR_RESERVA_LABEL = 'Marcar reserva';
const CRUMB_MARCAR_RESERVA_NAME = 'MARCAR_RESERVA';
const CRUMB_SELECAO_QUARTOS_LABEL = 'Seleção de quartos';
const CRUMB_SELECAO_QUARTOS_NAME = 'SELECIONAR_QUARTOS';
const CRUMB_CONFIRMAR_RESERVA_LABEL = 'Confirmar reserva';
const CRUMB_CONFIRMAR_RESERVA_NAME = 'CONFIRMAR_RESERVA';
const CRUMB_LISTAGEM_HOTEIS_LABEL = 'Lista de hotéis';
const CRUMB_LISTAGEM_HOTEIS_NAME = 'LISTAGEM_HOTEL';
const CRUMB_SELECAO_DIARIAS_LABEL = 'Seleção de diárias';
const CRUMB_SELECAO_DIARIAS_NAME = 'SELECAO_DIARIAS';

export default class ContainerTelaDePesquisaOmnibees extends LightningElement {
    tela = null;
    hoteis = [];
    hospedes = [];
    hotel = {};
    informacoesAdicionaisDoHotel = {};
    datacheckin;
    datacheckout;
    minDataDeCheckIn;
    maxDataDeCheckIn;
    minDataDeCheckOut;
    maxDataDeCheckOut;
    destino;
    pontosTotaisQuartosSelecionados;
    quartosEscolhidos;

    grupoDeFiltrosSelecionados = {};

    /*Campos da busca de hoteis/cidades */
    camposParaPreenchimentoAutomaticoPesquisa;

    informacoesDePaginacao;
    numeroDaPagina;
    // ação pode ser 'scroll', para buscar páginas seguintes na pesquisa de hotéis ou 'iniciar', para realizar uma nova busca a partir da primeira pagina
    acao;
    amenidadesDosHoteis;
    amenidadesDosQuartos;

    informacoesResgateDiarias = {};

    @api
    recordId;

    // lista de breadCrumbs (objetos)
    @track crumbNavigation = [];

    connectedCallback() {
        this.definirTela(TELA_INICIAL);
        this.breadCrumbHome();
        this.camposParaPreenchimentoAutomaticoPesquisa = new CamposParaPreenchimentoAutomaticoPesquisa(null);
        this.grupoDeFiltrosSelecionados.hoteis = [];
    }

    breadCrumbHome(){
        this.adicionarCrumbNavigation(CRUMB_MARCAR_RESERVA_LABEL, CRUMB_MARCAR_RESERVA_NAME);
    }

    adicionarCrumbNavigation(label, name){
        this.crumbNavigation.push({label:label, name:name, index:this.crumbNavigation.length});
    }

    adicionarCrumb(){
        if(this.crumbNavigation.length === 2){
            this.adicionarCrumbNavigation(CRUMB_SELECAO_QUARTOS_LABEL ,CRUMB_SELECAO_QUARTOS_NAME);
        } else if(this.crumbNavigation.length === 3){
            this.adicionarCrumbNavigation(CRUMB_SELECAO_DIARIAS_LABEL, CRUMB_SELECAO_DIARIAS_NAME);
        } else if(this.crumbNavigation.length === 4) {
            this.adicionarCrumbNavigation(CRUMB_CONFIRMAR_RESERVA_LABEL, CRUMB_CONFIRMAR_RESERVA_NAME);
        }
    }

    mostrarCrumbSelecionado(event){
        const name = event.currentTarget.name;
        event.preventDefault();

        let crumbEncontrado = this.crumbNavigation.find(crumb => crumb.name == name);
        this.crumbNavigation = [...this.crumbNavigation.filter(crumb => crumb.index <= crumbEncontrado.index)];
    }

    handleCrumbNavigationClicado(event){
        const name = event.target.name;
        event.preventDefault();

        this.mostrarCrumbSelecionado(event);
        this.navegarPara(name);
    }

    navegarPara(crumbSelecionado) {
        if(crumbSelecionado === CRUMB_MARCAR_RESERVA_NAME){
            this.definirTela(TELA_INICIAL);
            this.limparGrupoDeFiltros();
            this.removeCrumb(this.crumbNavigation.findIndex(crumb => crumb.name === CRUMB_LISTAGEM_HOTEIS_NAME));
        }
        if(crumbSelecionado === CRUMB_LISTAGEM_HOTEIS_NAME){
            this.hoteis = this.grupoDeFiltrosSelecionados.hoteis;
            this.definirTela(TELA_LISTAGEM_DE_HOTEIS);
        }
        if(crumbSelecionado === CRUMB_SELECAO_QUARTOS_NAME){
            this.definirTela(TELA_DETALHES_DO_HOTEL);
        }
        if(crumbSelecionado === CRUMB_SELECAO_DIARIAS_NAME){
            this.definirTela(TELA_RESGATE_DIARIAS);
        }
        if(crumbSelecionado === CRUMB_CONFIRMAR_RESERVA_NAME){
            this.definirTela(TELA_INFORMAR_HOSPEDES);
        }
    }

    atualizaCrumb(){
        let tamanhoAtualdoCrumb = this.crumbNavigation.length;
        if(tamanhoAtualdoCrumb > 1){
            this.removeCrumb(this.crumbNavigation.findIndex(crumb => crumb.name === CRUMB_SELECAO_QUARTOS_NAME));
            
        } else {
            this.adicionarCrumbNavigation(CRUMB_LISTAGEM_HOTEIS_LABEL,CRUMB_LISTAGEM_HOTEIS_NAME);
        }
    }

    removeCrumb(indiceInicial) {
        if(indiceInicial != -1){
            this.crumbNavigation.splice(indiceInicial);
        }
    }

    limparGrupoDeFiltros() {
        this.grupoDeFiltrosSelecionados.hoteis = [];
        this.grupoDeFiltrosSelecionados.categoriasSelecionadas = null;
        this.grupoDeFiltrosSelecionados.amenidadesHotelSelecionadas = null;
        this.grupoDeFiltrosSelecionados.amenidadesQuartoSelecionadas = null;
        this.grupoDeFiltrosSelecionados.regimesDeAlimentacaoSelecionados = null;
    }

    get exibirTelaInicial() {
        return this.tela === TELA_INICIAL;
    }

    get exibirTelaDeListagemDeHoteis() {
        return this.tela === TELA_LISTAGEM_DE_HOTEIS;
    }

    get exibirTelaDeDetalhesDoHotel() {
        return this.tela === TELA_DETALHES_DO_HOTEL;
    }

    get exibirTelaDeResgateDiarias(){
        return this.tela === TELA_RESGATE_DIARIAS;
    }

    get exibirTelaInformarHospedes() {
        return this.tela === TELA_INFORMAR_HOSPEDES;
    }

    hoteisForamEncontrados(event) {
        try {
            // Barra o evento disparado no formulário de pesquisa
            // de se propagar para fora do container LWC
            event.stopPropagation();

            const detalhesDoEvento = event.detail;

            this.definirCheckin(detalhesDoEvento.dataDeCheckIn);
            this.definirCheckout(detalhesDoEvento.dataDeCheckOut);
            this.definirLimiteMinCheckin(detalhesDoEvento.minDataDeCheckIn);
            this.definirLimiteMaxCheckin(detalhesDoEvento.maxDataDeCheckIn);
            this.definirLimiteMinCheckout(detalhesDoEvento.minDataDeCheckOut);
            this.definirLimiteMaxCheckout(detalhesDoEvento.maxDataDeCheckOut);
            this.definirDestino(detalhesDoEvento.destino);

            this.definirHospedes(detalhesDoEvento.quartos);
            this.definirHoteis(detalhesDoEvento.hoteis);

            this.definirInformacoesDePaginacao(detalhesDoEvento.informacoesDePaginacao);
            this.definirNumeroDaPaginaAtual(detalhesDoEvento.numeroDaPagina);

            this.definirAcao(detalhesDoEvento.acao);
            this.definirAmenidadesDosHoteis(detalhesDoEvento.amenidadesDosHoteis);
            this.definirAmenidadesDosQuartos(detalhesDoEvento.amenidadesDosQuartos);
            this.definirCategoriasSelecionadas(detalhesDoEvento.categoriasSelecionadas);
            this.definirAmenidadesDosHoteisSelecionadas(detalhesDoEvento.amenidadesHotelSelecionadas);
            this.definirAmenidadesDosQuartosSelecionadas(detalhesDoEvento.amenidadesQuartoSelecionadas);
            this.definirRegimesDeAlimentacaoSelecionados(detalhesDoEvento.regimesDeAlimentacaoSelecionados);

            this.definirTela(TELA_LISTAGEM_DE_HOTEIS);
            this.atualizaCrumb();
        }catch(error){
            console.error(error);
        }
    }

    botaoVerQuartosFoiClicado(event) {
        this.definirHotel(event.detail.hotel);
        this.definirInformacoesAdicionaisDoHotel(event.detail.informacoesAdicionaisDoHotel);
        this.definirTela(TELA_DETALHES_DO_HOTEL);
        this.adicionarCrumb();
    }

    botaoConfirmarQuartosFoiClicado(event){
        this.definirPontosTotaisDosQuartosSelecionados(event.detail.pontosTotaisQuartosSelecionados);
        this.definirquartosEscolhidos(event.detail.quartosEscolhidos);
        this.definirTela(TELA_RESGATE_DIARIAS);
        this.adicionarCrumb();
    }

    botaoInformarHospedesFoiClicado(event){
        this.definirAssinaturasAtivas(event.detail.assinaturasAtivas);
        this.definirQtdDiarias(event.detail.qtdDiarias);
        this.definirQtdAssinaturas(event.detail.qtdAssinaturas);
        this.definirquartosEscolhidos(event.detail.quartosEscolhidos);
        this.definirCheckInFormatado(event.detail.checkinFormatado);
        this.definirCheckOutFormatado(event.detail.checkoutFormatado);
        this.definirQtdAdulto(event.detail.qtdAdulto);
        this.definirQtdCrianca(event.detail.qtdCrianca);
        this.definirQtdQuartos(event.detail.qtdQuartos);
        this.definirHorarioEntrada(event.detail.horarioEntrada);
        this.definirHorarioSaida(event.detail.horarioSaida);
        this.definirTela(TELA_INFORMAR_HOSPEDES);
        this.adicionarCrumb();
    }

    botaoVoltarParaTelaDeResgateDiariasFoiClicado() {
        this.removeCrumb(this.crumbNavigation.findIndex(crumb => crumb.name === CRUMB_CONFIRMAR_RESERVA_NAME));
        this.definirTela(TELA_RESGATE_DIARIAS);
    }

    definirAssinaturasAtivas(assinaturas) {
        this.informacoesResgateDiarias.assinaturasAtivas = assinaturas;
    }

    definirQtdDiarias(qtd) {
        this.informacoesResgateDiarias.qtdDiarias = qtd;
    }

    definirQtdAssinaturas(qtd) {
        this.informacoesResgateDiarias.qtdAssinaturas = qtd;
    }

    definirCheckInFormatado(data) {
        this.informacoesResgateDiarias.checkinFormatado = data;
    }

    definirCheckOutFormatado(data) {
        this.informacoesResgateDiarias.checkoutFormatado = data;
    }

    definirQtdAdulto(qtd) {
        this.informacoesResgateDiarias.qtdAdulto = qtd;
    }

    definirQtdCrianca(qtd) {
        this.informacoesResgateDiarias.qtdCrianca = qtd;
    }

    definirQtdQuartos(qtd) {
        this.informacoesResgateDiarias.qtdQuartos = qtd;
    }

    definirHorarioEntrada(hora) {
        this.informacoesResgateDiarias.horarioEntrada = hora;
    }

    definirHorarioSaida(hora) {
        this.informacoesResgateDiarias.horarioSaida = hora;
    }

    definirPontosTotaisDosQuartosSelecionados(pontosTotaisQuartosSelecionados){
        this.pontosTotaisQuartosSelecionados = pontosTotaisQuartosSelecionados;
    }
    
    definirquartosEscolhidos(quartosEscolhidos) {
        this.quartosEscolhidos = quartosEscolhidos;
    }

    definirCheckin(data) {
        this.datacheckin = data;
        this.camposParaPreenchimentoAutomaticoPesquisa.dataDeEntrada = data;
    }

    definirLimiteMinCheckin(data) {
        this.minDataDeCheckIn = data;
        this.camposParaPreenchimentoAutomaticoPesquisa.limiteDeCheckInMinAutomaticamente = data;
    }

    definirLimiteMaxCheckin(data) {
        this.maxDataDeCheckIn = data;
        this.camposParaPreenchimentoAutomaticoPesquisa.limiteDeCheckInMaxAutomaticamente = data;
    }

    definirLimiteMinCheckout(data) {
        this.minDataDeCheckOut = data;
        this.camposParaPreenchimentoAutomaticoPesquisa.limiteDeCheckOutMinAutomaticamente = data;
    }

    definirLimiteMaxCheckout(data) {
        this.maxDataDeCheckOut = data;
        this.camposParaPreenchimentoAutomaticoPesquisa.limiteDeCheckOutMaxAutomaticamente = data;
    }

    definirCheckout(data) {
        this.datacheckout = data;
        this.camposParaPreenchimentoAutomaticoPesquisa.dataDeSaida = data;
    }

    definirDestino(destino) {
        this.destino = destino;
        this.camposParaPreenchimentoAutomaticoPesquisa.destino = destino;
    }

    definirHospedes(hospedes) {
        this.hospedes = hospedes;
        this.camposParaPreenchimentoAutomaticoPesquisa.hospedes = hospedes;
    }

    definirHotel(hotel) {
        this.hotel = hotel;
    }

    definirHoteis(hoteis) {
        this.hoteis = hoteis;

        if(this.grupoDeFiltrosSelecionados.hoteis.length == 0) {
            this.grupoDeFiltrosSelecionados.hoteis = hoteis;
        }
    }

    hoteisemexibicaoListener(event) {
        this.grupoDeFiltrosSelecionados.hoteis = event.detail;
    }

    definirInformacoesAdicionaisDoHotel(informacoesAdicionaisDoHotel) {
        this.informacoesAdicionaisDoHotel = informacoesAdicionaisDoHotel;
    }

    definirInformacoesDePaginacao(informacoesDePaginacao) {
        this.informacoesDePaginacao = informacoesDePaginacao;
    }

    definirNumeroDaPaginaAtual(numeroDaPagina) {
        this.numeroDaPagina = numeroDaPagina;
    }

    definirAcao(acao) {
        this.acao = acao;
    }

    definirAmenidadesDosHoteis(amenidadesDosHoteis) {
        this.amenidadesDosHoteis = amenidadesDosHoteis;
    }

    definirAmenidadesDosQuartos(amenidadesDosQuartos) {
        this.amenidadesDosQuartos = amenidadesDosQuartos;
    }

    definirCategoriasSelecionadas(categoriasSelecionadas){
        this.grupoDeFiltrosSelecionados.categoriasSelecionadas = categoriasSelecionadas
    }


    definirAmenidadesDosHoteisSelecionadas(amenidadesHotelSelecionadas){
        this.grupoDeFiltrosSelecionados.amenidadesHotelSelecionadas = amenidadesHotelSelecionadas
    }

    definirAmenidadesDosQuartosSelecionadas(amenidadesQuartoSelecionadas) {
        this.grupoDeFiltrosSelecionados.amenidadesQuartoSelecionadas = amenidadesQuartoSelecionadas
    }

    definirRegimesDeAlimentacaoSelecionados(regimesDeAlimentacaoSelecionados){
        this.grupoDeFiltrosSelecionados.regimesDeAlimentacaoSelecionados = regimesDeAlimentacaoSelecionados
    }

    definirTela(tela) {
        this.tela = tela;
    }
}

class CamposParaPreenchimentoAutomaticoPesquisa {
    constructor(hotelPreenchidoAutomaticamente, dataDeCheckInAutomaticamente, dataDeCheckOutAutomaticamente, hospedesAutomaticamente,
        limiteDeCheckInMinAutomaticamente, limiteDeCheckInMaxAutomaticamente, limiteDeCheckOutMinAutomaticamente, limiteDeCheckOutMaxAutomaticamente){
        this.hotelPreenchidoAutomaticamente = hotelPreenchidoAutomaticamente;
        this.dataDeCheckInAutomaticamente = dataDeCheckInAutomaticamente;
        this.dataDeCheckOutAutomaticamente = dataDeCheckOutAutomaticamente;
        this.hospedesAutomaticamente = hospedesAutomaticamente;
        this.limiteDeCheckInMinAutomaticamente = limiteDeCheckInMinAutomaticamente;
        this.limiteDeCheckInMaxAutomaticamente = limiteDeCheckInMaxAutomaticamente;
        this.limiteDeCheckOutMinAutomaticamente = limiteDeCheckOutMinAutomaticamente;
        this.limiteDeCheckOutMaxAutomaticamente= limiteDeCheckOutMaxAutomaticamente;
    }

    set destino(destino) {
        this.hotelPreenchidoAutomaticamente = destino;
    }

    set dataDeEntrada(dataDeEntrada) {
        this.dataDeCheckInAutomaticamente = dataDeEntrada;
    }

    set limiteMinCheckin(data) {
        this.limiteDeCheckInMinAutomaticamente = data;
    }

    set limiteMaxCheckin(data) {
        this.limiteDeCheckInMaxAutomaticamente = data;
    }

    set limiteMinCheckout(data) {
        this.limiteDeCheckOutMinAutomaticamente = data;
    }

    set limiteMaxCheckout(data) {
        this.limiteDeCheckOutMaxAutomaticamente = data;
    }

    set dataDeSaida(dataDeSaida) {
        this.dataDeCheckOutAutomaticamente = dataDeSaida;
    }

    set hospedes(hospedes) {
        
        let hospedesAux = [];

        if(!hospedes) {
            this.hospedesAutomaticamente = hospedesAux;
            return;
        }

        hospedes.forEach((reserva, index) => {
            let reservaAux = {
                adulto: reserva.adultos,
                adultos: reserva.adultos,
                number: index + 1,
                crianca: reserva.criancas.length,
                criancas: []
            };
            
            reserva.criancas.forEach((crianca, index) => {
                let criancaAux = {};
                criancaAux.numero = crianca.numero;
                criancaAux.idade = crianca.idade;
                reservaAux.criancas.push(criancaAux);
            });

            hospedesAux.push(reservaAux);
        });

        this.hospedesAutomaticamente = hospedesAux;
    }

}