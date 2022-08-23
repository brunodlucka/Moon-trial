public class TriggerSupport {
    @testVisible
	private static Boolean enabledTriggerRuntime = true;
    
    private static TriggerFlow__c getInstance() {
        return TriggerFlow__c.getInstance(UserInfo.getProfileId());
    }

    public static Boolean oportunidadeTriggerAtivada () {
        return getInstance().Oportunidade_Trigger__c;
    }

    public static Boolean contaTriggerAtivada () {
        return getInstance().Conta_Trigger__c;
    }

    public static Boolean contratoPaiTriggerAtivada () {
        return getInstance().Contrato_Pai_Trigger__c;
    }

    public static Boolean SBQQQuoteTriggerAtivada () {
        return getInstance().SBQQ_Quote_Trigger__c;
    }

    public static Boolean contratoTriggerAtivada () {
        return getInstance().Contrato_Trigger__c;
    }

    public static Boolean SBQQSubscriptionTriggerAtivada () {
        return getInstance().SBQQ_Subscription_Trigger__c;
    }

    public static Boolean resgateTriggerAtivada () {
        return getInstance().Resgate_Trigger__c;
    }

    public static Boolean casoTriggerAtivada () {
        return getInstance().Caso_Trigger__c;
    }

    public static Boolean resgateDeCreditoTriggerAtivada () {
        return getInstance().Resgate_de_Credito_Trigger__c;
    }

    public static Boolean cartaDeCreditoTriggerAtivada () {
        return executeRutimeCheck(getInstance().Carta_de_Credito_Trigger__c);
    }

    public static Boolean sinonimoTriggerAtivada () {
        return getInstance().Sinonimo_Trigger__c;
    }

    public static Boolean administracaoHotelariaTriggerAtivada () {
        return getInstance().Administracao_Hotelaria_Trigger__c;
    }   
    
    private static Boolean executeRutimeCheck (Boolean triggerEnabled) {
        return !enabledTriggerRuntime ? false : triggerEnabled;
    }

    public static void enableTrigger () {
        enabledTriggerRuntime = true;
    }

    public static void disableTrigger () { 
        enabledTriggerRuntime = false;
    }
}