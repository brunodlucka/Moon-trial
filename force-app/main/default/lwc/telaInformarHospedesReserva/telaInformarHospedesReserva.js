import { LightningElement, api, track, wire } from 'lwc';
import { loadStyle, loadScript } from 'lightning/platformResourceLoader';
import lightningCalendarCss from '@salesforce/resourceUrl/LightningCalendarOmnibeesOverride';
import jQueryV2 from '@salesforce/resourceUrl/jQueryV2';
import jQueryUIV2 from '@salesforce/resourceUrl/jQueryUIV2';

import caracteristicasHotel from '@salesforce/label/c.SecaoCaracteristicaHotel';
import telaDeResgateDiariasPalavraAdultos from'@salesforce/label/c.telaDeResgateDiariasPalavraAdultos';
import telaDeResgateDiariasPalavraCriancas from'@salesforce/label/c.telaDeResgateDiariasPalavraCriancas';
import telaDeResgateDiariasPalavraQuartos from'@salesforce/label/c.telaDeResgateDiariasPalavraQuartos';
import obterInformativos from '@salesforce/apex/InformativosDaHotelariaUseCase.obterInformativosParaExibir';

import telaInformarHospedesReservaTitulo from'@salesforce/label/c.telaInformarHospedesReservaTitulo';
import msgInformarHospedesReservaMensagemNaoPodeAlterar from'@salesforce/label/c.msgInformarHospedesReservaMensagemNaoPodeAlterar';
import msgInformarHospedesReservaMensagemAlterarGratis from'@salesforce/label/c.msgInformarHospedesReservaMensagemAlterarGratis';
import termosInformarHospedesReserva from'@salesforce/label/c.termosInformarHospedesReserva';
import termosCriancaInformarHospedesReserva from'@salesforce/label/c.termosCriancaInformarHospedesReserva';
import obterHospedesNaConta from '@salesforce/apex/TelaDeResgateDiariasController.obterHospedesNaConta';

export default class TelaInformarHospedesReserva extends LightningElement {
    @api hotel = {};
    @api informacoesadicionaisdohotel = {};
    @api selecaoquartos = {};
    @api checkin;
    @api checkout;
    @api quartosescolhidos = [];
    /**
     * 
    */
    @track quartosComHospedes = [];
    @api idDoCaso;
    @api hospedes;
    @api mostrarDetalhesDoHotelOmnibees;
    @api informacoesResgateDiarias;
    @track informativos = [];
    @track hospedesNaConta = [];

    
    // @track hospedesNaConta = [
        //     {
            //         Name: "Ana Souza",
            //         DataNascimento: "1995-04-12",
            //         Cpf: "123.456.789-00",
    //         ContactId: "C005",
    //         TelefoneContato: "11987654321"
    //     },
    // ];

    modo = 2;

    possuiCrianca = false;
    faltaPreenchimentoCamposObrigatorios = true;

    labels = {
        caracteristicasHotel,
        telaDeResgateDiariasPalavraAdultos,
        telaDeResgateDiariasPalavraCriancas,
        telaDeResgateDiariasPalavraQuartos,
        telaInformarHospedesReservaTitulo,
        msgInformarHospedesReservaMensagemNaoPodeAlterar,
        msgInformarHospedesReservaMensagemAlterarGratis,
        termosInformarHospedesReserva,
        termosCriancaInformarHospedesReserva
    };

    connectedCallback() {
        this.posicionarComponenteNaTela();
        this.inicializarObjetoPrincipal();
        this.verificarSePossuiCriancaNaReserva();
        this.obterInformativos();
        
        Promise.all([
            this.carregarHospedes(),
            loadScript(this, jQueryV2)
        ]).then(() => {
            Promise.all([
                loadScript(this, jQueryUIV2)
            ])
        })     
    }
    
    renderedCallback() { 
        this.definirBordaEntreColunas();

        Promise.all([
            loadStyle(this, lightningCalendarCss)
        ])
    }
    get getTodayString() {
        const today = new Date();
        return today.toISOString().split('T')[0];
    }

    validateCnpj(cnpjInput) {
        const cnpj = (cnpjInput.value || '').replace(/\D/g, '');

        if (cnpj.length === 0) {
            cnpjInput.setCustomValidity('');
            cnpjInput.reportValidity();
            return true;
        }

        if (cnpj.length !== 14 || /^(.)\1+$/.test(cnpj)) {
            cnpjInput.setCustomValidity('CNPJ inválido');
            cnpjInput.reportValidity();
            return false;
        }

        const calcDigito = (base) => {
            let soma = 0;
            let peso = base === 12 ? 5 : 6;

            for (let i = 0; i < base; i++) {
                const num = Number(cnpj[i]);
                if (Number.isNaN(num)) return NaN;

                soma += num * peso;
                peso--;
                if (peso < 2) peso = 9;
            }

            const resto = soma % 11;
            return resto < 2 ? 0 : 11 - resto;
        };

        const digito1 = calcDigito(12);
        const digito2 = calcDigito(13);

        const valido = digito1 === Number(cnpj[12]) &&
                    digito2 === Number(cnpj[13]);

        cnpjInput.setCustomValidity(valido ? '' : 'CNPJ inválido');
        cnpjInput.reportValidity();
        return valido;
    }



