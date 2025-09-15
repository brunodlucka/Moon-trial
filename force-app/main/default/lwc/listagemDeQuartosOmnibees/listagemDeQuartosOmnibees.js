import { LightningElement, api, track } from 'lwc';
import { toastErro, toastAviso } from 'c/showToast';
import consultaCarencia from '@salesforce/apex/VerificaCarenciaConfirmaQuartoController.emCarencia';
import obterInformativos from '@salesforce/apex/InformativosDaHotelariaUseCase.obterInformativosParaExibir';
import { loadStyle } from 'lightning/platformResourceLoader';
import lightningCalendarCss from '@salesforce/resourceUrl/LightningCalendarOmnibeesOverride';
import msgAguardeCarregarSpinner from '@salesforce/label/c.msgAguardeCarregarSpinner';
const MESSAGE_CARENCIA = 'Cliente em período de carência. Para liberar a marcação será necessário antecipar parcelas futuras';
const MESSAGE_ERRO = 'Erro, entre em contato com o Administrador do Sistema.';

import iconeCamaVerde from '@salesforce/resourceUrl/IconeCamaVerde';
import iconeCamaLaranja from '@salesforce/resourceUrl/IconeCamaLaranja';
import iconeRegimeAlimentacao from '@salesforce/resourceUrl/IconeRegimeAlimentacao';

export default class ListagemDeQuartosOmnibees extends LightningElement {

    iconeAlimentacao = iconeRegimeAlimentacao;

    @api camposParaPreenchimentoAutomaticoPesquisa;

    get paginaAbertaPeloSite() {
        return this.camposParaPreenchimentoAutomaticoPesquisa && this.camposParaPreenchimentoAutomaticoPesquisa.site;
    }

    mensagemDeDestinoObrigatorio = 'Por favor, selecione um quarto.';
    mensagemDeErroAoCarregarHoteis = 'Desculpe, ocorreu um erro.';
    @api idDoCaso;
    @api hotel = {};
    @api informacoesadicionaisdohotel = {};
    @api hospedes = [];
    @api checkout;
    @api checkin;
    @api mostrarDetalhesDoHotelOmnibees = false;
    @api imagemquartos = [];
    @track quartosDisponiveis = [];
    @track quartosEscolhidos = [];
    @track informativos = [];
    label = {
        msgAguardeCarregarSpinner
    };
    roomIds = [];
    quartoteste = [];
    capacidadeHospedes = [];
    quantidadeQuarto;
    roomId;
    ratePlanId;
    verMaisComodidades = false;
    labelShowMore = 'Show More'
    modo = 2;
    clienteComunidade;
    
    exibirTelaResgateDiariasEvent() {
        let valorTotalReserva = 0;

        this.quartosEscolhidos.forEach(quarto => {
            quarto.tarifas.forEach(tarifa => {
                valorTotalReserva += tarifa.TotalAfterTax;
            });
        });

        let objetoParam = JSON.stringify({
            quartosEscolhidos : this.quartosEscolhidos,
            spinner : true,
            valorTotalReserva
        });

        this.dispatchEvent(new CustomEvent("exibirtelaresgatediarias", { detail: objetoParam }));
    }
    
    get options() {
        const opcoes = [];
        for (let quarto = 0; quarto < 1; quarto++) {
            let rotulo;
            if (quarto == 0) {
                rotulo = '0';
            } else {
                rotulo = '';
            }
            opcoes.push({
                label: rotulo,
                value: quarto.toString(),
            });
        }
        return opcoes;
    }

