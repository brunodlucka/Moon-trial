@isTest
public class ResgateMinhasReservasControllerTest {
	@testSetup static void setup() {
        User UserWithRole = [SELECT id, Name, UserRole.Name FROM User WHERE UserRole.PortalType = 'None' AND Profile.Name = 'Administrador do Sistema' AND isActive = true LIMIT 1];
        User newUser;
        Account acc;
        
        System.runAs(UserWithRole){
            acc = TestUtils.criarConta(true);
            acc.Numero_do_Documento_1__c = '39137050826';
            update acc;
            Contact c = TestUtils.criarContato(acc, true);
            
            newUser = new User(
                FirstName = 'TestFN2',
                LastName = 'TestLN2',
                Email = 'testsf2@invalid.com',
                ProfileId = [SELECT id FROM Profile WHERE UserLicense.Name LIKE '%Community%' LIMIT 1].Id,
                Username = 'testsf2vjkf2@invalidtest.com',
                Title = 'TestTitle',
                Alias = 'TeA2',
                TimeZoneSidKey = 'America/Sao_Paulo',
                LanguageLocaleKey = 'pt_BR',
                LocaleSidKey = 'pt_BR',
                EmailEncodingKey = 'UTF-8',
                ContactId = c.Id,
                isActive = true
            );
            insert newUser;
            
            Entitlement direito = TestUtils.criarDireito(true, acc);
            Administracao_de_Assuntos__c assunto = TestUtils.criarAssunto(true, direito);
            Case caso = TestUtils.criarCaso(true, acc, c, assunto);
    
            Administracao_Hotelaria__c admHotelariaCidade = TestUtils.criarAdministracaoDeHotelaria(false);
            admHotelariaCidade.RecordTypeId = AdministracaoHotelariaTipoDeRegistro.CIDADES;
            insert admHotelariaCidade;
    
            Administracao_Hotelaria__c admHotelariaHotel = TestUtils.criarHotel(true, admHotelariaCidade);
    
            Resgate__c reserva = TestUtils.criarReserva(false, acc, caso, admHotelariaHotel);
            
            reserva.Status__c = 'Utilizado';
            
            insert reserva;
        }
    }
    
    @isTest
    public static void obterReservasStatusUtilizadoSemErro() {
		User user = [SELECT id, AccountId FROM User WHERE Username = 'testsf2vjkf2@invalidtest.com'];
        System.runAs(user) {

            Test.startTest();
                ResgateMinhasReservasController.Retorno resultadoController = ResgateMinhasReservasController.minhasReservas(null, null, null, null);
            Test.stopTest();
            
            System.assert(!resultadoController.minhasReservas.isEmpty(), 'Deveria retornar false(Retornou lista de reservas)');
		}
    }
    
    @isTest
    public static void obterReservasStatusConfirmadoSemErro() {
		User user = [SELECT id, AccountId FROM User WHERE Username = 'testsf2vjkf2@invalidtest.com'];
        String status = 'Confirmado';
        System.runAs(user) {

            Test.startTest();
                ResgateMinhasReservasController.Retorno resultadoController = ResgateMinhasReservasController.minhasReservas(null, status, null, null);
            Test.stopTest();
            
            System.assert(resultadoController.minhasReservas.isEmpty(), 'Deveria retornar true(Retornou lista de reservas vazia)');
		}
    }
    
    @isTest
    public static void obterReservasStatusCanceladoSemErro() {
		User user = [SELECT id, AccountId FROM User WHERE Username = 'testsf2vjkf2@invalidtest.com'];
        String status = 'Cancelado';
        System.runAs(user) {

            Test.startTest();
                ResgateMinhasReservasController.Retorno resultadoController = ResgateMinhasReservasController.minhasReservas(null, status, null, null);
            Test.stopTest();
            
            System.assert(resultadoController.minhasReservas.isEmpty(), 'Deveria retornar true(Retornou lista de reservas vazia)');
		}
    }
    
    @isTest
    public static void obterReservasComErro() {
		User user = [SELECT id, AccountId FROM User WHERE Username = 'testsf2vjkf2@invalidtest.com'];
        String erroInduzido = 'Erro Induzido';
        System.runAs(user) {

            Test.startTest();
                ResgateMinhasReservasController.Retorno resultadoController = ResgateMinhasReservasController.minhasReservas(erroInduzido, erroInduzido, erroInduzido, erroInduzido);
            Test.stopTest();
            
            System.assert(resultadoController.minhasReservas.isEmpty(), 'Deveria retornar True(Retornou lista vazia)');
            System.assertEquals('ERRO', resultadoController.Status, 'Deveria retornar um status de Erro');
		}
    }
    
    @isTest
    public static void obtemRecordTypeIdDeReservaClubeMontreal() {
        String recordTypeId = ConfiguracaoEmpresaUtils.RESERVA_RESGATE_RT;
        
     	Test.startTest();
        	String recordTypeIdObtidoNoMetodo = ResgateMinhasReservasController.obtemIdRecordType();
        Test.stopTest();
        
        system.assertEquals(recordTypeId, recordTypeIdObtidoNoMetodo, 'Ambos deveriam ser iguais');
    }
}