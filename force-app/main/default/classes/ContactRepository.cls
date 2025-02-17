public class ContactRepository extends AbstractRepository {

    public Contact obterContatoPrincipalDa(Account conta) {
        List<Contact> contatos = [SELECT Id,
                                LastName,
                                FirstName,
                                MailingStreet, 
                                MobilePhone,
                                MailingCity,
                                MailingState,
                                MailingPostalCode,
                                Email
                        FROM Contact
                        WHERE AccountId = : conta.Id
                        AND Principal__c =: true];

        if(contatos.size() > 0)
            return contatos.get(0);

        return null;
    }

    // Bloco Adicionado por Maximiliano Alvarenga
    // 16/09/2022
    public Contact obterContatoPrincipalDa(Id idConta) {
        List<Contact> contatos = [SELECT Id,
                                LastName,
                                FirstName,
                                MailingStreet, 
                                MobilePhone,
                                MailingCity,
                                MailingState,
                                MailingPostalCode,
                                Email,
                                Account.Name
                        FROM Contact
                        WHERE AccountId = : idConta
                        AND Principal__c =: true];

        if(contatos.size() > 0)
            return contatos.get(0);

        return null;
    }

    public Map<String, Contact> obterMapPorIdsConta(Set<Id> contasIds) {

        Map<String, Contact> contactMap = new Map<String, Contact>();
        List<Contact> contactList = [SELECT AccountId, Id FROM Contact WHERE AccountId IN :contasIds AND Principal__c = true];

        for(Contact contact : contactList){
            contactMap.put(contact.AccountId, contact);
        }

        if(contactMap.size() > 0) return contactMap;
        return null;
    }
    
    public Contact obterPor(String cpf) {
        List<Contact> contatos = [SELECT Id,
                                LastName,
                                FirstName,
                                Email,
                                CPF__c,
                                RecordTypeId,
                                AccountId,
                                MobilePhone
                        FROM Contact
                        WHERE CPF__c =: cpf];

        if(contatos.size() > 0)
            return contatos.get(0);

        return null;
    }

    public List<Contact> obterPorIds(List<Id> contactIds) {
        List<Contact> contatos = [SELECT Id,
                                LastName,
                                FirstName,  
                                Email,
                                CPF__c,
                                RecordTypeId,
                                AccountId
                        FROM Contact
                        WHERE Id IN : contactIds];
        if(contatos.size() > 0)
            return contatos;
        return null;
    }

/*
    public Map<Id, List<Contact>> obterPorEmail(set<String> emails) {
        Map<Id, List<Contact>> mapContatos = new Map<Id, List<Contact>>();
        for(Contact contato: [SELECT Id,
                    LastName,
                    FirstName,  
                    Email,
                    CPF__c,
                    RecordTypeId,
                    AccountId
                FROM Contact
                WHERE Email IN : emails]){
                    if(mapContatos.containsKey(contato.AccountId)){
                        mapContatos.get(contato.AccountId).add(contato);
                    }else{
                        mapContatos.put(contato.AccountId, new List<Contact>{contato});
                    }
                }
                return mapContatos;
    }
    */
    public List<Contact> obterPorEmail(set<String> emails) {
        return [SELECT Id,
                LastName,
                FirstName,  
                Email,
                CPF__c,
                Principal__c,
                RecordTypeId,
                AccountId
            FROM Contact
            WHERE Email IN : emails];
    }
}