    get quartosEnriquecidos() {
        let arrayQuartos = this.quartosDisponiveis.map((quarto) => {
            let roomRates = [];
            let iconeCama;
            let textoQuartos;
            let styleTextoQuartos;

            if (quarto.NumberOfUnits == 1) {
                iconeCama = iconeCamaLaranja;
                textoQuartos = 'Último quarto disponível';
                styleTextoQuartos = 'color: #D97616';
            } else if (quarto.NumberOfUnits > 1 && quarto.NumberOfUnits <= 5) {
                iconeCama = iconeCamaVerde;
                textoQuartos = `Últimos ${quarto.NumberOfUnits} quartos disponíveis`;
                styleTextoQuartos = 'color: #007048';
            } else if (quarto.NumberOfUnits >= 6 && quarto.NumberOfUnits <= 30) {
                iconeCama = iconeCamaVerde;
                textoQuartos = `${quarto.NumberOfUnits} quartos disponíveis`;
                styleTextoQuartos = 'color: #007048';
            } else  {
                iconeCama = iconeCamaVerde;
                textoQuartos = 'Muitos quartos disponíveis';
                styleTextoQuartos = 'color: #007048';
            }

            roomRates = quarto.roomRates.map((tarifa) => {
                let iconePolitica;
                let styleIconePolitica;
                let styleTextoPolitica;
                let descricaoPolitica;

                const politica = tarifa.ratePlan.CancelPenalties[0];

                if (politica.naoReembolsavel) {
                    iconePolitica = '/_slds/icons/utility-sprite/svg/symbols.svg#dislike';
                    styleIconePolitica = 'slds-icon_container null slds-icon__svg--default icone-dislike';
                    styleTextoPolitica = 'color: #DB0202';
                } else {
                    iconePolitica = '/_slds/icons/utility-sprite/svg/symbols.svg#like';
                    styleIconePolitica = 'slds-icon_container null slds-icon__svg--default icone-like';
                    styleTextoPolitica = 'color: #007048';
                }

                descricaoPolitica = politica.descricao;

                return {
                    ...tarifa,
                    descricaoPolitica,
                    iconePolitica,
                    styleIconePolitica,
                    styleTextoPolitica
                }
            })

            return {
                ...quarto,
                roomRates,
                iconeCama,
                textoQuartos,
                styleTextoQuartos
            }
        });

        return arrayQuartos;
    }

