public class HospedeRepository {
    public void inserir (Hospede__c hospede) {
        insert hospede;
    }

    public void inserir (List<Hospede__c> hospedes) {
        insert hospedes;
    }
}