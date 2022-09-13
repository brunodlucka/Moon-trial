public without sharing class DetalhesConsultaReservaController {

    public static final String EXCECAO = 'excecao';

    @AuraEnabled
    public static Output obter(String resgateId, String numeroDaReserva) {
        try {
            Output outPut = new Output();

            Resgate__c resgate = obterResgate(resgateId, numeroDaReserva);
            List<Hospede__c> hospedes = new HospedeRepository().obterPor(resgate.Id);
            List<Item_de_resgate__c> itensDeResgate = new ItemdeResgateRepository().obterQuartosPor(resgate.Id);
            List<Asset> listaDiariasUtilizadas = new AssetRepository().obterPor(resgate, new List<String>{AssetPickListsValues.RESERVADO, AssetPickListsValues.UTILIZADO});
            List<Id> idAssinaturasUtilizadas = obterIdsAssinaturas(listaDiariasUtilizadas);
            List<SBQQ__Subscription__c> assinaturas = new SubscriptionRepository().obterPorId(idAssinaturasUtilizadas);

            outPut.resgate = resgate;
            outPut.hospedes = hospedes;
            outPut.itensDeResgate = itensDeResgate;
            outPut.dadosDiaria = montarDadosDiaria(assinaturas,listaDiariasUtilizadas);
            outPut.checkIn = new ResgateWrapper(resgate).obterDataDeCheckIn();
            outPut.checkOut = new ResgateWrapper(resgate).obterDataDeCheckOut();
            outPut.quartosSelecionados = montarQuartosSelecionados(itensDeResgate, hospedes);
            return outPut;
        } 
        catch (Exception e) {
            throw new AuraHandledException('Não foi possível recuperar informações do resgate da conta.');
        }
    }

    private static Resgate__c obterResgate(String resgateId, String numeroDaReserva) {
        if(estaNaComunidade(resgateId)){
            return new ResgateRepository().obterPorNumeroDaReserva(numeroDaReserva);
        }
        return new ResgateRepository().obterPorId(resgateId);
    }

    private static Boolean estaNaComunidade(String resgateId) {return String.isBlank(resgateId);}

    private static List<Id> obterIdsAssinaturas(List<Asset> listaDiariasUtilizadas) {
        List<Id> ids = new List<Id>();
        for(Asset diariaUtilizada : listaDiariasUtilizadas) {
            ids.add(diariaUtilizada.SBQQ__CurrentSubscription__c);
        }
        return ids;
    }

    private static List<DadosDiaria> montarDadosDiaria(List<SBQQ__Subscription__c> assinaturas, List<Asset> listaDiariasUtilizadas) {
        List<DadosDiaria> dados = new List<DadosDiaria>();
        for(SBQQ__Subscription__c assinatura : assinaturas) {
            Integer quantidadeDiarias = 1;
            DadosDiaria dado = new DadosDiaria();
            for(Asset diariaUtilizada : listaDiariasUtilizadas) {
                if(assinatura.Id == diariaUtilizada.SBQQ__CurrentSubscription__c) {
                    dado.assinatura = assinatura.Name;
                    dado.plano = diariaUtilizada.Name.replace('Diária - ','');
                    dado.validade = assinatura.SBQQ__StartDate__c.format() + ' a ' + assinatura.SBQQ__EndDate__c.format();
                    dado.diariaUtilizada = quantidadeDiarias++;
                }
            }
            dados.add(dado);
        }
        return dados;
    }

    private static List<QuartosSelecionados> montarQuartosSelecionados(List<Item_de_resgate__c> itensDeResgate, List<Hospede__c> hospedes) {
        List<QuartosSelecionados> quartos = new List<QuartosSelecionados>();
        for(Item_de_resgate__c item : itensDeResgate) {
            //if(quartos.isEmpty()){
                    QuartosSelecionados quarto = new QuartosSelecionados();
            
                    quarto.IdQuarto = item.RoomId__c;
                    quarto.nomeDoQuarto = item.Nome_do_quarto__c;
                    quarto.descricaoDoQuarto = item.Descricao_do_quarto__c;
                    List<Tarifa> tarifas = new List<Tarifa>();
                    Tarifa tarifa = new Tarifa();
                    tarifa.politicaDeCancelamento = item.Politica_de_cancelamento__c;
                    tarifa.regimeDeAlimentacao = item.Regime_de_alimentacao__c;
                    tarifas.add(tarifa);
                    quarto.tarifas = tarifas;
                    List<Hospede__c> hospedesQuarto = new List<Hospede__c>();
                    for(Hospede__c hospede : hospedes){
                        if(hospede.Item_de_resgate__c == item.Id){
                            Hospede__c hospedeQuarto = new Hospede__c();
                            hospedeQuarto = hospede;
                            hospedesQuarto.add(hospedeQuarto);
                            quarto.hospedes = hospedesQuarto;
                        }
                    }
                quartos.add(quarto);
        }
        return quartos;
    }

    @AuraEnabled
    public static String gerarVoucherEmBase64(String numeroDaReserva) {
        try {
            Resgate__c resgate = new ResgateRepository().obterPorNumeroDaReserva(numeroDaReserva);
            return EncodingUtil.base64Encode(montarPagina(resgate.Id));
        } 
        catch (Exception ex) {
            new Log().excecao(ex);
            return EXCECAO;
        }
    }

    private static Blob montarPagina(Id resgateId) {
        PageReference pageRef = Page.VoucherReservaPdf;
        pageRef.getParameters().put('reservaId', resgateId);

        return !Test.isRunningTest() ? pageRef.getContent() : Blob.valueOf('Fake');
    }

    public class Output {
        @AuraEnabled
        public Resgate__c resgate {get; set;}
        @AuraEnabled
        public List<Hospede__c> hospedes {get; set;}
        @AuraEnabled
        public List<Item_de_resgate__c> itensDeResgate {get; set;}
        @AuraEnabled
        public String checkIn {get; set;}
        @AuraEnabled
        public String checkOut {get; set;}
        @AuraEnabled
        public List<DadosDiaria> dadosDiaria {get; set;}
        @AuraEnabled
        public List<QuartosSelecionados> quartosSelecionados {get; set;}
    }

    public class DadosDiaria {
        @AuraEnabled
        public String assinatura {get; set;}
        @AuraEnabled
        public Integer diariaUtilizada {get; set;}
        @AuraEnabled
        public String plano {get; set;}
        @AuraEnabled
        public String validade {get; set;}
    }

    public class QuartosSelecionados {
        @AuraEnabled
        public Decimal IdQuarto {get; set;}
        @AuraEnabled
        public String nomeDoQuarto {get; set;}
        @AuraEnabled
        public String descricaoDoQuarto {get; set;}
        @AuraEnabled
        public List<Hospede__c> hospedes {get; set;}
        @AuraEnabled
        public List<Tarifa> tarifas {get; set;}
    }

    public class Tarifa {
        @AuraEnabled
        public String politicaDeCancelamento {get; set;}
        @AuraEnabled
        public String regimeDeAlimentacao {get; set;}
        @AuraEnabled
        public Decimal quantidadeQuartos {get; set;}
    }

}