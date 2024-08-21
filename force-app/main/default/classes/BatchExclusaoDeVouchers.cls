public without sharing class BatchExclusaoDeVouchers implements Database.Batchable<sObject>, Schedulable {
    
    public class BatchExclusaoDeVouchersException extends Exception {}

    private String query;

    public BatchExclusaoDeVouchers(){}

    public BatchExclusaoDeVouchers(String query){
        this.query = query;
    }

    public void execute(SchedulableContext sc) {
        Database.executeBatch(this);       
    }

    public List<ContentDocument> start(Database.BatchableContext bc) {
        List<ContentDocument> contentDocumentLista = new List<ContentDocument>();
        if(this.query != null){
            contentDocumentLista = Database.query(this.query);
        }else{
            contentDocumentLista = [SELECT Id FROM ContentDocument WHERE Title like 'voucher-RES%' AND CreatedDate < YESTERDAY AND CreatedDate >= LAST_N_DAYS:30];
        }
        return contentDocumentLista;
    }

    public void execute(Database.BatchableContext bc, List<ContentDocument> contentDocumentLista){
        Database.delete(contentDocumentLista, false);
    }

    public void finish(Database.BatchableContext bc) {}
}