@isTest
public class BatchAtualizarBairroTest {
    @TestSetup
    static void makeData(){
        Administracao_Hotelaria__c pais = AdministracaoHotelariaRepositoryFixtures.criarPais('Brasil');
        insert pais;
        
        
        Administracao_Hotelaria__c estado = AdministracaoHotelariaRepositoryFixtures.criarEstado('São Paulo', pais.Id);
        insert estado;

        Administracao_Hotelaria__c cidade = AdministracaoHotelariaRepositoryFixtures.criarCidade('São Paulo', estado.Id);
        insert cidade;

        Administracao_Hotelaria__c hotel = AdministracaoHotelariaRepositoryFixtures.criarHotel('The Hotel', cidade.Id);
        hotel.CEPNormalizado__c = '12345678';
        insert hotel;

        Request_Parameters__c request = new Request_Parameters__c();
        request.Name = 'ViaCEP';
        request.Endpoint__c = '/ws/';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'GET';        
        request.TimeOut__c = 20000; 
        request.Named_Credential__c = 'ViaCEP';
        insert request;
    }

    @isTest 
    public static void testBatch(){

        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('GetCepResource');
        Test.setMock(HttpCalloutMock.class, mock);

        Test.startTest();
            BatchAtualizarBairro atualizarBairro = new BatchAtualizarBairro();
            Database.executeBatch(atualizarBairro);
            atualizarBairro.agendarBatchParaVinteMinutos();
        Test.stopTest();

        List<Administracao_Hotelaria__c> bairros = [SELECT Id FROM Administracao_Hotelaria__c WHERE RecordTypeId = :AdministracaoHotelariaTipoDeRegistro.BAIRROS];

        System.assertEquals(bairros.size() > 0, true);

    }
}