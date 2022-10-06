@IsTest
public class AdministracaoHotelariaRepositoryFixtures {
    public static Sinonimo__c criarSinonimo (Id idDaAdministracaoHotelaria) {
        Sinonimo__c sinonimo = new Sinonimo__c();

        sinonimo.Ativo__c = true;

        sinonimo.Name = 'São Paulo';     
        sinonimo.Administracao_Hotelaria__c = idDaAdministracaoHotelaria;
        
        return sinonimo;
    }

    public static Administracao_Hotelaria__c criarCidade (String nome, Id idDaLocalizacao) {
        Administracao_Hotelaria__c cidade = new Administracao_Hotelaria__c();

        cidade.Ativo__c = true;
        cidade.Id_da_Cidade_Omnibees__c = '938341';
        cidade.Estado_Omnibees__c = 'São Paulo';
        cidade.Id_do_Estado_Omnibees__c = '391847';
        cidade.Pais_Omnibees__c = 'Brasil';
        cidade.Id_do_Pais_Omnibees__c = '810416';  
        cidade.Localizacao__c = idDaLocalizacao;        
        
        cidade.Cidade_Omnibees__c = nome;
        
        cidade.RecordTypeId = AdministracaoHotelariaTipoDeRegistro.CIDADES;

        return cidade;
    }

    public static Administracao_Hotelaria__c criarEstado (String nome, Id idDaLocalizacao) {
        Administracao_Hotelaria__c estado = new Administracao_Hotelaria__c();

        estado.Ativo__c = true;
        estado.Estado_Omnibees__c = nome;
        estado.Id_do_Estado_Omnibees__c = '391847';
        estado.Pais_Omnibees__c = 'Brasil';
        estado.Id_do_Pais_Omnibees__c = '810416';  
        estado.Localizacao__c = idDaLocalizacao;
        
        estado.RecordTypeId = AdministracaoHotelariaTipoDeRegistro.ESTADOS;

        return estado;
    }    

    public static Administracao_Hotelaria__c criarHotel (String nome, Id idDaLocalizacao) {
        Administracao_Hotelaria__c hotel = new Administracao_Hotelaria__c();

        hotel.Ativo__c = true;
        hotel.Id_do_hotel_Omnibees__c = '739193';
        hotel.Descricao_do_Hotel_Omnibees__c = 'Este é um dos melhores hotéis para se hospedar em São Paulo.';

        hotel.Hotel_Omnibees__c = nome;
        hotel.Localizacao__c = idDaLocalizacao;

        hotel.RecordTypeId = AdministracaoHotelariaTipoDeRegistro.HOTEIS;

        return hotel;
    }
    
    public static Administracao_Hotelaria__c criarPais (String nome) {
        Administracao_Hotelaria__c pais = new Administracao_Hotelaria__c();

        pais.Ativo__c = true;
        pais.Pais_Omnibees__c = nome;
        pais.Id_do_pais_Omnibees__c = '810416';       
        pais.Moeda_corrente__c = 'Real';
        
        pais.RecordTypeId = AdministracaoHotelariaTipoDeRegistro.PAISES;

        return pais;
    }
}