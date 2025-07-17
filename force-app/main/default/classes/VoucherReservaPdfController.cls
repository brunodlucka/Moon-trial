public without sharing class VoucherReservaPdfController {

    public ReservaDTO reserva {get; set;}
    public Boolean renderizar {get; set;}
    public String txtQtdAdultosECriancasEQuartos {get; set;}
    public List<String> informativos {get; set;}
    private ResgateRepository resgateRepo;
    private ItemdeResgateRepository itemDeResgateRepo;
    private HospedeRepository hospedeRepo;

    public VoucherReservaPdfController() {
        this.resgateRepo = new ResgateRepository();
        this.itemDeResgateRepo = new ItemdeResgateRepository();
        this.hospedeRepo = new HospedeRepository();

        Id resgateId = System.currentPageReference().getParameters().get('reservaId');
        Resgate__c resgate = this.resgateRepo.obterPorId(resgateId);

        this.reserva = estruturarReserva(new ResgateWrapper(resgate));
        this.informativos = InformativosDaHotelariaUseCase.obterInformativosParaExibir(resgate.Administracao_Hotelaria__r.Id_do_hotel_Omnibees__c);

        preencherInformacoesAdicionais();

        this.renderizar = this.reserva == null ? false : true;
    }

    private void preencherInformacoesAdicionais() {
        this.txtQtdAdultosECriancasEQuartos = System.Label.txtQtdAdultosECriancasEQuartos;
        this.txtQtdAdultosECriancasEQuartos = this.txtQtdAdultosECriancasEQuartos.replace('{qtdAdultos}', String.valueOf(this.reserva.qtdAdultos));
        this.txtQtdAdultosECriancasEQuartos = this.txtQtdAdultosECriancasEQuartos.replace('{qtdCriancas}', String.valueOf(this.reserva.qtdCriancas));
        this.txtQtdAdultosECriancasEQuartos = this.txtQtdAdultosECriancasEQuartos.replace('{qtdQuartos}', String.valueOf(this.reserva.qtdQuartos));
    }

    private ReservaDTO estruturarReserva(ResgateWrapper resgateEncapsulado) {
        this.reserva = new ReservaDTO();
        this.reserva.numero = resgateEncapsulado.obterNumeroDaReserva();
        this.reserva.nomeDoHotel = resgateEncapsulado.obterNomeDoHotel();
        this.reserva.status = resgateEncapsulado.obterStatusDaReserva();
        this.reserva.enderecoDoHotel = resgateEncapsulado.obterEnderecoDoHotel(); 
        this.reserva.cidadeDoHotel = resgateEncapsulado.obterCidadeDoHotel();
        this.reserva.estadoDoHotel = resgateEncapsulado.obterEstadoDoHotel();
        this.reserva.dataDeCheckIn = resgateEncapsulado.obterDataDeCheckIn();
        this.reserva.dataDeCheckOut = resgateEncapsulado.obterDataDeCheckOut();
        this.reserva.horaDeCheckIn = resgateEncapsulado.obterHoraDeCheckIn();
        this.reserva.horaDeCheckOut = resgateEncapsulado.obterHoraDeCheckOut();
        this.reserva.qtdAdultos = obterQuantidade(resgateEncapsulado.obterIdDoResgate(), HospedePickListsValues.ADULTO);
        this.reserva.qtdCriancas = obterQuantidade(resgateEncapsulado.obterIdDoResgate(), HospedePickListsValues.CRIANCA);
        this.reserva.quartos = estruturarQuartos(resgateEncapsulado.obterIdDoResgate());

        this.reserva.qtdQuartos = this.reserva.quartos.size();

        return reserva;
    }

    private List<Hospede__c> obterDaReserva(Id resgateId) {
        return this.hospedeRepo.obterPor(resgateId);
    }

    private List<Hospede__c> obterDosQuartos(Set<Id> quartosIds) {
        return this.hospedeRepo.obterPor(quartosIds);
    }

    private Integer obterQuantidade(Id resgateId, String tipo) {
        List<Hospede__c> hospedes = obterDaReserva(resgateId);
        Integer quantidade = 0;
        for(Hospede__c hospede : hospedes) {
            if(hospede.Tipo__c == tipo) {
                quantidade++;
            }
        }
        return quantidade;
    }

    private List<QuartoDTO> estruturarQuartos(Id resgateId) {
        List<QuartoDTO> quartos = new List<QuartoDTO>();
        List<Item_de_resgate__c> itens = this.itemDeResgateRepo.obterQuartosVigentesPor(resgateId);

        List<Hospede__c> hospedes = obterDosQuartos(obterItensIds(itens));

        Map<Item_de_resgate__c, List<Hospede__c>> hospedesPorItemMap = preencherMapaDeHospedesPorItemDeResgate(itens, hospedes);

        for(Item_de_resgate__c item : hospedesPorItemMap.keySet()) {
            QuartoDTO quarto = new QuartoDTO();
            quarto.nome = item.Nome_do_quarto__c;
            quarto.descricao = item.Descricao_do_quarto__c;
            quarto.politicaDeCancelamento = item.Politica_de_cancelamento__c;
            quarto.regimeDeAlimentacao = item.Regime_de_alimentacao__c;
            quarto.extrasInclusos = item.Extras_incluidos__c;

            List<Hospede__c> hospedesDoQuarto = hospedesPorItemMap.get(item);
            quarto.hospedes = estruturarHospedes(hospedesDoQuarto);
            quartos.add(quarto);
        }

        return quartos;
    }

    private List<HospedeDTO> estruturarHospedes(List<Hospede__c> hospedes) {
        List<HospedeDTO> hospedesDTO = new List<HospedeDTO>();
        for(Hospede__c hospede : hospedes) {
            HospedeDTO hospedeDTO = new HospedeDTO();
            hospedeDTO.nome = hospede.Name;
            hospedeDTO.tipo = hospede.Tipo__c;
            hospedeDTO.idade = Integer.valueOf(hospede?.Idade__c);
            hospedeDTO.isCrianca = hospede.Tipo__c == HospedePickListsValues.CRIANCA ? true : false; 
            hospedesDTO.add(hospedeDTO);
        }
        return hospedesDTO;
    }

    private Set<Id> obterItensIds(List<Item_de_resgate__c> itens) {
        Set<Id> itensIds = new Set<Id>();
        for(Item_de_resgate__c item : itens) {
            itensIds.add(item.Id);
        }
        return itensIds;
    }

    private Map<Item_de_resgate__c, List<Hospede__c>> preencherMapaDeHospedesPorItemDeResgate(List<Item_de_resgate__c> itens, List<Hospede__c> hospedes) {
        Map<Item_de_resgate__c, List<Hospede__c>> hospedesPorItemMap = new Map<Item_de_resgate__c, List<Hospede__c>>();
        for(Hospede__c hospede : hospedes) {
            Item_de_resgate__c item = obterItemDoHospede(itens, hospede);
            if(hospedesPorItemMap.containsKey(item)) {
                hospedesPorItemMap.get(item).add(hospede);
            }
            else {
                hospedesPorItemMap.put(item, new List<Hospede__c>{hospede});
            }
        }
        return hospedesPorItemMap;
    }

    private Item_de_resgate__c obterItemDoHospede(List<Item_de_resgate__c> itens, Hospede__c hospede) {
        Item_de_resgate__c itemReturn;
        for(Item_de_resgate__c item : itens) {
            if(item.Id == hospede.Item_de_resgate__c) {
                itemReturn = item;
                break;
            }
        }
        return itemReturn;
    }

    @TestVisible
    private class ReservaDTO {
        public String numero {get; set;}
        public String nomeDoHotel {get; set;}
        public String status { get; set;}
        public String enderecoDoHotel {get; set;}
        public String cidadeDoHotel {get; set;}
        public String estadoDoHotel {get; set;}
        public String dataDeCheckIn {get; set;}
        public String dataDeCheckOut {get; set;}
        public String horaDeCheckIn {get; set;}
        public String horaDeCheckOut {get; set;}
        public Integer qtdAdultos {get; set;}
        public Integer qtdCriancas {get; set;}
        public Integer qtdQuartos {get; set;}
        public List<QuartoDTO> quartos {get; set;}
    }

    @TestVisible
    private class QuartoDTO {
        public String nome {get; set;}
        public String descricao {get; set;}
        public String politicaDeCancelamento {get; set;}
        public String regimeDeAlimentacao {get; set;}
        public List<HospedeDTO> hospedes {get; set;}
        public String extrasInclusos {get; set;}
    }

    @TestVisible
    private class HospedeDTO {
        public String nome {get; set;}
        public String tipo {get; set;}
        public Integer idade {get; set;}
        public Boolean isCrianca {get; set;}
    }
}