    validateCpf(cpfInput) {
        const cpf = (cpfInput.value || '').replace(/\D/g, '');
        if (/[A-Za-z]/.test(cpfInput.value)) {
            cpfInput.setCustomValidity('CPF inválido');
            cpfInput.reportValidity();
            return false;
        }
        if(cpf.length === 0){
            cpfInput.setCustomValidity('');
            cpfInput.reportValidity();
            return true;
        }


        if (cpf.length !== 11 || /^(.)\1+$/.test(cpf)) {
            cpfInput.setCustomValidity('CPF inválido');
            cpfInput.reportValidity();
            return false;
        }

        const calcDigito = (base) => {
            let soma = 0;
            for (let i = 0; i < base; i++) soma += parseInt(cpf[i],10) * (base + 1 - i);
            const resto = soma % 11;
            return resto < 2 ? 0 : 11 - resto;
        };

        const digito1 = calcDigito(9);
        const digito2 = calcDigito(10);

        const valido = digito1 === parseInt(cpf[9],10) && digito2 === parseInt(cpf[10],10);

        cpfInput.setCustomValidity(valido ? '' : 'CPF inválido');
        cpfInput.reportValidity();
        return valido;
    }


    posicionarComponenteNaTela() {
        const topo = this.template.querySelector('[data-id="dados-Reserva"]');
        window.scrollTo({top: topo, behavior: 'smooth'});
    }

    inicializarObjetoPrincipal() {
        this.quartosComHospedes = this.quartosescolhidos.map(q => {
            return {
                ...q,
                tarifas : q.tarifas.map(t => {
                    let hosps = this.hospedes.filter((h) => h.rph == t.Rph)[0];

                    let adultos = hosps.adultos;
                    let criancas = hosps.criancas;
        
                    let hospedesArray = [];
        
                    for (let i = 0; i < adultos; i++) {
                        let hospede = {
                            Label : 'Nome Completo',
                            Name : '',
                            DataNascimento: null,
                            Cpf: null,
                            ContactId: null
                        }
        
                        hospedesArray.push(hospede);
                    }

                    criancas.forEach((cri) => {
                        let Idade = cri.idade;

                        let hospede = {
                            Label : `Nome Completo (Criança - ${Idade} ${Idade === 1 ? 'ano' : 'anos'} de idade)`,
                            Name : '',
                            Idade,
                            DataNascimento: null,
                            Cpf: null,
                            ContactId: null
                        }
        
                        hospedesArray.push(hospede);
                    });

                    let dataAtual = Date.parse(new Date().toJSON().slice(0, 10)); 
                    let dataCancelamentoGratis = t.politicas[0].dataCancelamentoGratis ? Date.parse(t.politicas[0].dataCancelamentoGratis) : null;
                    let msgAlterarHospede = '';
                    let datePart = [];

                    if (t.politicas[0].dataCancelamentoGratis) {
                        datePart = t.politicas[0].dataCancelamentoGratis.split('-');
                    }
                    
                    if (!dataCancelamentoGratis || dataCancelamentoGratis < dataAtual) {
                        msgAlterarHospede = this.labels.msgInformarHospedesReservaMensagemNaoPodeAlterar;
                    } else {
                        msgAlterarHospede = this.labels.msgInformarHospedesReservaMensagemAlterarGratis.replaceAll('{0}', this.formatarData(new Date(datePart[0], datePart[1] - 1, datePart[2] - 1)));
                    }

                    return {
                        ...t,
                        hospedes : hospedesArray,
                        msgAlterarHospede,
                        NumeroQuarto : t.Rph + 1
                    }
                })
            }
        });
    }
    async carregarHospedes() {
        if (!this.idDoCaso) {
            return;
        }

        try {
            const data = await obterHospedesNaConta({ caseId: this.idDoCaso });
            if (data && data.length > 0) {
                this.hospedesNaConta = data;
            } else {
                this.hospedesNaConta = [];
            }
        } catch (error) {
            console.error('Erro ao buscar hóspedes:', error);
        }
    }


    telefoneChangeHandler(event) {
        const { rootindex, parentindex, index } = event.target.dataset;
        const valor = event.target.value;
        this.quartosComHospedes[rootindex].tarifas[parentindex].hospedes[index].TelefoneContato = valor;
    }

