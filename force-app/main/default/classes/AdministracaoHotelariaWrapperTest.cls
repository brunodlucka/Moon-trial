@isTest
public class AdministracaoHotelariaWrapperTest {
	@testSetup
    static void criarDados() {
        Administracao_Hotelaria__c admHotelaria = new Administracao_Hotelaria__c();
        admHotelaria.Ativo__c = true;
        admHotelaria.Cidade_Omnibees__c = 'Sao Paulo';
        admHotelaria.Pais_Omnibees__c = 'Brasil';
        admHotelaria.Estado_Omnibees__c = 'Sao Paulo';
        admHotelaria.Id_da_cidade_Omnibees__c = '123456';
        admHotelaria.Id_do_estado_Omnibees__c = '78910';
        admHotelaria.Id_do_pais_Omnibees__c = '40';
        admHotelaria.Hotel_Omnibees__c = 'Hotel Majestoso';
        admHotelaria.Descricao_do_hotel_Omnibees__c = 'Hotel Bom';
        admHotelaria.Id_do_hotel_Omnibees__c = '1234';
        insert admHotelaria;
    }
    
    @isTest
    static void obterNomeDoHotelTest() {
        Administracao_Hotelaria__c hotel = [SELECT ID,
                                           	Hotel_Omnibees__c
                                            FROM Administracao_Hotelaria__c];
        
        AdministracaoHotelariaWrapper wrapper = new AdministracaoHotelariaWrapper(hotel);
		System.assertEquals('Hotel Majestoso', wrapper.obterNomeDoHotel());
    }
    
    @isTest
    static void obterCidadeDoHotelTest() {
        Administracao_Hotelaria__c hotel = [SELECT ID,
                                           	Hotel_Omnibees__c,
											Localizacao__r.Cidade_Omnibees__c
                                            FROM Administracao_Hotelaria__c];
        
        AdministracaoHotelariaWrapper wrapper = new AdministracaoHotelariaWrapper(hotel);
		System.assertEquals(null, wrapper.obterCidadeDoHotel());
    }
    
    @isTest
    static void obterEstadoDoHotelTest() {
        Administracao_Hotelaria__c hotel = [SELECT ID,
                                           	Hotel_Omnibees__c,
											Localizacao__r.Sigla_do_estado_Omnibees__c
                                            FROM Administracao_Hotelaria__c];
        
        AdministracaoHotelariaWrapper wrapper = new AdministracaoHotelariaWrapper(hotel);
		System.assertEquals(null, wrapper.obterEstadoDoHotel());
    }
    
    @isTest
    static void obterPaisDoHotelTest() {
        Administracao_Hotelaria__c hotel = [SELECT ID,
                                           	Localizacao__r.Pais_Omnibees__c
                                            FROM Administracao_Hotelaria__c];
        
        AdministracaoHotelariaWrapper wrapper = new AdministracaoHotelariaWrapper(hotel);
		System.assertEquals(null, wrapper.obterPaisDoHotel());
    }
    
    @isTest
    static void obterDescricaoDoHotelTest() {
        Administracao_Hotelaria__c hotel = [SELECT ID,
                                           	Descricao_do_hotel_Omnibees__c
                                            FROM Administracao_Hotelaria__c];
        
        AdministracaoHotelariaWrapper wrapper = new AdministracaoHotelariaWrapper(hotel);
		System.assertEquals('Hotel Bom', wrapper.obterDescricaoDoHotel());
    }
    
    @isTest
    static void obterCodigoDoHotelTest() {
        Administracao_Hotelaria__c hotel = [SELECT ID,
                                           	Id_do_hotel_Omnibees__c
                                            FROM Administracao_Hotelaria__c];
        
        AdministracaoHotelariaWrapper wrapper = new AdministracaoHotelariaWrapper(hotel);
		System.assertEquals('1234', wrapper.obterCodigoDoHotel());
    }
}