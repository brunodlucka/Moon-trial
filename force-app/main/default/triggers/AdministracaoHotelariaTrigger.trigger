trigger AdministracaoHotelariaTrigger on Administracao_Hotelaria__c (after insert) {
    if (!TriggerSupport.administracaoHotelariaTriggerAtivada()) {
        return;
    }
    
    AdministracaoHotelariaTriggerHandler administracaoHotelariaTriggerHandler = new AdministracaoHotelariaTriggerHandler();

    if (Trigger.isInsert) {
        if (Trigger.isAfter) {
            administracaoHotelariaTriggerHandler.onAfterInsert(Trigger.New);
        }
    }
}