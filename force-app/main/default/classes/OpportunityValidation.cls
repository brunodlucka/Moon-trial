/**
 * @Author: Bruno Pereira
 * @Descrição: 
 * @Data:13/10/2021
 */

public class OpportunityValidation {
    public static final String MSGERROR1 = label.msgPreencherCamposNaSecaoDeInformacaoDeCredito;
    public static final String MSGERROR2 = label.msgReprovarPreencherRecusaOuPendencia;
    public static final String MSGERROR3 = label.msgPreencherRecusaOUPendencia;
    public Map<Id, Opportunity> oldRecordMap;
    public List<Opportunity> newRecordList;

    public OpportunityValidation(Map<Id, Opportunity> oldRecordMap, List<Opportunity> newRecordList){
        this.oldRecordMap = oldRecordMap;
        this.newRecordList = newRecordList;
    }

    public void executar() {
        String oldStage;

        for(Opportunity opt: newRecordList) {
            oldStage = oldRecordMap.get(opt.Id).StageName;

            if(analistaAprovouCreditoFluxoDebitoEmConta(opt, oldStage)) {
                if(opt.Parecer_do_Analista__c == null || opt.Carencia__c == null || opt.Limite_de_Credito__c == null || opt.Data_da_Analise__c == null){
                    opt.addError(MSGERROR1);
                }

            }else if(analistaReprovouCreditoFluxoDebitoEmConta(opt, oldStage)) {
                if(motivoRecusaEPendenciaVazios(opt)) {
                    opt.addError(MSGERROR2);
                }else if(motivoRecusaEPendenciaPreenchidos(opt)){
                    opt.addError(MSGERROR3);
                }else if (apenasMotivoRecusaPreenchido(opt)){
                   opt.StageName = OpportunityPickListsValues.FECHADOPERDIDO;
                }else if (apenasMotivoPendenciaPreenchido(opt)) {
                   opt.StageName = OpportunityPickListsValues.PENDENTE;
                   opt.Tipo_de_Pendencia__c = OpportunityPickListsValues.ANALISE_DE_CREDITO;
                }

            }else if(analistaAprovouCreditoCartaoCredito(opt)) {
                if(opt.Parecer_do_Analista__c == null || opt.Carencia__c == null || opt.Limite_de_Credito__c == null || opt.Data_da_Analise__c == null){
                    opt.addError(MSGERROR1);
                }
            }
        }
    }

    public Boolean analistaAprovouCreditoFluxoDebitoEmConta(Opportunity opt, String oldStage) {
        return oldStage == OpportunityPickListsValues.ANALISE_CREDITO && opt.StageName == OpportunityPickListsValues.VALIDACAO_DADOS_BANCARIOS;
    }

    public Boolean analistaReprovouCreditoFluxoDebitoEmConta(Opportunity opt, String oldStage) {
        return oldStage == OpportunityPickListsValues.ANALISE_CREDITO && opt.StageName == OpportunityPickListsValues.FECHADOPERDIDO;
    }

    public Boolean analistaAprovouCreditoCartaoCredito (Opportunity opt) {
        return opt.Ganhar_Opt_Cartao_Credito_via_Aprovacao__c;
    }

    public Boolean motivoRecusaEPendenciaVazios(Opportunity opt) { 
        return opt.Motivo_da_Recusa__c == null && opt.Motivo_da_Pendencia__c == null;
    }

    public Boolean motivoRecusaEPendenciaPreenchidos(Opportunity opt) {
        return opt.Motivo_da_Recusa__c != null && opt.Motivo_da_Pendencia__c != null;
    }

    public Boolean apenasMotivoRecusaPreenchido(Opportunity opt) {
        return opt.Motivo_da_Recusa__c != null && opt.Motivo_da_Pendencia__c == null;
    }

    public Boolean apenasMotivoPendenciaPreenchido(Opportunity opt) {
        return opt.Motivo_da_Recusa__c == null && opt.Motivo_da_Pendencia__c != null;
    }
}