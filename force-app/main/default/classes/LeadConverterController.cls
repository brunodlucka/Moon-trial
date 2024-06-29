/**
 * Controller utilizada para realizar conversão de Lead automático, executada pelo SubFlow LeadSubflowConversaoAutomaticaDoLead.
 * Finalidade: Realizar a conversão do Lead para Oportunidade, Conta e Contato utilizando a action standard LeadConvert.
 * Autor: Leonardo Barão
 * Data: 28/06/2024
 */
global class LeadConverterController {
    @InvocableMethod 
    public static void converterLead(List<FlowInputs> inputs) {
        try {
            FlowInputs input = inputs.get(0);

            Database.LeadConvert lc = new Database.LeadConvert();
            lc.setLeadId(input.lead.Id);
            lc.setConvertedStatus(LeadPickListsValues.STATUS_FECHADO_CONVERTIDO);

            if (input.contato?.AccountId != null) { lc.setAccountId(input.contato.AccountId); }
            if (input.contato?.Id != null) { lc.setContactId(input.contato.Id); }
            if (input.ownerId != null) { lc.setOwnerId(input.ownerId); }
            
            Database.LeadConvertResult lcr = Database.convertLead(lc);
        } catch (Exception e) {
            new Log().excecao(e);
        }
    }

    global class FlowInputs {
        @InvocableVariable(label = 'Registro de Lead' required = true)
        public Lead lead;
        
        @InvocableVariable(label = 'Registro do Contato')
        public Contact contato;       

        @InvocableVariable(label = 'Id do proprietário')
        public Id ownerId;
    }
}