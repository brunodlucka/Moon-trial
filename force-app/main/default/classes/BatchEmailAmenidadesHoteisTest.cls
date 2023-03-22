/* ---------------------------------------------------------------------------
* Autor....: Guilherme Kaiser - Deloitte
* Data.....: 30/09/2022
* Objetivo.: Testar clase BatchEmailAmenidadesHoteis
* OS 217125 - Omnibees - Sincronização de Hotéis SAP
*  ---------------------------------------------------------------------------
*/
@isTest
public class BatchEmailAmenidadesHoteisTest {

    @testSetup
    static void setup(){

         Administracao_Hotelaria__c pais = AdministracaoHotelariaRepositoryFixtures.criarPais('Brasil');
        System.assert(pais != null);
        System.assertEquals(pais.Ativo__c,true);
        System.assertEquals(pais.Id_do_pais_Omnibees__c, '810416');
        insert pais;

        Administracao_Hotelaria__c estado = AdministracaoHotelariaRepositoryFixtures.criarEstado('São Paulo', pais.Id);
        System.assert(estado != null);
        insert estado;

        Administracao_Hotelaria__c cidade = AdministracaoHotelariaRepositoryFixtures.criarCidade('Paraíso', estado.Id);
        System.assert(cidade != null);
        insert cidade;

        Administracao_Hotelaria__c hotel = AdministracaoHotelariaRepositoryFixtures.criarHotel('Ibis Budget', cidade.Id);
        System.assert(hotel != null);
        insert hotel;

        // inserir o custom Settings do serviço
        Request_Parameters__c request = new Request_Parameters__c ();
        request.Name = 'ObterDescricaoDeHoteisOmnibees';
        request.Endpoint__c = '/api/Pull/GetHotelDescriptiveInfo';
        request.Content_Type__c = 'application/json';
        request.Method__c = 'POST';
        request.TimeOut__c = 120000;
        request.Named_Credential__c = 'Omnibees';
        insert request;

    }

    @isTest
    static void BatchEmailAmenidadesHoteisTest(){

        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('ObterDescricaoDeHoteisOmnibeesResource');
        Test.setMock(HttpCalloutMock.class, mock);

        Administracao_Hotelaria__c hotel = [SELECT Rede_do_hotel_Omnibees__c, Amenidades__c, Email_Hotel_Omnibees__c FROM Administracao_Hotelaria__c WHERE RecordTypeId =: AdministracaoHotelariaTipoDeRegistro.HOTEIS LIMIT 1];
        Assert.isNull(hotel.Rede_do_hotel_Omnibees__c);
        Assert.isNull(hotel.Email_Hotel_Omnibees__c);

        Test.startTest();
        BatchEmailAmenidadesHoteis teste = new BatchEmailAmenidadesHoteis();
        Id batchId = Database.executeBatch(teste, 4);
        Test.stopTest();

        hotel = [SELECT Rede_do_hotel_Omnibees__c, Amenidades__c, Email_Hotel_Omnibees__c FROM Administracao_Hotelaria__c WHERE RecordTypeId =: AdministracaoHotelariaTipoDeRegistro.HOTEIS LIMIT 1];
        Assert.areEqual('integration.team@omnibees.com', hotel.Email_Hotel_Omnibees__c);
        Assert.areEqual('Omnibees', hotel.Rede_do_hotel_Omnibees__c);
    }
}