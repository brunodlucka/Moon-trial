/*
    Classe de teste: BatchDisparoEmailCancelamentGratuitoTest.cls
*/

global without sharing class BatchDisparoEmailCancelamentoGratuito implements Database.Batchable<SObject>, Schedulable{
    private  List<Id> resgateIds = new List<Id>();
    public Id emailTemplateId;
    public Id orgwideEmailAddressId;
    public ResgateRepository resgateRepo;

    public BatchDisparoEmailCancelamentoGratuito(){

        String remetente = ConfiguracaoEmpresaUtils.obterRemetente();

        List<OrgWideEmailAddress> emailRemetenteId = [SELECT Id FROM OrgWideEmailAddress WHERE Address = :remetente];

        this.emailTemplateId = [SELECT Id FROM EmailTemplate WHERE DeveloperName = 'EmailParaAvisoCancelamentoGratuito' LIMIT 1].Id;
        if (emailRemetenteId.size() > 0) {
            this.orgwideEmailAddressId = emailRemetenteId[0]?.Id;
        }
        
        this.resgateRepo = new ResgateRepository();
    }

    public void execute(SchedulableContext ctx) {
        Database.executeBatch(new BatchDisparoEmailCancelamentoGratuito());
    }

    global Database.QueryLocator start(Database.BatchableContext bc){

        Date hojeMaisDoisDias = Date.today().addDays(2);
       
        return Database.getQueryLocator([
            SELECT Id, Status__c, Data_Cancelamento_Gratis__c, EmailCancelamentoGratisEnviado__c, Conta__c
            FROM Resgate__c
            WHERE Status__c =: ResgatePickListsValues.CONFIRMADO
            AND Data_Cancelamento_Gratis__c =: hojeMaisDoisDias
            AND RecordType.Id =: ResgateTipoDeRegistro.RESERVA
            AND EmailCancelamentoGratisEnviado__c = false
        ]);
    }

    global void execute(Database.BatchableContext bc, List<Resgate__c> scope){
        Set<Id> contasId = new Set<Id>();
        
        for (Resgate__c resgate : scope) {
            resgateIds.add(resgate.Id);
            contasId.add(resgate.Conta__c);         
        }

        Map<String, Contact> contaContatoMap = new Map<String, Contact>();
        contaContatoMap = new ContactRepository().obterMapPorIdsConta(contasId);

        Boolean sucessoNoEnvio = new Email().enviarEmailsEmMassa(scope, emailTemplateId, orgwideEmailAddressId, contaContatoMap);

        if (sucessoNoEnvio) {
           resgateRepo.atualizar(scope);
        }
    }

    global void finish(Database.BatchableContext bc){
            
    } 
}