@isTest
public class DestinoControllerTest {

    @TestSetup
    static void criarDados(){
        Administracao_Hotelaria__c admHotelariaCidade = TestUtils.criarAdministracaoDeHotelaria(false);
        admHotelariaCidade.recordTypeId = Schema.SObjectType.Administracao_Hotelaria__c.getRecordTypeInfosByName().get('Cidades').getRecordTypeId();
        insert admHotelariaCidade;

        Sinonimo__c sinonimoCidade = TestUtils.criarSinonimo(true, admHotelariaCidade.Id);

        Administracao_Hotelaria__c admHotelariaHotel = new Administracao_Hotelaria__c();
        admHotelariaHotel.recordTypeId = Schema.SObjectType.Administracao_Hotelaria__c.getRecordTypeInfosByName().get('Hotéis').getRecordTypeId();
        admHotelariaHotel.Id_do_Hotel_Omnibees__c = '123';
        admHotelariaHotel.Hotel_Omnibees__c = 'Hotel Teste';
        admHotelariaHotel.Localizacao__c = admHotelariaCidade.Id;
        admHotelariaHotel.Ativo__c = true;
        insert admHotelariaHotel;

        Sinonimo__c sinonimoHotel = TestUtils.criarSinonimo(false, admHotelariaHotel.Id);
        sinonimoHotel.Name = 'Hotel Teste';
        insert sinonimoHotel;
    }

    @isTest
    public static void consultarDestinosPorHoteisTest(){

        Test.startTest();
        ConsultarDestinosUseCase.DetalhesSinonimosDTO retorno = DestinoController.consultarDestinos('Hotel');
        Test.stopTest();

        System.assert(!retorno.destinos.isEmpty(), 'Não deveria o retorno de destino estar vazio');
    }

    @isTest
    public static void consultarDestinosPorCidadesTest(){

        Test.startTest();
        ConsultarDestinosUseCase.DetalhesSinonimosDTO retorno = DestinoController.consultarDestinos('sao');
        Test.stopTest();

        System.assert(!retorno.destinos.isEmpty(), 'Não deveria o retorno de destino estar vazio');
    }
}