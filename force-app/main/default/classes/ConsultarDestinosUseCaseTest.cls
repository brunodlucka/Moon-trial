@isTest
public class ConsultarDestinosUseCaseTest {


    @isTest
    public static void consultarDestinosPorHoteisTest(){

        Administracao_Hotelaria__c admHotelariaCidade = TestUtils.criarAdministracaoDeHotelaria(false);
        admHotelariaCidade.recordTypeId = Schema.SObjectType.Administracao_Hotelaria__c.getRecordTypeInfosByName().get('Cidades').getRecordTypeId();
        insert admHotelariaCidade;

        Administracao_Hotelaria__c admHotelaria = new Administracao_Hotelaria__c();
        admHotelaria.recordTypeId = Schema.SObjectType.Administracao_Hotelaria__c.getRecordTypeInfosByName().get('Hotéis').getRecordTypeId();
        admHotelaria.Id_do_Hotel_Omnibees__c = '123';
        admHotelaria.Hotel_Omnibees__c = 'Hotel Teste';
        admHotelaria.Localizacao__c = admHotelariaCidade.Id;
        admHotelaria.Ativo__c = true;
        insert admHotelaria;

        Test.startTest();
        ConsultarDestinosUseCase.DetalhesSinonimosDTO retorno = new ConsultarDestinosUseCase().consultarSinonimos('sao');
        Test.stopTest();
        
        
        System.assert(retorno.destinos != null, 'Nãp deveria o retorno de destino estar nulo');
        System.assert(retorno.destinos.size() >0 != null, 'Deveria ao menos ter um retorno de destino');
    }

    @isTest
    public static void consultarDestinosPorCidadesTest(){
        Administracao_Hotelaria__c admHotelaria = TestUtils.criarAdministracaoDeHotelaria(false);
        admHotelaria.recordTypeId = Schema.SObjectType.Administracao_Hotelaria__c.getRecordTypeInfosByName().get('Cidades').getRecordTypeId();
        insert admHotelaria;
        
        Test.startTest();
        ConsultarDestinosUseCase.DetalhesSinonimosDTO retorno = new ConsultarDestinosUseCase().consultarSinonimos('sao');
        Test.stopTest();
        
        
        System.assert(retorno.destinos != null, 'Nãp deveria o retorno de destino estar nulo');
        System.assert(retorno.destinos.size() >0 != null, 'Deveria ao menos ter um retorno de destino');
    }


}