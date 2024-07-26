@IsTest
public class AdministracaoHotelariaTriggerHandlerTest {
    private static List<Sinonimo__c> obterSinonimos () {
        return [SELECT Id FROM Sinonimo__c];
    }

    private static void inserirConfiguracaoDeAdministracaoHotelariaTrigger () {
        TriggerFlow__c configuracao = new TriggerFlow__c();

        configuracao.Administracao_Hotelaria_Trigger__c = true;

        insert configuracao;
    }
    
    @TestSetup
    static void configurar () {
        inserirConfiguracaoDeAdministracaoHotelariaTrigger();
    }

    @IsTest
    public static void deveCriarSinonimoAoInserirAdministracaoHotelaria () {
        Administracao_Hotelaria__c cidade = SincronizarHotelariaUseCaseFixtures.criarCidade('São Paulo');

        insert cidade;

        Administracao_Hotelaria__c hotel = SincronizarHotelariaUseCaseFixtures.criarHotel('Palácio Tangará', cidade.Id);
        
        insert hotel;

        List<Sinonimo__c> sinonimos = obterSinonimos();

        System.assertEquals(2, sinonimos.size());
    }

    @isTest 
    public static void atualizarCidadeTest(){

        Administracao_Hotelaria__c cidadeSP = SincronizarHotelariaUseCaseFixtures.criarCidade('São Paulo');
        insert cidadeSP;

        Administracao_Hotelaria__c cidadeCWB = SincronizarHotelariaUseCaseFixtures.criarCidade('Curitiba');
        insert cidadeCWB;

        Administracao_Hotelaria__c hotel = SincronizarHotelariaUseCaseFixtures.criarHotel('Palácio Tangará', cidadeSP.Id);
        insert hotel;

        Test.startTest();
            hotel.Localizacao__c = cidadeCWB.Id;
            update hotel;
        Test.stopTest();

        System.assertEquals(hotel.Localizacao__c, cidadeCWB.Id);
    }
}