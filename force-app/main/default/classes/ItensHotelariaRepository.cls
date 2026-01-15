public class ItensHotelariaRepository extends AbstractRepository{

    public List<ItensHotelaria__c> obterPorIds(List<Id> casosIds) {
        return [SELECT Id,
                        Assinatura__r.id,
                        CaseNumber,
                        Assinatura__r.SBQQ__Contract__r.id,
                        AccountId,
                        Assinatura__c,
                        Assinatura_Gerada__c,
                        ContactId,
                        Credito__c,
                        Protocolo__c,
                        Nivel_de_atendimento__c,
                        Tipo_de_atendimento__c,
                        Assunto__c,
                        Status,
                		Assunto__r.Id_externo__c,
                        Categoria__c,
                        RecordTypeId
        FROM ItensHotelaria__c 
        WHERE Id IN: casosIds];
    }
}