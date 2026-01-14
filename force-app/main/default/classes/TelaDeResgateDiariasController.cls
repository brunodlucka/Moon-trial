public without sharing class TelaDeResgateDiariasController {

    @AuraEnabled
    public static Output obterAssinaturasAtivas(String idCaso, Date checkin, Date checkout)
    {
        try {            
            Id contaId = obterIdDaConta(idCaso);

            List<SBQQ__Subscription__c> listaAssinaturasAtivas = new SubscriptionRepository().obterPorAccountIdCheckinEAtivosReservadosDoResgate(contaId, checkin, null);
            
            Output output = new Output();
            output.dtProximoVencimento = obterDataProximoVencimentoCliente(contaId, checkin);
            output.qtdNoites = checkin.daysBetween(checkout);
            
            output.dtCheckIn = checkin;
            output.dtCheckInFormatada = fmt(checkin.day())+'/'+fmt(checkin.month())+'/'+checkin.year();
            output.dtCheckOut = checkout;
            output.dtCheckOutFormatada = fmt(checkout.day())+'/'+fmt(checkout.month())+'/'+checkout.year();
            
            output.converterDa(listaAssinaturasAtivas);
            return output;
        } catch (Exception e) {
            new Log().excecao(e);
            throw new AuraHandledException(e.getMessage());
        }
    }
    public static String fmt(Integer val){
        return val.toString().leftPad(2, '0');
    }

    @AuraEnabled
    public static List<HospedesDaConta> obterHospedesNaConta(Id caseId){
        try {
            Map<String, Hospede__c> melhoresPorNome = new Map<String, Hospede__c>();
            List<HospedesDaConta> hdcs = new List<HospedesDaConta>();

            Id accountId = [SELECT Id,AccountId FROM Case WHERE Id = :caseId].AccountId;
            List<Hospede__c> hospedes = [SELECT Id,Name,CPF__c,Data_de_Nascimento__c, Telefone_Contato__c 
                FROM Hospede__c WHERE Resgate__r.Caso__r.AccountId = :accountId
            ];

            for (Hospede__c h : hospedes) {
                Integer pontuacao = 0;
                if (String.isNotBlank(h.CPF__c)) pontuacao++;
                if (h.Data_de_Nascimento__c != null) pontuacao++;
                if (String.isNotBlank(h.Telefone_Contato__c)) pontuacao++;

                if (!melhoresPorNome.containsKey(h.Name)) {
                    melhoresPorNome.put(h.Name, h);
                } else {
                    Hospede__c atual = melhoresPorNome.get(h.Name);

                    Integer pontuacaoAtual = 0;
                    if (String.isNotBlank(atual.CPF__c)) pontuacaoAtual++;
                    if (atual.Data_de_Nascimento__c != null) pontuacaoAtual++;
                    if (String.isNotBlank(atual.Telefone_Contato__c)) pontuacaoAtual++;

                    if (pontuacao > pontuacaoAtual) {
                        melhoresPorNome.put(h.Name, h);
                    }
                }
            }
            for(Hospede__c h: melhoresPorNome.values()){
                HospedesDaConta hdc = new HospedesDaConta();
                hdc.ContactId = h.Id;
                hdc.Cpf = h.CPF__c != null ? h.CPF__c : '';
                hdc.DataNascimento = h.Data_de_Nascimento__c != null ? String.valueOf(h.Data_de_Nascimento__c) : '';
                hdc.Name = h.Name != null ? h.Name : '';
                hdc.TelefoneContato = h.Telefone_Contato__c != null ? h.Telefone_Contato__c : '';
                hdcs.add(hdc);
            }
            System.debug(hdcs);
            System.debug(caseId);
            
            return hdcs;

        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }

    private static Date obterDataProximoVencimentoCliente(Id contaId, Date checkin) {
        /**
         * Feature 7578 - Essa informação é exclusiva para realizar o complemento da reserva
         * A data do próximo vencimento do cliente só será retornada se for maior que a data atual e menor que a data de checkin.
         * Autor: Leonardo Barão
         * Data: 24/07/2024
        */        
        Account conta = new AccountRepository().obterPorId(contaId);

        if (String.isNotEmpty(conta.Id_Assinatura_Vindi__c)) {
            AssinaturaVindiCallout.SubscriptionResponse subResponse = new AssinaturaVindiCallout().obterAssinatura(conta.Id_Assinatura_Vindi__c);
            Date dtProximoVencimento = subResponse?.subscription?.obterDataVencimentoFormatada() ?? null;
            
            return dtProximoVencimento != null && dtProximoVencimento > Date.today() ? dtProximoVencimento : null;
        }

        return null;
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
        @AuraEnabled public Date dtProximoVencimento {get;set;}
        @AuraEnabled public Integer qtdNoites {get;set;}
        @AuraEnabled public Date dtCheckIn {get;set;}
        @AuraEnabled public Date dtCheckOut {get;set;}
        @AuraEnabled public String dtCheckInFormatada {get;set;}
        @AuraEnabled public String dtCheckOutFormatada {get;set;}

        public Output() {
            this.listaAssinaturas = new List<AssinaturaDTO>();
        }

        public void converterDa(List<SBQQ__Subscription__c> assinaturasAtivas) {

            for (SBQQ__Subscription__c assinatura : assinaturasAtivas) {
                if (assinatura.SBQQ__CoveredAssets__r.size() == 0) {
                    continue;
                }

                String corEstilo;
                String vigencia = assinatura.Vigencia__c.toUpperCase();

                switch on vigencia {
                    when 'FUTURA' {
                        corEstilo = 'amarelo';
                    }
                    when 'RENOVADA' {
                        corEstilo = 'vermelho';
                    }
                    when 'VIGENTE \'(NÃO RENOVÁVEL\')', 'VIGENTE' {
                        corEstilo = 'verde';
                    }
                }

                AssinaturaDTO assinaturaDTO = new AssinaturaDTO();
                assinaturaDTO.nomeAssinatura = assinatura.Name;
                assinaturaDTO.status = assinatura.Vigencia__c;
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
                assinaturaDTO.estiloClasse = 'slds-truncate slds-text-align_center ' + corEstilo;
                this.listaAssinaturas.add(assinaturaDTO);
            }
        }
    }

    public class HospedesDaConta {
        @AuraEnabled public String Name { get; set; }
        @AuraEnabled public String DataNascimento { get; set; }
        @AuraEnabled public String Cpf { get; set; }
        @AuraEnabled public String TelefoneContato { get; set; }
        @AuraEnabled public String ContactId { get; set; }
    }

    public class AssinaturaDTO {
        @AuraEnabled public String id {get; set;}
        @AuraEnabled public String nomeAssinatura {get; set;}
        @AuraEnabled public String status {get; set;}
        @AuraEnabled public String nomeProduto {get; set;}
        @AuraEnabled public Integer diariasDisponiveis {get; set;}
        @AuraEnabled public Integer diariasSelecionadas {get; set;}
        @AuraEnabled public String dataInicial {get; set;}
        @AuraEnabled public String dataFinal {get; set;}
        @AuraEnabled public String idBotaoSomar {get; set;}
        @AuraEnabled public String idBotaoDiminuir {get; set;}
        @AuraEnabled public Integer totalDiariasNecessarias {get; set;}
        @AuraEnabled public Decimal valorMaximoProduto {get; set;}
        @AuraEnabled public String estiloClasse {get; set;}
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