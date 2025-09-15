public without sharing class LogTriggerHandler {

    public Map<Id, Log__c> oldRecordMap;
    public List<Log__c> newRecordList;

    public Map<String, Integer> tipoLimiteMap;
    public final String MARCACAO_RESERVA = 'callout:Omnibees/api/Pull/SendHotelRes';

    public LogTriggerHandler() {
        this.oldRecordMap = new Map<Id, Log__c>();
        this.newRecordList = new List<Log__c>();

        this.tipoLimiteMap = new Map<String, Integer>();
    }

    public void onBeforeInsert() {

        try {
            preencherMapDeLimite();

            Map<String, Schema.RecordTypeInfo> tipoDeRegistroPorNome = Schema.SObjectType.Log__c.getRecordTypeInfosByDeveloperName();
            Id GERAL = tipoDeRegistroPorNome.get('Geral').getRecordTypeId();

            for (Log__c log : newRecordList) {
                if(log.Tipo__c == null || log.Tipo__c == 'BackUp') continue;
                log.DataDeValidade__c = Date.Today().addDays(obterLimite(log.Tipo__c, log.Endpoint__c));
                log.RecordTypeId = GERAL;
            }
        } catch (Exception ex) { System.Debug('[ERROR] - [LogTriggerHandler] - Message: ' + ex.getMessage()); }
        
    }

    public void preencherMapDeLimite(){
        List<LimiteArmazenamentoLog__mdt> limitesList = [SELECT Id, MasterLabel, LimiteEmDias__c FROM LimiteArmazenamentoLog__mdt];

        for (LimiteArmazenamentoLog__mdt limite : limitesList) {
            this.tipoLimiteMap.put(limite.MasterLabel, Integer.ValueOf(limite.LimiteEmDias__c));
        }
    }

    public Integer obterLimite(String tipo, String endpoint){

        if(tipo == 'Integração Omnibees' && endpoint == this.MARCACAO_RESERVA){
            return this.tipoLimiteMap.get('Marcação de Reserva');
        }

        if(this.tipoLimiteMap.containsKey(tipo)) return this.tipoLimiteMap.get(tipo);

        return this.tipoLimiteMap.get('Padrão');
    }

    //Para novos métodos seguir o padrão onAfterInsert(), onBeforeUpdate(), onAfterUpdate() etc.
    
}