@IsTest
public class HospedeRepositoryTest {
    @IsTest
    public static void deveInserirHospede () {
        Hospede__c hospede = new Hospede__c();

        HospedeRepository hospedeRepository = new HospedeRepository();

        Test.startTest();

        hospedeRepository.inserir(hospede);

        Test.stopTest();

        System.assertNotEquals(null, hospede.Id);
    }

    @IsTest
    public static void deveInserirHospedes () {
        List<Hospede__c> hospedes = new List<Hospede__c> {
            new Hospede__c(),
            new Hospede__c(),
            new Hospede__c()
        };

        HospedeRepository hospedeRepository = new HospedeRepository();

        Test.startTest();

        hospedeRepository.inserir(hospedes);

        Test.stopTest();

        for (Hospede__c hospede : hospedes) {
            System.assertNotEquals(null, hospede.Id);
        }
    }
}