trigger AdministracaoHotelariaTrigger on Administracao_Hotelaria__c (after insert, before update) {
    if (!TriggerSupport.administracaoHotelariaTriggerAtivada()) {
        return;
    }
    
    AdministracaoHotelariaTriggerHandler administracaoHotelariaTriggerHandler = new AdministracaoHotelariaTriggerHandler();

    if (Trigger.isInsert) {
        if (Trigger.isAfter) {
            administracaoHotelariaTriggerHandler.onAfterInsert(Trigger.New);
        }
    }
    if (Trigger.isBefore && Trigger.isUpdate) {
        administracaoHotelariaTriggerHandler.onBeforeUpdate(Trigger.New, Trigger.oldMap);
    }
}