    connectedCallback() {
        try {
            this.validarSeClienteEstaNaComunidade();
            this.quartoRelacionado();
            this.obterListaDivididaDeComodidades();
            this.obterListaOcupacaoMaxima();
            this.quartoTemTarifa();
            this.obterInformativos();
        } catch (erro) {
            console.error(erro);
            console.error(JSON.stringify(erro));
            toastErro("Erro innesperado", this, erro);
        }
    }
    renderedCallback() {
        this.definirBordaEntreColunas();

        Promise.all([
            loadStyle(this, lightningCalendarCss)
        ])
    }
    quartoTemTarifa() {
        this.quartosDisponiveis.forEach(quarto => {
            if(quarto.roomRates.length == 0) {
                quarto.possuiTarifa = false;
            }else{
                quarto.possuiTarifa = true;
            }
        })
    }
    validarSeClienteEstaNaComunidade() {
        this.clienteComunidade = !this.idDoCaso;
    }
    quartoRelacionado() {
        for (const quarto of this.hotel.quartos) {
            for (const quartos of this.informacoesadicionaisdohotel.quartos) {
                if (quarto.RoomID == quartos.idQuarto) {
                    this.quartoteste = {
                        ...quarto,
                        ...quartos
                    };
                    this.quartosDisponiveis.push(this.quartoteste);
                }
            }
        }
    }
    obterInformativos() {
        let hotelCode = this.hotel.hotelCode.toString();
                obterInformativos({ hotelCode: hotelCode }
                ).then((result) => {
                    this.informativos = result;
            }).catch((error) => {
                toastErro(error.body.message, this, error);
            })
    }
    obterListaOcupacaoMaxima() {
        this.quartosDisponiveis.forEach(quarto => {
            quarto.ocupacaoMaxima = [];
            for (let i = 0; i < quarto.maxOccupancy; i++) {
                quarto.ocupacaoMaxima.push(i);
            }
        });
    }
    obterQuantidadeIconesAdultos() {//roomRates
        this.quartosDisponiveis.forEach(quarto => {
            quarto.roomRates.forEach(tarifa=>{
                tarifa.iconeAdultos = [];
                for (let i = 0; i < tarifa.Adults; i++) {
                    tarifa.iconeAdultos.push(i);
                }
            })
        });
    }
    obterQuantidadeIconesCriancas() {
        this.quartosDisponiveis.forEach(quarto => {
            quarto.ocupacaoMaxima = [];
            for (let i = 0; i < quarto.maxOccupancy; i++) {
                quarto.ocupacaoMaxima.push(i);
            }
        });
    }
    obterListaDivididaDeComodidades() {
        this.quartosDisponiveis.forEach(quarto => {
            quarto.comodidadesInicial = quarto.roomAmenities.slice(0, 3);
            quarto.comodidadesVerMais = quarto.roomAmenities.slice(3, quarto.roomAmenities.length - 1);
            quarto.verMais = false;
            quarto.labelVerMais = 'MOSTRAR MAIS';

            let iconeCama;
            let textoQuartos;
            let styleTextoQuartos;

            if (quarto.NumberOfUnits == 1) {
                quarto.iconeCama = iconeCamaLaranja;
                quarto.textoQuartos = 'Último quarto disponível';
                quarto.styleTextoQuartos = 'color: #D97616';
            } else if (quarto.NumberOfUnits > 1 && quarto.NumberOfUnits <= 5) {
                quarto.iconeCama = iconeCamaVerde;
                quarto.textoQuartos = `Últimos ${quarto.NumberOfUnits} quartos disponíveis`;
                quarto.styleTextoQuartos = 'color: #007048';
            } else if (quarto.NumberOfUnits >= 6 && quarto.NumberOfUnits <= 30) {
                quarto.iconeCama = iconeCamaVerde;
                quarto.textoQuartos = `${quarto.NumberOfUnits} quartos disponíveis`;
                quarto.styleTextoQuartos = 'color: #007048';
            } else  {
                quarto.iconeCama = iconeCamaVerde;
                quarto.textoQuartos = 'Muitos quartos disponíveis';
                quarto.styleTextoQuartos = 'color: #007048';
            }
        });
    }
    convertDateIsoToOnlyDate(dataIso) {
        const dateFormated = dataIso.toISOString().split('T')[0];
        return dateFormated;
    }
    botaoConfirmarQuartosClick() {
        if (this.validarFormulario()) {
                const dataCheckin = this.convertDateIsoToOnlyDate(this.checkin);
                consultaCarencia({
                    entrada: {
                        idDoCaso: this.idDoCaso,
                        quantidadeDeQuartos: this.quantidadeDeQuartos(),
                        hospedesDosQuartos: this.hospedes,
                        dataDeCheckIn: dataCheckin,
                        quartosSelecionados: this.quartosEscolhidos,
                    }
                }
                ).then((response) => {
                    if(response.status == 'ERRO'){
                        if(!response.msgErro || 0 === response.msgErro.length)
                        {
                            toastErro(MESSAGE_ERRO, this)
                        }else
                        {
                            toastErro(response.msgErro, this)
                        }
                        return;
                    }
                if(response.emCarencia){
                    toastErro(MESSAGE_CARENCIA, this);
                } else {
                    this.exibirTelaResgateDiariasEvent();
                    this.mostrarDetalhesDoHotelOmnibees = true;
                }
            }).catch((error) => {
                toastErro(error.body.message, this, error);
            })
        }
    }
    quantidadeDeQuartos(){
        let quantidadeDeQuartos = 0;
        this.quartosEscolhidos.forEach(quarto => {
            quarto.tarifas.forEach(tarifa => { 
            quantidadeDeQuartos += parseInt(tarifa.quantidade);
            })
        })
        return quantidadeDeQuartos;
    }
    lancarEventoDemarcarReserva(quartos) {
        this.dispatchEvent(new CustomEvent('marcarReservas', {
            bubbles: true,
            composed: true,
            detail: {
                quartos,
            },
        }));
    }
    validarFormulario() {
        if (this.quartosEscolhidos.length === 0) {
            this.exibirMensagemDeDestinoObrigatorio();
            return false;
        }
        return true;
    }
    exibirMensagemDeDestinoObrigatorio() {
        toastAviso(this.mensagemDeDestinoObrigatorio, this);
    }
    exibirMensagemDeErro() {
        toastErro(this.mensagemDeErro, this);
    }
    verTodasComodidadesTelaListagemHoteis(event) {
        const roomId = event.target.dataset.recordRoomid;
        for (const quarto of this.quartosDisponiveis) {
            if (quarto.RoomID == roomId && quarto.verMais == true) {
                quarto.verMais = false;
                quarto.labelVerMais = 'MOSTRAR MAIS';
            }
            else if (quarto.RoomID == roomId && quarto.verMais == false) {
                quarto.verMais = true;
                quarto.labelVerMais = 'MOSTRAR MENOS';
            }
        }
    }
    verTodasComodidadesTelaResgate(event) {
        const roomId = event.target.dataset.recordRoomid;
        for (const quarto of this.quartosEscolhidos) {
            if (quarto.roomId == roomId && quarto.verMais == true) {
                quarto.verMais = false;
                quarto.labelVerMais = 'MOSTRAR MAIS';
            }
            else if (quarto.roomId == roomId && quarto.verMais == false) {
                quarto.verMais = true;
                quarto.labelVerMais = 'MOSTRAR MENOS';
            }
        }
    }
    excluirPlanoDoQuarto(quartoEscolhido, indiceQuarto, idTarifa, rph) {
        const indexRate = quartoEscolhido.tarifas.findIndex(tarifa => {
            return tarifa.ratePlanId == idTarifa && tarifa.Rph == rph;
        });
        quartoEscolhido.tarifas.splice(indexRate,1);
        this.quartosEscolhidos.splice(indiceQuarto, 1, quartoEscolhido);
        if(quartoEscolhido.tarifas.length == 0) {
            this.excluirQuartosDaSelecao(indiceQuarto);
        }
    }
    excluirQuartosDaSelecao(indiceQuarto) {
        this.quartosEscolhidos.splice(indiceQuarto, 1);
    }
    planoNaoAdicionadoNoQuarto(indicePlano) { return indicePlano == -1;}
    novoQuarto(RoomName, Description, comodidadesInicial, comodidadesVerMais, verMais, labelVerMais, roomId, MaxOccupancy, ocupacaoMaxima, possuiTarifa, tarifas, imagens) {
        let quarto = {
            "RoomName" : RoomName,
            "Description" : Description,
            "comodidadesInicial" : comodidadesInicial,
            "comodidadesVerMais" : comodidadesVerMais,
            "verMais" : verMais,
            "labelVerMais" : labelVerMais,
            "roomId" : roomId,
            "MaxOccupancy" : MaxOccupancy,
            "ocupacaoMaxima" : ocupacaoMaxima,
            "possuiTarifa" : possuiTarifa,
            "tarifas" : tarifas,
            "imagens" : imagens
        }
        return quarto;
    }
    novaTarifa(quantidade, classificacao, politicas, regimeAlimentacao, extrasIncluidos, pontuacao, ratePlanId, TotalAfterTax, adults, childs, amountIncludingMarkup, amountIsPackage, temCrianca, listaDeAdultos, listaDeCriancas, rph) {
        let tarifa = {
            "quantidade" : quantidade,
            "classificacao" : classificacao,
            "politicas" : politicas,
            "regimeAlimentacao" : regimeAlimentacao,
            "extrasIncluidos" : extrasIncluidos,
            "pontuacao" : pontuacao,
            "ratePlanId" : ratePlanId,
            "TotalAfterTax" : TotalAfterTax,
            "Adultos" : adults,
            "Criancas" : childs,
            "AmountIncludingMarkup" : amountIncludingMarkup,
            "AmountIsPackage" : amountIsPackage,
            "temCrianca" : temCrianca,
            "listaDeAdultos" : listaDeAdultos,
            "listaDeCriancas" : listaDeCriancas,
            "Rph" : rph,
        }
        return tarifa;
    }
    adicionarPlanoNoQuarto(quartoEscolhido, indiceQuarto, idQuarto, idTarifa, quantidadeQuartosEscolhidoNaTela, pontuacao, amountIncludingMarkup,
        amountIsPackage, childs, adults, rph) {
        let quartoOriginal = this.buscarQuarto(idQuarto);
        let tarifaOriginal = this.buscarTarifa(quartoOriginal, idTarifa, amountIncludingMarkup,
            amountIsPackage, childs, adults, rph);
        let tarifa = this.novaTarifa(
            quantidadeQuartosEscolhidoNaTela, 
            tarifaOriginal.classificacao,
            tarifaOriginal.ratePlan.CancelPenalties,
            tarifaOriginal.ratePlan.regimeAlimentacao,
            tarifaOriginal.ratePlan.extrasIncluidos,
            pontuacao,
            idTarifa, 
            tarifaOriginal.TotalAfterTax,
            tarifaOriginal.Adults,
            tarifaOriginal.Childs,
            tarifaOriginal.amountIncludingMarkup,
            tarifaOriginal.amountIsPackage,
            tarifaOriginal.temCrianca,
            tarifaOriginal.listaDeAdultos,
            tarifaOriginal.listaDeCriancas,
            tarifaOriginal.RoomStayCandidateRPH);
        quartoEscolhido.tarifas.push(tarifa);//adiciona plano
        this.quartosEscolhidos.splice(indiceQuarto, 1, quartoEscolhido);//atualiza quarto na lista de quartos
    }
    alterarPlanoNoQuarto(quartoEscolhido, idTarifa, quantidadeQuartosEscolhidoNaTela, indicePlano, indiceQuarto) {
         let tarifaAlterada = this.buscarPlanoDoQuartoEscolhido(quartoEscolhido, idTarifa);
         tarifaAlterada.quantidade = quantidadeQuartosEscolhidoNaTela;
         quartoEscolhido.tarifas.splice(indicePlano, 1, tarifaAlterada);
         this.quartosEscolhidos.splice(indiceQuarto, 1, quartoEscolhido);
    }
    adicionarQuartoComPlano(idQuarto, idTarifa, quantidadeQuartosEscolhidoNaTela, pontuacao, amountIncludingMarkup,
        amountIsPackage, childs, adults, rph) {
        let quartoSelecionado = this.buscarQuarto(idQuarto);
        let tarifaSelecionada = this.buscarTarifa(quartoSelecionado, idTarifa, amountIncludingMarkup,
            amountIsPackage, childs, adults, rph);
        let tarifa = this.novaTarifa(
            quantidadeQuartosEscolhidoNaTela, 
            tarifaSelecionada.classificacao,
            tarifaSelecionada.ratePlan.CancelPenalties,
            tarifaSelecionada.ratePlan.regimeAlimentacao,
            tarifaSelecionada.ratePlan.extrasIncluidos,
            pontuacao,
            idTarifa, 
            tarifaSelecionada.TotalAfterTax,
            tarifaSelecionada.Adults,
            tarifaSelecionada.Childs,
            tarifaSelecionada.amountIncludingMarkup,
            tarifaSelecionada.amountIsPackage,
            tarifaSelecionada.temCrianca,
            tarifaSelecionada.listaDeAdultos,
            tarifaSelecionada.listaDeCriancas,
            tarifaSelecionada.RoomStayCandidateRPH);
            let quarto = this.novoQuarto(
                quartoSelecionado.RoomName,
                quartoSelecionado.Description,
                quartoSelecionado.comodidadesInicial,
                quartoSelecionado.comodidadesVerMais,
                quartoSelecionado.verMais,
                quartoSelecionado.labelVerMais,
                idQuarto,
                quartoSelecionado.MaxOccupancy,
                quartoSelecionado.ocupacaoMaxima,
                quartoSelecionado.possuiTarifa,
                [tarifa],
                quartoSelecionado.urlImagens
                );
        this.quartosEscolhidos.push(quarto);
    }

