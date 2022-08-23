public class SinonimoTriggerHandler {
    
    public Map<Id, Sinonimo__c> oldRecordMap;
    public List<Sinonimo__c> newRecordList;
    public List<Sinonimo__c> oldRecordList;

    public SinonimoTriggerHandler() {
        this.oldRecordMap = new Map<Id, Sinonimo__c>();
        this.newRecordList = new List<Sinonimo__c>();
        this.oldRecordList = new List<Sinonimo__c>();
    }

    public void onBeforeDelete() {
        new SinonimoValidation().bloquearExclusaoDeTodosSinonimosDeUmaAdmHotelaria(this.oldRecordList);
    }

    public void onBeforeCreate() {
        new SinonimoValidation().validarDuplicidadeDeSinonimoPrincipal(this.newRecordList);
    }
}