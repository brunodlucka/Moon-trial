import { LightningElement, api, track } from 'lwc';
import {
    toastErro,
    toastAviso,
    toastSucesso,
} from 'c/showToast';
import marcarReservaOmnibeesController from '@salesforce/apex/MarcarReservaOmnibeesController.executar';
import consultaCarencia from '@salesforce/apex/VerificaCarenciaConfirmaQuartoController.emCarencia';

const MESSAGE_CARENCIA = 'Cliente em período de carência. Para liberar a marcação será necessário antecipar parcelas futuras';
const MESSAGE_ERRO = 'Erro, entre em contato com o Administrador do Sistema.';

export default class ListagemDeQuartosOmnibees extends LightningElement {
    mensagemDeDestinoObrigatorio = 'Por favor, selecione um quarto.';
    mensagemDeErroAoCarregarHoteis = 'Desculpe, ocorreu um erro.';
    @api idDoCaso;
    @api hotel = {};
    @api informacoesadicionaisdohotel = {};
    @api hoteis = [];
    @api hospedes = [];
    @api checkout;
    @api checkin;
    @api mostrarDetalhesDoHotelOmnibees = false;
    @api pontosTotaisQuartosSelecionados = false;
    @track quartosDisponiveis = [];
    roomIds = [];
    quartoteste = [];
    quartosEscolhidos = [];
    capacidadeHospedes = [];
    quantidadeQuarto;
    roomId;
    ratePlanId;
    verMaisComodidades = false;
    labelShowMore = 'Show More'
    modo = 1;
    clienteComunidade;

    marcandoReserva = false;

    handleChangeValue(){
        const selectedEvent = new CustomEvent("changevalue",{
            mostrarDetalhesDoHotelOmnibees: true
        });
        this.dispatchEvent(selectedEvent);
    }

    enviarEventoParaOPai() {
        const newEvent = new CustomEvent("pontostotaisquartosselecionados",{
            pontosTotaisQuartosSelecionados: true 
        });
        this.dispatchEvent(newEvent);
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
        } catch (erro) {
            toastErro("Erro inesperado", this, erro);
        }
    }

    validarSeClienteEstaNaComunidade() {
        if(this.idDoCaso == undefined) {
            this.clienteComunidade = true;
        }
        else{
            this.clienteComunidade = false;
        }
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

    handleClick() {
        if (this.validarFormulario()) {
            this.marcandoReserva = true;

            const dataCheckin = this.convertDateIsoToOnlyDate(this.checkin);
            consultaCarencia({dataCheckin: dataCheckin, casoId: this.idDoCaso}).then((response) => {
                if(response.Status == 'ERRO'){
                    toastErro(MESSAGE_ERRO, this)
                    return;
                }

                if(response.emCarencia){
                    toastErro(MESSAGE_CARENCIA, this);
                } else {
                    this.marcarReservaOmnibeesController();
                    //this.handleChangeValue();
                    //this.enviarEventoParaOPai();
                }
            }).catch((error) => {
                toastErro(error.body.message, this, error);
            }).finally(() => {
                this.marcandoReserva = false;
            });
        }
    }

    async marcarReservaOmnibeesController() {
        this.marcandoReserva = true;

        try {
            const resposta = await marcarReservaOmnibeesController({
                entrada: {
                    idDoCaso: this.idDoCaso,
                    codigoDoHotel: this.hotel.hotelCode,
                    quartosEscolhidos: this.quartosEscolhidos.map(quartoEscolhido => ({
                        idDoQuarto: quartoEscolhido.roomId,
                        idDaTarifa: quartoEscolhido.ratePlanId,
                        quantidade: quartoEscolhido.quantidade,
                    })),
                    hospedesDosQuartos: this.hospedes,
                    dataDeCheckIn: this.checkin,
                    dataDeCheckOut: this.checkout,
                }
            });

            if (resposta.erro) {
                toastErro(resposta.erro.mensagem, this);
            } else if (resposta.sucesso) {
                toastSucesso(resposta.sucesso.mensagem, this);
            }
        } catch (error) {
            console.error(error);
            this.exibirMensagemDeErro();
        }

        this.marcandoReserva = false;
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

    verTodos(event) {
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

    quartosSelecionadosEscolhidos(event) {
        const idQuarto = event.target.dataset.recordRoomid;
        const idTarifa = event.target.dataset.recordRateplanid;
        const quantidadeQuartos = event.target.value;
        const indice = event.target.dataset.recordIndex;
        const pontuacao = event.target.dataset.recordPontuacao;

        const indexRoom = this.quartosEscolhidos.findIndex(quartoEscolhido => {
            return quartoEscolhido.roomId == idQuarto && quartoEscolhido.indice == indice && quartoEscolhido.ratePlanId == idTarifa
        })

        if (indexRoom == -1) {
            let quarto = {};
            quarto.quantidade = quantidadeQuartos;
            quarto.ratePlanId = idTarifa;
            quarto.roomId = idQuarto;
            quarto.indice = indice;
            quarto.pontuacao = pontuacao;
            this.quartosEscolhidos.push(quarto)
        } else {
            this.quartosEscolhidos[indexRoom].quantidade = quantidadeQuartos;
        }
    }

    calcularPontosTotaisQuartosSelecionados()
    {
       this.pontosTotaisQuartosSelecionados = 0;
        for (let i = 0; i < this.quartosEscolhidos.length; i++) 
        {
            let valor = parseInt(this.quartosEscolhidos[i].quantidade * this.quartosEscolhidos[i].pontuacao);
            this.pontosTotaisQuartosSelecionados += valor;
        }
    }
}