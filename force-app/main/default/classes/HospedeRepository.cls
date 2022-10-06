public class HospedeRepository extends  AbstractRepository {
    public void inserir (Hospede__c hospede) {
        insert hospede;
    }

    public void inserir (List<Hospede__c> hospedes) {
        insert hospedes;
    }

    public List<Hospede__c> obterPor(Id resgateId) {
        return [SELECT Id,
                        Name,
                        Tipo__c,
                        Idade__c,
                        Data_de_Nascimento__c,
                        CPF__c,
                        Quarto__c,
                        Item_de_resgate__c,
                        Resgate__c
                FROM Hospede__c WHERE Resgate__c =: resgateId];
    }

    public List<Hospede__c> obterPor(Set<Id> itensDeResgateIds) {
        return [SELECT Id,
                        Name,
                        Tipo__c,
                        Idade__c,
                        Quarto__c,
                        Item_de_resgate__c,
                        Resgate__c
                FROM Hospede__c WHERE Item_de_resgate__c IN: itensDeResgateIds];
    }
    
    //Bloco teste Max
    public List<Hospede__c> obterPor(Id resgateId, List<String> nomeHospedes) {
        return [SELECT Id,
                        Name,
                        Tipo__c,
                        Idade__c,
                        Quarto__c,
                        Item_de_resgate__c,
                        Resgate__c
                FROM Hospede__c WHERE Name Like :nomeHospedes AND Resgate__c =: resgateId];
    }
}