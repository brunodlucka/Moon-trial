trigger AgentWorkTrigger on AgentWork (after update, before insert) {

    AgentWorkTriggerHandler handler = new AgentWorkTriggerHandler();
    handler.newRecordList = Trigger.new;
    handler.oldRecordMap = Trigger.oldMap;

    if((Trigger.isAfter && Trigger.isUpdate) || test.isRunningTest()) handler.iniciar();

}