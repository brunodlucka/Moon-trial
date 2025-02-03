/**
 * Controller utilizada para realizar conversão de Lead automático, executada pelo SubFlow LeadSubflowConversaoAutomaticaDoLead.
 * Finalidade: Realizar a conversão do Lead para Oportunidade, Conta e Contato utilizando a action standard LeadConvert.
 * Autor: Leonardo Barão
 * Data: 28/06/2024
 */
global class LeadConverterController {
    @InvocableMethod 
    public static List<String> converterLead(List<FlowInputs> inputs) {
        try {
            FlowInputs input = inputs.get(0);

            Database.LeadConvert lc = new Database.LeadConvert();
            lc.setLeadId(input.lead.Id);
            lc.setConvertedStatus(LeadPickListsValues.STATUS_OPORTUNIDADE_CRIADA);

            if (input.contato?.AccountId != null) { lc.setAccountId(input.contato.AccountId); }
            if (input.contato?.Id != null) { lc.setContactId(input.contato.Id); }
            if (String.valueOf(input.lead.OwnerId).startsWith('00G')) { lc.setOwnerId(UserInfo.getUserId()); }
            
            Database.LeadConvertResult lcr = Database.convertLead(lc);
            
            if (String.isNotEmpty(lcr.getOpportunityId())) {
                Opportunity opGerada = new Opportunity(
                    Id = lcr.getOpportunityId(),
                    Lead__c = input.lead.Id
                );
                update opGerada;
            }
        } catch (Exception e) {
            System.debug('Exception msg: ' + e.getMessage());
            System.debug('Exception stackTrace: ' + e.getStackTraceString());
            return new List<String> { e.getMessage() };
        }

        return null;
    }

    global class FlowInputs {
        @InvocableVariable(label = 'Registro de Lead' required = true)
        public Lead lead;
        
        @InvocableVariable(label = 'Registro do Contato')
        public Contact contato;
    }
}