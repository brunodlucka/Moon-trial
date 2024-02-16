public without sharing class TelaDeResgateDiariasController {

    @AuraEnabled
    public static Output obterAssinaturasAtivas(String idCaso, Datetime checkin)
    {
        try {            
            Output output = new Output();
            Id contaId = obterIdDaConta(idCaso);
            Date checkinDate = checkin.date();
            List<SBQQ__Subscription__c> listaAssinaturasAtivas = new SubscriptionRepository().obterPorAccountIdCheckinEAtivosReservadosDoResgate(contaId, checkinDate, null);
            output.converterDa(listaAssinaturasAtivas);
            return output;
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }

    private static Id obterIdDaConta(String idCaso) {
        if (estaNaComunidade(idCaso)) {
            return new UserRepository().obterUsuarioLogado().AccountId;
        }

        return new CaseRepository().obterPorId(idCaso).AccountId;
    }

    private static Boolean estaNaComunidade(String idCaso) { return String.isBlank(idCaso); }

    public class Output {
        @AuraEnabled public List<AssinaturaDTO> listaAssinaturas {get; set;}

        public Output()
        {
            this.listaAssinaturas = new List<AssinaturaDTO>();
        }

        public void converterDa(List<SBQQ__Subscription__c> assinaturasAtivas) {

            for (SBQQ__Subscription__c assinatura : assinaturasAtivas) {
                if (assinatura.SBQQ__CoveredAssets__r.size() == 0) {
                    continue;
                }

                AssinaturaDTO assinaturaDTO = new AssinaturaDTO();
                assinaturaDTO.nomeAssinatura = assinatura.Name;
                assinaturaDTO.nomeProduto = assinatura.SBQQ__ProductName__c;
                assinaturaDTO.diariasDisponiveis = assinatura.SBQQ__CoveredAssets__r.size();
                assinaturaDTO.diariasSelecionadas = 0;
                assinaturaDTO.dataInicial = assinatura.SBQQ__StartDate__c.format();
                assinaturaDTO.dataFinal = assinatura.SBQQ__EndDate__c.format();
                assinaturaDTO.Id = assinatura.Id;
                assinaturaDTO.idBotaoSomar = assinaturaDTO.Id+'idBotaoSomar';
                assinaturaDTO.idBotaoDiminuir = assinaturaDTO.Id+'idBotaoDiminuir';
                assinaturaDTO.totalDiariasNecessarias = 0;
                assinaturaDTO.valorMaximoProduto = assinatura.SBQQ__Product__r.Valor_Maximo__c;
                this.listaAssinaturas.add(assinaturaDTO);
            }
        }
    }

    public class AssinaturaDTO {
        @AuraEnabled public String id {get; set;}
        @AuraEnabled public String nomeAssinatura {get; set;}
        @AuraEnabled public String nomeProduto {get; set;}
        @AuraEnabled public Integer diariasDisponiveis {get; set;}
        @AuraEnabled public Integer diariasSelecionadas {get; set;}
        @AuraEnabled public String dataInicial {get; set;}
        @AuraEnabled public String dataFinal {get; set;}
        @AuraEnabled public String idBotaoSomar {get; set;}
        @AuraEnabled public String idBotaoDiminuir {get; set;}
        @AuraEnabled public Integer totalDiariasNecessarias {get; set;}
        @AuraEnabled public Decimal valorMaximoProduto {get; set;}
    }

    public class QuartoDTO {
        @AuraEnabled public String roomId {get; set;}
        @AuraEnabled public List<TarifaDTO> tarifas {get; set;}
    }

    public class TarifaDTO {
        @AuraEnabled public Integer quantidade {get; set;}
        @AuraEnabled public String classificacao {get; set;}
        @AuraEnabled public Decimal TotalAfterTax {get; set;}
        @AuraEnabled public String ratePlanId {get; set;}
    }
}