@isTest
public class SinonimoTriggerHandlerTest {

    @TestSetup
    public static void criarDadosTest() {
        TriggerFlow__c checkBoxTrigger = new TriggerFlow__c();
        checkBoxTrigger.Sinonimo_Trigger__c = true;
        upsert checkBoxTrigger;

        Administracao_Hotelaria__c admHotelaria = TestUtils.criarAdministracaoDeHotelaria(true);
        Sinonimo__c sinonimo = TestUtils.criarSinonimo(true, admHotelaria.Id);
    }

    @isTest
    public static void onBeforeDeleteTest() {
        Administracao_Hotelaria__c admHotelaria = [SELECT Id, Name FROM Administracao_Hotelaria__c];

        Sinonimo__c sinonimo = [SELECT Id, Name, Administracao_Hotelaria__c, Sinonimo_Principal__c FROM Sinonimo__c];

        try {
            delete sinonimo;
        } catch (Exception e) {
            System.assert(e.getMessage().contains(SinonimoValidation.MSG_ERRO), 'Deveria impedir a exclusão e exibir esta mensagem');
        }
    }

    @isTest
    public static void onBeforeCreateTest() {
        Administracao_Hotelaria__c admHotelaria = [SELECT Id, Name FROM Administracao_Hotelaria__c];

        Sinonimo__c sinonimo = TestUtils.criarSinonimo(false, admHotelaria.Id);
        sinonimo.Name = 'São Paulo';
        sinonimo.Sinonimo_principal__c = true;

        try {
            insert sinonimo;
        } catch (Exception e) {
            System.assert(e.getMessage().contains(SinonimoValidation.MSG_ERRO2), 'Deveria impedir a criação e exibir esta mensagem');
        }
    }
}