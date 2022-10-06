import { LightningElement, api, track } from 'lwc';
import { toastErro, toastAviso } from 'c/showToast';
import consultaCarencia from '@salesforce/apex/VerificaCarenciaConfirmaQuartoController.emCarencia';
import calcularPontuacaoTarifas from '@salesforce/apex/TelaDeResgateDiariasController.calcularPontuacaoTarifas';
import { loadStyle } from 'lightning/platformResourceLoader';
import lightningCalendarCss from '@salesforce/resourceUrl/LightningCalendarOmnibeesOverride';

const MESSAGE_CARENCIA = 'Cliente em período de carência. Para liberar a marcação será necessário antecipar parcelas futuras';
const MESSAGE_ERRO = 'Erro, entre em contato com o Administrador do Sistema.';

export default class ListagemDeQuartosOmnibees extends LightningElement {
    mensagemDeDestinoObrigatorio = 'Por favor, selecione um quarto.';
    mensagemDeErroAoCarregarHoteis = 'Desculpe, ocorreu um erro.';
    @api idDoCaso;
    @api hotel = {};
    @api informacoesadicionaisdohotel = {};
    @api hospedes = [];
    @api checkout;
    @api checkin;
    @api mostrarDetalhesDoHotelOmnibees = false;
    @api pontostotaisquartosselecionados;
    @api imagemquartos = [];
    @track quartosDisponiveis = [];
    @track quartosEscolhidos = [];

    roomIds = [];
    quartoteste = [];
    capacidadeHospedes = [];
    quantidadeQuarto;
    roomId;
    ratePlanId;
    verMaisComodidades = false;
    labelShowMore = 'Show More'
    modo = 1;
    clienteComunidade;

    marcandoReserva = false;


    exibirTelaResgateDiariasEvent() {
        let objetoParam = JSON.stringify({
            totalPontosQuartos : this.pontostotaisquartosselecionados,
            quartosEscolhidos : this.quartosEscolhidos
        });
        this.dispatchEvent(new CustomEvent("exibirtelaresgatediarias", { detail: objetoParam}));
    }

    get options() {
        const opcoes = [];

        for (let quarto = 0; quarto < 11; quarto++) {
            let rotulo;

            if (quarto == 0) {
                rotulo = '0';
            } else {
                rotulo = `${quarto}`;
            }

            opcoes.push({
                label: rotulo,
                value: quarto.toString(),
            });
        }

        return opcoes;
    }

    connectedCallback() {
        try {
            this.validarSeClienteEstaNaComunidade();
            this.quartoRelacionado();
            this.obterListaDivididaDeComodidades();
            this.obterListaOcupacaoMaxima();
            this.quartoTemTarifa();
            // this.informacoesadicionaisdohotel.quartos.forEach(quarto => {
            //     quarto.UrlImg.forEach(imagem => {
            //         this.imagemquartos.push(imagem);
            //     });
            // });
        } catch (erro) {
            toastErro("Erro innesperado", this, erro);
        }
    }