    quartoSelecionadoHandler(event) {
        const idQuarto = event.target.dataset.recordRoomid;
        const idTarifa = event.target.dataset.recordRateplanid;
        const quantidadeQuartosEscolhidoNaTela = event.target.value;
        const checkbox =  event.target.checked;
        const pontuacao = event.target.dataset.recordPontuacao;
        const amountIncludingMarkup = event.target.dataset.recordAmountincludingmarkup;
        const amountIsPackage = event.target.dataset.recordAmountispackage;
        const childs = event.target.dataset.recordChilds;
        const adults = event.target.dataset.recordAdults;
        const rph = event.target.dataset.recordRph;
        const indiceQuarto = this.quartosEscolhidos.findIndex(quartoEscolhido => {
            return quartoEscolhido.roomId == idQuarto;
        });
        let quartoEscolhido = this.buscarNaListaDeQuartosEscolhidos(idQuarto);
        const toggleList = this.template.querySelectorAll('.selecionar-numero-quartos');
        if(checkbox == false && quartoEscolhido) {
            this.excluirPlanoDoQuarto(quartoEscolhido, indiceQuarto, idTarifa, rph);
            for (const toggleElement of toggleList) {
                if(rph === toggleElement.dataset.recordRph) {
                    toggleElement.style.display = 'block';
                    continue;
                }
            }
            return;
        }

        for (const toggleElement of toggleList) {
            if(rph === toggleElement.dataset.recordRph && toggleElement.checked === false && checkbox == true) {
                toggleElement.style.display = 'none';
                continue;
            }
        }

        if(quartoEscolhido) { //está alterando a quantidade de quartos no plano
            const indicePlano = quartoEscolhido.tarifas.findIndex(tarifa => {
                return tarifa.ratePlanId == idTarifa && tarifa.Adultos == adults && tarifa.Criancas == childs
                && tarifa.AmountIncludingMarkup.toString() === amountIncludingMarkup.toString()
                && tarifa.RoomStayCandidateRPH == rph
                && tarifa.AmountIsPackage.toString() === amountIsPackage.toString();});
            if(this.planoNaoAdicionadoNoQuarto(indicePlano)) {
                this.adicionarPlanoNoQuarto(quartoEscolhido, indiceQuarto, idQuarto, idTarifa, quantidadeQuartosEscolhidoNaTela, pontuacao, amountIncludingMarkup,
                    amountIsPackage, childs, adults, rph);
                return;
            }
            this.alterarPlanoNoQuarto(quartoEscolhido,idTarifa, quantidadeQuartosEscolhidoNaTela, indicePlano, indiceQuarto);
            return;
        }
        this.adicionarQuartoComPlano(idQuarto, idTarifa, quantidadeQuartosEscolhidoNaTela, pontuacao, amountIncludingMarkup,
                                        amountIsPackage, childs, adults, rph);
    }
    buscarNaListaDeQuartosEscolhidos(idQuarto){
        let quartoEncontrado;
        for(let quarto of this.quartosEscolhidos) {
            if(quarto.roomId == idQuarto ) {
                quartoEncontrado = quarto;
                break;
            }
        }
        return quartoEncontrado;
    }
    buscarTarifa(quarto, idTarifa, amountIncludingMarkup, amountIsPackage, childs, adults, rph){
        let tarifaEncontrada;
        for(let tarifa of  quarto.roomRates) {
            if(tarifa.RatePlanID === parseInt(idTarifa) && tarifa.Adults === parseInt(adults)
            && tarifa.Childs === parseInt(childs) && tarifa.amountIncludingMarkup.toString() === amountIncludingMarkup.toString()
            && tarifa.RoomStayCandidateRPH === parseInt(rph)
            && tarifa.amountIsPackage.toString() === amountIsPackage.toString()) {
                tarifaEncontrada = tarifa;
                break;
            }
        }
        return tarifaEncontrada;
    }
    buscarPlanoDoQuartoEscolhido(quarto, idTarifa){
        let tarifaEncontrada;
        for(let tarifa of quarto.tarifas){
            if(tarifa.ratePlanId === idTarifa) { 
                tarifaEncontrada = tarifa;
                break;
            }
        }
        return tarifaEncontrada;
    }
    buscarQuarto(roomId) {
        let quartoEncontrado;
        for(let quarto of this.quartosDisponiveis) {
            if(quarto.RoomID === parseInt(roomId) ) {
                quartoEncontrado = quarto;
                break;
            }
        }
        return quartoEncontrado;
    }

    botaoFacaSuaAssinaturaClick() {
        const novaAbaUrl = 'https://www.viagensmontreal.com/faca-parte';
        window.open(novaAbaUrl, '_blank');        
    }

    definirBordaEntreColunas() {
        this.template.querySelectorAll('.colunaEsquerda').forEach((colunaEsquerda, index) => {
            const colunaDireita = this.template.querySelectorAll('.colunaDireita')[index];

            const alturaColunaEsquerda = colunaEsquerda.clientHeight;
            const alturaColunaDireita = colunaDireita.clientHeight;

            if (alturaColunaEsquerda >= alturaColunaDireita) {
                colunaEsquerda.classList.add('divListaColunaEsquerda');
            } else {
                colunaDireita.classList.add('divListaColunaDireita');
            }
        });
    }
}