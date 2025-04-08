@isTest
public with sharing class InformativosDaHotelariaUseCaseTest {

    @TestSetup
    static void makeData() {

        Administracao_Hotelaria__c cidade = SincronizarHotelariaUseCaseFixtures.criarCidade('São Paulo');
        insert cidade;

        Administracao_Hotelaria__c hotel = SincronizarHotelariaUseCaseFixtures.criarHotel('Palácio Tangará', cidade.Id);        
        insert hotel;

        ItensHotelaria__c informativo = new ItensHotelaria__c();        
        informativo.RecordTypeId = Schema.SObjectType.ItensHotelaria__c
            .getRecordTypeInfosByDeveloperName()
            .get('Informativo')
            .getRecordTypeId();
        informativo.Hotel__c = hotel.Id;
        informativo.Data_de_inicio_do_informativo__c = System.today();
        informativo.Data_de_termino_do_informativo__c = System.today().addDays(10);
        informativo.Informativo__c = 'Teste informativo';
        insert informativo;
    }

    @isTest
    static void obterInformativosParaExibirTest() {

        String hotelCode = [
            SELECT Id_do_hotel_Omnibees__c 
            FROM Administracao_Hotelaria__c
            WHERE RecordType.Name = 'Hotéis' 
            LIMIT 1][0].Id_do_hotel_Omnibees__c;

        List<String> informativosParaExibir = InformativosDaHotelariaUseCase.obterInformativosParaExibir(hotelCode);

        Assert.areEqual('Teste informativo', informativosParaExibir[0]);
    }
}