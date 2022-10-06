@isTest
public class ObterDescHotelOmnibeesControllerTest {

    private static final String CIDADE = 'Cidade';
    private static final String HOTEL = 'Hotel';

    @TestSetup
    public static void criarDados() {
        Request_Parameters__c request = new Request_Parameters__c ();
        List<Request_Parameters__c> requests = new List<Request_Parameters__c>();
        request.Name = 'ObterDescricaoDeHoteisOmnibees';
        request.Endpoint__c = '/api/Pull/GetHotelDescriptiveInfo';
        request.Content_Type__c = 'application/json';
        request.Method__c = 'POST';
        request.TimeOut__c = 120000;
        request.Named_Credential__c = 'Omnibees';
        requests.add(request);

		request = new Request_Parameters__c ();
        request.Name = 'PesquisarHoteisOmnibees';
        request.Endpoint__c = '/api/Pull/HotelSearch';
        request.Content_Type__c = 'application/json';
        request.Method__c = 'POST';
        request.TimeOut__c = 120000;
        request.Named_Credential__c = 'Omnibees';
        requests.add(request);
        insert requests;

        Administracao_Hotelaria__c cidade = TestUtils.criarAdministracaoDeHotelaria(false);
        cidade.Id_da_cidade_Omnibees__c = '2851556';
        cidade.RecordTypeId = AdministracaoHotelariaTipoDeRegistro.CIDADES;
        insert cidade;
        
    }

    @isTest
    public static void obterDescricaoDeHoteisPeloCodigoDoHotelComSucessoTest() {
        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();

        StaticResourceCalloutMock descricaoHotel = new StaticResourceCalloutMock();
        descricaoHotel.setStaticResource('ObterDescricaoDeHoteisOmnibeesResource');
        multiStaticMock.addRequestMock('callout:Omnibees/api/Pull/GetHotelDescriptiveInfo', descricaoHotel);

        StaticResourceCalloutMock horarios = new StaticResourceCalloutMock();
        horarios.setStaticResource('PesquisarHoteisOmnibeesSucesso');
        multiStaticMock.addRequestMock('callout:Omnibees/api/Pull/HotelSearch', horarios);

        Test.setMock(HttpCalloutMock.class, multiStaticMock);
        
        Administracao_Hotelaria__c hotelCert = criarHotel('Hotel Cert 1054', obterPrimeiraCidadeEncontrada().Id, '1054');
        insert hotelCert;

        ObterDescricaoHotelOmnibeesController.Requisicao requisicao = montarRequisicao(Integer.valueOf(hotelCert.Id_do_Hotel_Omnibees__c));
		System.debug('requisicao' + requisicao);
        
        Test.startTest();
        ObterDescricaoHotelOmnibeesController.DescricaoDeHotelDTO dto = ObterDescricaoHotelOmnibeesController.executar(requisicao);
        Test.stopTest();
        
        System.debug('resposta ' +dto);

        System.assertEquals('Luxo Premier - Cama Casal', dto.quartos[0].descriptiveText);
        System.assertEquals(2, dto.quartos[0].maxOccupancy);
        System.assertEquals('Ar Condicionado', dto.quartos[0].roomAmenities[0]);
        System.assertEquals(2989, dto.quartos[0].idQuarto);
        System.assert(!dto.quartos[0].description.isEmpty());

        System.assertEquals('02:00 PM', dto.horario.horarioDeCheckIn);
        System.assertEquals('12:00 PM', dto.horario.horarioDeCheckOut);

        System.assertEquals('https://imageserviceV1-cert.omnibees.com/Images/1054/Property/12592.jpg', dto.urlsDasImagensDoHotel[0]);
        System.assertEquals('https://imageserviceV1-cert.omnibees.com/Images/1054/Property/14200.jpg', dto.urlsDasImagensDoHotel[1]);
        System.assertEquals('https://imageserviceV1-cert.omnibees.com/Images/1054/Property/14201.jpg', dto.urlsDasImagensDoHotel[2]);
        System.assertEquals('https://imageserviceV1-cert.omnibees.com/Images/1054/Property/17166.jpg', dto.urlsDasImagensDoHotel[3]);
    }

    @isTest
    public static void cenarioDeExcecaoTest(){
        StaticResourceCalloutMock descricaoHotel = new StaticResourceCalloutMock();
        descricaoHotel.setStaticResource('GetHotelDescriptiveInfoResource');
        Test.setMock(HttpCalloutMock.class, descricaoHotel);
        
        Test.startTest();
        ObterDescricaoHotelOmnibeesController.DescricaoDeHotelDTO dto = ObterDescricaoHotelOmnibeesController.executar(montarRequisicao(null));
        Test.stopTest();

        Log__c log = [SELECT Id, Excecao__c FROM Log__c WHERE Tipo__c =: LogTipo.EXCECAO LIMIT 1];

        System.assert(log != null);
    }

    //Metodos auxiliares 

    private static ObterDescricaoHotelOmnibeesController.Requisicao montarRequisicao(Integer codigo) {
        ObterDescricaoHotelOmnibeesController.Requisicao requisicao = new ObterDescricaoHotelOmnibeesController.Requisicao();

        requisicao.codigoDoHotel = codigo;

        return requisicao;
    }

    public static Administracao_Hotelaria__c criarHotel(String nome, Id idCidade, String idHotel) {
        Administracao_Hotelaria__c hotel = new Administracao_Hotelaria__c();

        hotel.Ativo__c = true;
        hotel.Hotel_Omnibees__c = nome;
        hotel.Id_do_Hotel_Omnibees__c = idHotel;
        hotel.Descricao_do_hotel_Omnibees__c = 'Este é um hotel qualquer';
        hotel.Localizacao__c = idCidade;
        hotel.RecordTypeId = AdministracaoHotelariaTipoDeRegistro.HOTEIS;

        return hotel;
    }

    public static Administracao_Hotelaria__c obterPrimeiraCidadeEncontrada() {
        return [SELECT Id,
                    Cidade_Omnibees__c,
                    Pais_Omnibees__c,
                    Estado_Omnibees__c,
                    Sigla_do_estado_Omnibees__c,
                    Id_da_cidade_Omnibees__c
                FROM Administracao_Hotelaria__c
                WHERE RecordTypeId =: AdministracaoHotelariaTipoDeRegistro.CIDADES LIMIT 1];
    }
    
}