    renderedCallback() {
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

    obterListaOcupacaoMaxima() {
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
        });

    }

    convertDateIsoToOnlyDate(dataIso) {
        const dateFormated = dataIso.toISOString().split('T')[0];
        return dateFormated;
    }

    botaoConfirmarQuartosClick() {
        if (this.validarFormulario()) {
            this.marcandoReserva = true;

                const dataCheckin = this.convertDateIsoToOnlyDate(this.checkin);

                consultaCarencia({
                    entrada: {
                        idDoCaso: this.idDoCaso,
                        quantidadeDeQuartos: this.quantidadeDeQuartos(),
                        hospedesDosQuartos: this.hospedes,
                        dataDeCheckIn: dataCheckin,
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
                    this.calcularPontosTotaisQuartosSelecionados();
                }
            }).catch((error) => {
                toastErro(error.body.message, this, error);
            }).finally(() => {
                this.marcandoReserva = false;
            });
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

    excluirPlanoDoQuarto(quartoEscolhido, indiceQuarto, idTarifa) {
        const indexRate = quartoEscolhido.tarifas.findIndex(tarifa => {
            return tarifa.ratePlanId == idTarifa;
        });
        quartoEscolhido.tarifas.splice(indexRate,1);
        this.quartosEscolhidos.splice(indiceQuarto, 1, quartoEscolhido);
        
        if(quartoEscolhido.tarifas.length == 0) {
            this.excluirQuartosDaSelecao(indiceQuarto);
        }
    }

    excluirQuartosDaSelecao(indiceQuarto) {
        this.quartosEscolhidos.splice(indiceQuarto, 1);
        console.log('excluir quarto : '+JSON.stringify(this.quartosEscolhidos));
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

    novaTarifa(quantidade, classificacao, politicas, regimeAlimentacao, pontuacao, ratePlanId, TotalAfterTax) {
        let tarifa = {
            "quantidade" : quantidade,
            "classificacao" : classificacao,
            "politicas" : politicas,
            "regimeAlimentacao" : regimeAlimentacao,
            "pontuacao" : pontuacao,
            "ratePlanId" : ratePlanId,
            "TotalAfterTax" : TotalAfterTax
        }
        return tarifa;
    }

    adicionarPlanoNoQuarto(quartoEscolhido, indiceQuarto, idQuarto, idTarifa, quantidadeQuartosEscolhidoNaTela, pontuacao ) {
        let quartoOriginal = this.buscarQuarto(idQuarto);
        let tarifaOriginal = this.buscarTarifa(quartoOriginal,idTarifa);
        let tarifa = this.novaTarifa(
            quantidadeQuartosEscolhidoNaTela, 
            tarifaOriginal.classificacao,
            tarifaOriginal.ratePlan.CancelPenalties,
            tarifaOriginal.ratePlan.regimeAlimentacao,
            pontuacao,
            idTarifa, 
            tarifaOriginal.TotalAfterTax);

        quartoEscolhido.tarifas.push(tarifa);//adiciona plano
        this.quartosEscolhidos.splice(indiceQuarto, 1, quartoEscolhido);//atualiza quarto na lista de quartos
    }

    alterarPlanoNoQuarto(quartoEscolhido, idTarifa, quantidadeQuartosEscolhidoNaTela, indicePlano, indiceQuarto) {
         let tarifaAlterada = this.buscarPlanoDoQuartoEscolhido(quartoEscolhido, idTarifa);
         tarifaAlterada.quantidade = quantidadeQuartosEscolhidoNaTela;
         quartoEscolhido.tarifas.splice(indicePlano, 1, tarifaAlterada);
         this.quartosEscolhidos.splice(indiceQuarto, 1, quartoEscolhido);
    }

    adicionarQuartoComPlano(idQuarto, idTarifa, quantidadeQuartosEscolhidoNaTela, pontuacao) {
        let quartoSelecionado = this.buscarQuarto(idQuarto);
        let tarifaSelecionada = this.buscarTarifa(quartoSelecionado, idTarifa);

        console.log('IMAGENS: ' + quartoSelecionado.urlImagens)

        let tarifa = this.novaTarifa(
            quantidadeQuartosEscolhidoNaTela, 
            tarifaSelecionada.classificacao,
            tarifaSelecionada.ratePlan.CancelPenalties,
            tarifaSelecionada.ratePlan.regimeAlimentacao,
            pontuacao,
            idTarifa, 
            tarifaSelecionada.TotalAfterTax);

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
        const pontuacao = event.target.dataset.recordPontuacao;
        const regimeAlimentacao = event.target.dataset.recordAlimentacao;

        const indiceQuarto = this.quartosEscolhidos.findIndex(quartoEscolhido => {
            return quartoEscolhido.roomId == idQuarto;
        });

        let quartoEscolhido = this.buscarNaListaDeQuartosEscolhidos(idQuarto);

        if(quantidadeQuartosEscolhidoNaTela == 0 && quartoEscolhido) { 
            this.excluirPlanoDoQuarto(quartoEscolhido, indiceQuarto, idTarifa);
            console.log('excluir plano : '+JSON.stringify(this.quartosEscolhidos));
            return;
        }

        if(quartoEscolhido) { //está alterando a quantidade de quartos no plano
            const indicePlano = quartoEscolhido.tarifas.findIndex(tarifa => { return tarifa.ratePlanId == idTarifa;});
            
            if(this.planoNaoAdicionadoNoQuarto(indicePlano)) {
                this.adicionarPlanoNoQuarto(quartoEscolhido, indiceQuarto, idQuarto, idTarifa, quantidadeQuartosEscolhidoNaTela, pontuacao);
                console.log('adição de plano : '+JSON.stringify(this.quartosEscolhidos));
                return;
            }

            this.alterarPlanoNoQuarto(quartoEscolhido,idTarifa, quantidadeQuartosEscolhidoNaTela, indicePlano, indiceQuarto);
            console.log('atualização de plano : '+JSON.stringify(this.quartosEscolhidos));
            return;
        }

        this.adicionarQuartoComPlano(idQuarto, idTarifa, quantidadeQuartosEscolhidoNaTela, pontuacao );
        console.log('adicionou quarto com plano : '+JSON.stringify(this.quartosEscolhidos));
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

    buscarTarifa(quarto, idTarifa){
        let tarifaEncontrada;
        for(let tarifa of  quarto.roomRates) {
            if(tarifa.RatePlanID === parseInt(idTarifa)) {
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

    calcularPontosTotaisQuartosSelecionados() {
        
        this.pontostotaisquartosselecionados = 0;
        calcularPontuacaoTarifas({
            quartosEscolhidos: this.quartosEscolhidos,
            dataCheckIn: this.checkin,
            dataCheckOut: this.checkout
        }
        ).then((response) => {
            this.pontostotaisquartosselecionados = response;
        }).catch((error) => {
            toastErro(error.body.message, this, error);
        }).finally(() => {
            this.exibirTelaResgateDiariasEvent();
            this.mostrarDetalhesDoHotelOmnibees = true;
        });

        //  for (let quarto of this.quartosEscolhidos) {
        //     for(let tarifa of quarto.tarifas) {
        //         //let valor = parseInt(tarifa.quantidade) * parseInt(tarifa.pontuacao);
        //         let valor = tarifa.quantidade * tarifa.pontuacao;

        //         console.log('tarifa.quantidade >>>>'+tarifa.quantidade);
        //         console.log('tarifa.pontuacao >>>>'+tarifa.pontuacao);
        //         console.log('valor >>>>'+valor);
        //         console.log('valor round >>>>'+Math.round(Math.round(valor * 100) / 100));
        //         this.pontostotaisquartosselecionados += Math.round(Math.round(valor * 100) / 100);
        //         console.log('this.pontostotaisquartosselecionados >>>>'+this.pontostotaisquartosselecionados);
        //     }
        //     console.log('this.pontostotaisquartosselecionados ultimo >>>>'+this.pontostotaisquartosselecionados);
        //  }
     }
}