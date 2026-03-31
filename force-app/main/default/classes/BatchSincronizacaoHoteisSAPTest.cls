/* -------------------------------------------------------------------------
* Autor....: Benedito Reis Junior - Deloitte
* Data.....: 22/09/2022  
* Objetivo.: Sincronizar os hotéis criados ou atualizados com o SAP
* US 2417125 - API SAP - Sincronização hotel
*  -------------------------------------------------------------------------
*/ 
@isTest
public class BatchSincronizacaoHoteisSAPTest {

    static Map<Integer, Administracao_Hotelaria__c> mapTrataEstadosDuplicados = new Map<Integer, Administracao_Hotelaria__c>();            
       
    @testSetup
    static void setup() {

		Administracao_Hotelaria__c admHotelariaCidade = TestUtils.criarAdministracaoDeHotelaria(false);
		admHotelariaCidade.RecordTypeId = AdministracaoHotelariaTipoDeRegistro.CIDADES;	
		insert admHotelariaCidade;
        
        List<Request_Parameters__c> requests = new List<Request_Parameters__c>();
        Request_Parameters__c request = new Request_Parameters__c ();
		request.Name = 'CriaClienteSAP';
		request.Endpoint__c = '/BusinessPartners';
		request.Content_Type__c = 'application/json';
		request.Method__c = 'POST';
		request.TimeOut__c = 120000;
		request.Named_Credential__c = 'SAP';
		requests.add(request);

        request = new Request_Parameters__c();
        request.Name = 'AtualizaClienteSAP';
        request.Endpoint__c = '/BusinessPartners';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'PATCH';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'SAP';
        requests.add(request);
        
        request = new Request_Parameters__c();
        request.Name = 'LoginSAP';
        request.Endpoint__c = 'https://hana.clubemontreal.com.br:50000/b1s/v1/Login';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'POST';
        request.TimeOut__c = 20000;
        request.UserName_Login_SAP__c = 'SBOMONTREAL';
        request.Password_Login_SAP__c = 'Jarvis';
        request.Company_DB_Login_SAP__c = 'J@rv15@GM';
        requests.add(request);
        insert requests;
    }

    private  static Administracao_Hotelaria__c obterCidade () {

        return [SELECT Id FROM Administracao_Hotelaria__c WHERE RecordTypeId = :AdministracaoHotelariaTipoDeRegistro.CIDADES LIMIT 1];
    }

    private  static Administracao_Hotelaria__c obterHotel () {

        return [SELECT Id, Name FROM Administracao_Hotelaria__c WHERE RecordTypeId = :AdministracaoHotelariaTipoDeRegistro.HOTEIS LIMIT 1];
    }

    private static String montarPath(String idSap){
        return '(\'' + idSap + '\')';
    }
    
    @IsTest
    public static void cadastrarHotelSAPComSucessoTest () {
        
        Administracao_Hotelaria__c admHotelariaHotel = TestUtils.criarHotel(false, obterCidade());
        admHotelariaHotel.Pendente_sincronizacao_SAP__c = true;
        admHotelariaHotel.Registro_inserido_SAP__c = false;
        insert admHotelariaHotel;

        admHotelariaHotel = obterHotel();
        
        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();
        
        StaticResourceCalloutMock mockLogin = new StaticResourceCalloutMock();
        mockLogin.setStaticResource('LoginSapSucesso');
        multiStaticMock.addRequestMock('https://hana.clubemontreal.com.br:50000/b1s/v1/Login', mockLogin);
        
        StaticResourceCalloutMock mockCadastro = new StaticResourceCalloutMock();
        mockCadastro.setStaticResource('PostCadastroSapResource'); // PostCadastroHotelSapResource
        multiStaticMock.addRequestMock('callout:SAP/BusinessPartners', mockCadastro);

        Test.setMock(HttpCalloutMock.class, multiStaticMock);
		
        Test.startTest();
		
        BatchSincronizacaoHoteisSAP teste = new BatchSincronizacaoHoteisSAP();
		Id batchId = Database.executeBatch(teste,1);
        
        Test.stopTest();

        Administracao_Hotelaria__c hotelEnviadoSAP = [SELECT Id, Name, Pendente_sincronizacao_SAP__c, Registro_inserido_SAP__c FROM Administracao_Hotelaria__c 
                                                        WHERE RecordTypeId = :AdministracaoHotelariaTipoDeRegistro.HOTEIS LIMIT 1];

		System.assert(!hotelEnviadoSAP.Pendente_sincronizacao_SAP__c, 'Deveria ser falso, o registro não foi atualizado no SAP');
        System.assert(hotelEnviadoSAP.Registro_inserido_SAP__c, 'Deveria ser verdadeiro, o registro não foi cadastrado no SAP');
    }

    @IsTest
    public static void atualizarHotelSAPComSucessoTest () {

        Administracao_Hotelaria__c admHotelariaHotel = TestUtils.criarHotel(false, obterCidade());
        admHotelariaHotel.Pendente_sincronizacao_SAP__c = true;
        admHotelariaHotel.Registro_inserido_SAP__c = true;
        insert admHotelariaHotel;

        admHotelariaHotel = obterHotel();
        
		MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();
        
        StaticResourceCalloutMock mockLogin = new StaticResourceCalloutMock();
        mockLogin.setStaticResource('LoginSapSucesso');
        multiStaticMock.addRequestMock('https://hana.clubemontreal.com.br:50000/b1s/v1/Login', mockLogin);
        
        StaticResourceCalloutMock mockAtualizacao = new StaticResourceCalloutMock();
        mockAtualizacao.setStaticResource('PatchAtualizarCadastroHotelSapResource');
        System.debug('admHotelariaHotel.Name '+admHotelariaHotel.Name);
        multiStaticMock.addRequestMock('callout:SAP/BusinessPartners'+montarPath(admHotelariaHotel.Name), mockAtualizacao);

        Test.setMock(HttpCalloutMock.class, multiStaticMock);
		
        Test.startTest();
		
        BatchSincronizacaoHoteisSAP teste = new BatchSincronizacaoHoteisSAP();
		Id batchId = Database.executeBatch(teste,1);
        
        Test.stopTest();

        Administracao_Hotelaria__c hotelEnviadoSAP = [SELECT Id, Name, Pendente_sincronizacao_SAP__c, Registro_inserido_SAP__c FROM Administracao_Hotelaria__c 
                                                        WHERE RecordTypeId = :AdministracaoHotelariaTipoDeRegistro.HOTEIS LIMIT 1];

		// System.assert(!hotelEnviadoSAP.Pendente_sincronizacao_SAP__c, 'Deveria ser falso, o registro não foi atualizado no SAP'); Temporário devido a US11315, será revertido em algum momento.
        // System.assert(hotelEnviadoSAP.Registro_inserido_SAP__c, 'Deveria ser verdadeiro, o registro não foi cadastrado no SAP'); Temporário devido a US11315, será revertido em algum momento.
    }
    
	
}