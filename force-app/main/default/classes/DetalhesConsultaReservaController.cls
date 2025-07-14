public without sharing class DetalhesConsultaReservaController {

    public static final String EXCECAO = 'excecao';

    @AuraEnabled
    public static Output obter(String resgateId, String numeroDaReserva) {
        try {
            System.debug('resgateId ' + resgateId);
            System.debug('numeroDaReserva EDU ' + numeroDaReserva);
            Output outPut = new Output();

            Resgate__c resgate = obterResgate(resgateId, numeroDaReserva);
            List<Hospede__c> hospedes = new HospedeRepository().obterPor(resgate.Id);
            List<Item_de_resgate__c> itensDeResgate = new ItemdeResgateRepository().obterQuartosVigentesPor(resgate.Id);
            List<Asset> listaDiariasUtilizadas = new AssetRepository().obterPor(resgate, new List<String>{AssetPickListsValues.RESERVADO, AssetPickListsValues.UTILIZADO});
            System.debug('listaDiariasUtilizadas  ' + listaDiariasUtilizadas);
            List<Id> idAssinaturasUtilizadas = obterIdsAssinaturas(listaDiariasUtilizadas);
            System.debug('idAssinaturasUtilizadas  ' + idAssinaturasUtilizadas);
            List<SBQQ__Subscription__c> assinaturas = new SubscriptionRepository().obterPorId(idAssinaturasUtilizadas);
            System.debug('assinaturas  ' + assinaturas);

            ResgateWrapper resgateWrapper = new ResgateWrapper(resgate);
            outPut.resgate = resgate;
            outPut.hospedes = hospedes;
            outPut.itensDeResgate = itensDeResgate;
            outPut.dadosDiaria = montarDadosDiaria(assinaturas,listaDiariasUtilizadas);
            outPut.checkIn = resgateWrapper.obterDataDeCheckIn();
            outPut.checkOut = resgateWrapper.obterDataDeCheckOut();
            outPut.dtAtualMaiorCancelamento = resgateWrapper.verificarDataAtualDataCancelamento();
            outPut.quartosSelecionados = montarQuartosSelecionados(itensDeResgate, hospedes);
            System.debug('outPut EDU ' + outPut.quartosSelecionados);

            if (resgate.Status__c == ResgatePickListsValues.CANCELADO) {
                outPut.valorCreditoComplemento = resgate.CartaDeCredito__r?.Valor_inicial__c ?? 0;

                List<ResgateCancelado__b> resultQuery = new ResgateCanceladoRepository().retornaRegistrosResgateCancelado(resgate.Id);
                outPut.qtdDiariasResgateCancelado = 0;
                
                for (ResgateCancelado__b itemCancel : resultQuery) {
                    outPut.qtdDiariasResgateCancelado += itemCancel.QuantidadeDiarias__c.intValue();
                }
            }

            return outPut;
        } 
        catch (Exception e) {
            System.debug('Exception : ' + e.getMessage() + ' - ' + e.getStackTraceString());
            throw new AuraHandledException('Não foi possível recuperar informações do resgate da conta.');
        }
    }

    private static Resgate__c obterResgate(String resgateId, String numeroDaReserva) {
        System.debug('resgateId 2 ' + resgateId);
        System.debug('numeroDaReserva 2 ' + numeroDaReserva);
        if(estaNaComunidade(resgateId)){
            System.debug('Entrou no IF');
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
                    System.debug('ENTROU NO IF  ');
                    dado.assinatura = assinatura.Name;
                    dado.plano = diariaUtilizada.Name.replace('Diária - ','');
                    dado.validade = assinatura.SBQQ__StartDate__c.format() + ' a ' + assinatura.SBQQ__EndDate__c.format();
                    dado.diariaUtilizada = quantidadeDiarias++;
                }
            }
            dados.add(dado);
        }
        System.debug('dados  ' + dados);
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
                    quarto.statusDoQuarto = item.Status__c;
                    List<Tarifa> tarifas = new List<Tarifa>();
                    Tarifa tarifa = new Tarifa();
                    tarifa.politicaDeCancelamento = item.Politica_de_cancelamento__c;
                    tarifa.regimeDeAlimentacao = item.Regime_de_alimentacao__c;
                    tarifa.definirExtrasIncluidos(item.Extras_incluidos__c);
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
                
                //System.debug('QuartosSelecionados EDU  ' + quarto);
                //quartos.add(quarto);

            // for(QuartosSelecionados quarto : quartos) {
            //     System.debug('quarto.IdQuarto EDU  ' + quarto.IdQuarto);
            //     System.debug('item.RoomId__c EDU  ' + item.RoomId__c);
            //     if(quarto.IdQuarto == item.RoomId__c) {
            //         List<Tarifa> tarifas = new List<Tarifa>();
            //         Tarifa tarifa = new Tarifa();
            //         tarifa.politicaDeCancelamento = item.Politica_de_cancelamento__c;
            //         tarifa.regimeDeAlimentacao = item.Regime_de_alimentacao__c;
            //         tarifa.quantidadeQuartos = item.QuantidadeDeQuartos__c;
            //         quarto.tarifas.add(tarifa);
            //     }
            //     else {
            //         quarto.IdQuarto = item.RoomId__c;
            //         quarto.nomeDoQuarto = item.Nome_do_quarto__c;
            //         quarto.descricaoDoQuarto = item.Descricao_do_quarto__c;
            //         List<Tarifa> tarifas = new List<Tarifa>();
            //         Tarifa tarifa = new Tarifa();
            //         tarifa.politicaDeCancelamento = item.Politica_de_cancelamento__c;
            //         tarifa.regimeDeAlimentacao = item.Regime_de_alimentacao__c;
            //         tarifa.quantidadeQuartos = item.QuantidadeDeQuartos__c;
            //         tarifas.add(tarifa);
            //         quarto.tarifas = tarifas;

            //         quartos.add(quarto);
            //     }
            // }
        //}

        return quartos;
    }

    @AuraEnabled
    public static string gerarVoucherDocument(String resgateId, String numeroDaReserva){
        try {
            PageReference pageRef = Page.VoucherReservaPdf;
            pageRef.getParameters().put('reservaId', resgateId);
            pageRef.getParameters().put('format', 'pdf');
            Blob pdfBlob = !Test.isRunningTest() ? pageRef.getContent() : Blob.valueOf('Fake');

            return obterURLDownload(pdfBlob,resgateId,numeroDaReserva);

        } catch (Exception ex) {
            new Log().excecao(ex);
            return EXCECAO;
        }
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

    private static String obterURLDownload(Blob pdfBlob, String resgateId, String numeroDaReserva){
        
        try {
            String contentVersionId = obterContentVersionId(pdfBlob, numeroDaReserva);
            String contentDocumentId = obterContentDocumentId(contentVersionId);
            criarContentLink(contentDocumentId, resgateId);
            return obterURLPDF(contentVersionId);

        } catch (Exception ex) {
            new Log().excecao(ex);
            return EXCECAO;
        }
        
    }

    private static String obterURLPDF(String ContentVersionId){
        ContentDistribution distribuition = new ContentDistribution();
        distribuition.Name = 'Voucher Content Distribuition';
        distribuition.ContentVersionId = ContentVersionId;
        distribuition.PreferencesAllowViewInBrowser= true;
        distribuition.PreferencesLinkLatestVersion=true;
        distribuition.PreferencesNotifyOnVisit=false;
        distribuition.PreferencesPasswordRequired=false;
        distribuition.PreferencesAllowOriginalDownload= true;
        distribuition.PreferencesAllowPDFDownload = true;
        insert distribuition;

        return [SELECT Id, PdfDownloadUrl FROM ContentDistribution WHERE Id = :distribuition.Id LIMIT 1].PdfDownloadUrl;
    }

    private static void criarContentLink(String contentDocumentId, String resgateId){
        ContentDocumentLink docLink = new ContentDocumentLink(
            ContentDocumentId = contentDocumentId,
            LinkedEntityId = resgateId,
            ShareType = 'V',
            Visibility = 'AllUsers'
        );
        insert docLink;
    }

    private static String obterContentVersionId(Blob pdfBlob, String numeroDaReserva){
        ContentVersion contentVersion = new ContentVersion();
        contentVersion.Title = (System.Label.nomeArquivoVoucherReserva).replace('{numeroDaReserva}', numeroDaReserva);
        contentVersion.PathOnClient = (System.Label.nomeArquivoVoucherReserva).replace('{numeroDaReserva}', numeroDaReserva);
        contentVersion.VersionData = pdfBlob;
        insert contentVersion;

        return contentVersion.Id;
    }

    private static String obterContentDocumentId(String contentVersionId){
        return [SELECT ContentDocumentId FROM ContentVersion WHERE Id = :contentVersionId LIMIT 1].ContentDocumentId;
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
        public Boolean dtAtualMaiorCancelamento {get; set;}
        
        @AuraEnabled
        public List<DadosDiaria> dadosDiaria {get; set;}
        @AuraEnabled
        public List<QuartosSelecionados> quartosSelecionados {get; set;}

        @AuraEnabled
        public Integer qtdDiariasResgateCancelado {get; set;}  

        @AuraEnabled
        public Decimal valorCreditoComplemento {get; set;}  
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
        public String statusDoQuarto { get;set; }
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
        public String extrasIncluidos {get; set;}
        @AuraEnabled
        public Decimal quantidadeQuartos {get; set;}

        public void definirExtrasIncluidos(String extrasIncluidos) {
            if (String.isNotEmpty(extrasIncluidos)) {
                String titulo = Label.txtExtrasIncluidosNaTarifaOmnibees + ' ';
                this.extrasIncluidos = titulo + extrasIncluidos;
            }
        }

        public String obterExtrasIncluidos() {
            return extrasIncluidos;
        }
    }

}