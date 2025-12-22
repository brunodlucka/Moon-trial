public without sharing class BatchDisparoEmailCancelamentoGratuito implements Database.Batchable<SObject>, Database.Stateful{
        private  List<Id> resgateIds = new List<Id>();

        global Database.QueryLocator start(Database.BatchableContext bc){

            Date hojeMaisDoisDias = Date.today().addDays(2);

            return Database.getQueryLocator([
                SELECT Id
                FROM Resgate__c
                WHERE Status__c = 'Confirmado'
                AND Data_Cancelamento_Gratis__c =: hojeMaisDoisDias
                AND RecordType.Name = 'Reserva Clube Montreal'
                AND EmailRecebido = FALSE //criar um campo de controle para verificar quais clientes já receberam o email
            ]);
        }

        global void execute(Database.BatchableContext bc, List<Resgate__c> scope){
            Set<Id> contasId = new Set<Id>();
            
            for (Resgate__c resgate : scope) {
                resgateIds.add(resgate.Id);
                contasId.add(resgate.Conta__c);         
            }

            Id emailTemplateId = '123';//inserir o Id do template de email | custom label
            Id orgWideEmailId = '456';//inserir o Id do orgWideEmail | custom label
            Id whatId = null;

            EmailDisparoService.enviarEmailsIndividuais(
                resgateIds,
                emailTemplateId,
                orgWideEmailId,
                whatId
            );
        }

        global void finish(Database.BatchableContext bc){
             
        } 
    }