    cpfChangeHandler(event) {
        const { rootindex, parentindex, index } = event.target.dataset;
        const valor = event.target.value;
        valor.length == 14 ? 
            this.validateCnpj(event.target) :
            this.validateCpf(event.target);
        if(valor.length == 0){
            event.target.setCustomValidity('');
            event.target.reportValidity();
        }
            
                this.quartosComHospedes[rootindex].tarifas[parentindex].hospedes[index].Cpf = valor;
        this.validarCamposObrigatoriosPreenchidos();
    }

    dataNascimentoChangeHandler(event) {
        const { rootindex, parentindex, index } = event.target.dataset;
        const valor = event.target.value;
        this.quartosComHospedes[rootindex].tarifas[parentindex].hospedes[index].DataNascimento = valor === ''? null : valor;
        this.validarCamposObrigatoriosPreenchidos();
    }


    verificarSePossuiCriancaNaReserva() {
        for (const quarto of this.quartosComHospedes) {
            for (const tarifa of quarto.tarifas) {
                if (tarifa.temCrianca) {
                    this.possuiCrianca = true;
                    break;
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

    verTodasComodidades(event) {
        const roomId = event.target.dataset.recordRoomid;

        for (const quarto of this.quartosComHospedes) {
            if (quarto.roomId == roomId && quarto.verMais == true) {
                quarto.verMais = false;
                quarto.labelVerMais = 'MOSTRAR MAIS';
            } else if (quarto.roomId == roomId && quarto.verMais == false) {
                quarto.verMais = true;
                quarto.labelVerMais = 'MOSTRAR MENOS';
            }
        }
    }

    formatarData(data) {
        let dia = data.getDate().toString().padStart(2, '0');
        let mes = (data.getMonth()+1).toString().padStart(2, '0');
        let ano  = data.getFullYear();
        let convertTexto = dia + "/" + mes + "/" + ano;
        return convertTexto;
    }

    botaoVoltarClickHandler() {
        this.dispatchEvent(new CustomEvent("exibirtelaresgatediarias"));
    }

    nomeHospedeChangeHandler(event) {
        const { quartoIndex, tarifaIndex, hospedeIndex, selected } = event.detail;
        const hospede = this.quartosComHospedes[quartoIndex].tarifas[tarifaIndex].hospedes[hospedeIndex];
        hospede.Name = selected.Name;
        hospede.ContactId = selected.ContactId;
        hospede.Cpf = hospede.Cpf ? hospede.Cpf : selected.Cpf;
        hospede.DataNascimento = hospede.DataNascimento || selected.DataNascimento || null;
        hospede.TelefoneContato = hospede.TelefoneContato ? hospede.TelefoneContato :selected.TelefoneContato;
        this.quartosComHospedes = [...this.quartosComHospedes];
        this.validarCamposObrigatoriosPreenchidos();
    }
    validateInput(input){
        if (input.value.length === 14) {
            return this.validateCnpj(input);
        }

        return this.validateCpf(input);
    }

    validarCamposObrigatoriosPreenchidos() {
        let camposInvalidos = [];
        const input = this.template.querySelector('[data-id="cpf"]');
        if(!this.validateInput(input)){
            camposInvalidos.push(2);
        }
        this.quartosComHospedes.forEach(quarto=>{
            quarto.tarifas.forEach(tarifa=>{
                tarifa.hospedes.forEach(hospede=>{
                    if(!hospede.Name||hospede.Name.length < 2){
                        camposInvalidos.push(0)
                    }
                })
            })
        })

        
        this.template.querySelectorAll('lightning-input').forEach((e, i) => {
            if (!e.checkValidity()) {
                camposInvalidos.push(i);
            }
        });
        this.template.querySelectorAll('input[type="text"]').forEach((e, i) => {
            if (!e.checkValidity()) {
                camposInvalidos.push(i);
            }
        });

        this.template.querySelectorAll('input[type="checkbox"]').forEach((e, i) => {
            if (!e.checked) {
                camposInvalidos.push(i);
            }
        });

        this.faltaPreenchimentoCamposObrigatorios = camposInvalidos.length > 0;
    }

    validaTermos(event) {        
        const checado = event.target.checked;

        const divTermos = this.template.querySelector('.divTermos');
        const termosRequired = this.template.querySelector('.termosRequired');

        if (!checado) {
            $(divTermos).addClass('slds-has-error');
            $(termosRequired).show();
        } else {
            $(divTermos).removeClass('slds-has-error');
            $(termosRequired).hide();
        }

        this.validarCamposObrigatoriosPreenchidos();
    }

    validaTermosCrianca(event) {        
        const checado = event.target.checked;

        const divTermosCrianca = this.template.querySelector('.divTermosCrianca');
        const termosCriancaRequired = this.template.querySelector('.termosCriancaRequired');

        if (!checado) {
            $(divTermosCrianca).addClass('slds-has-error');
            $(termosCriancaRequired).show();
        } else {
            $(divTermosCrianca).removeClass('slds-has-error');
            $(termosCriancaRequired).hide();
        }

        this.validarCamposObrigatoriosPreenchidos();
    }
}