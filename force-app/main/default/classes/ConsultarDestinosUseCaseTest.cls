@isTest
public class ConsultarDestinosUseCaseTest {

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

        ConsultarDestinosUseCase.DetalhesSinonimosDTO retorno = new ConsultarDestinosUseCase().consultarSinonimos('Hotel');

        System.assert(!retorno.destinos.isEmpty(), 'Não deveria o retorno de destino estar nulo');
        System.assertEquals(1, retorno.destinos.size(), 'Deveria ter um hotel');
    }

    @isTest
    public static void consultarDestinosPorCidadesTest(){

        ConsultarDestinosUseCase.DetalhesSinonimosDTO retorno = new ConsultarDestinosUseCase().consultarSinonimos('sao');

        System.assert(!retorno.destinos.isEmpty(), 'Não deveria o retorno de destino estar nulo');
        System.assertEquals(1, retorno.destinos.size(), 'Deveria ter um hotel');
    }


}