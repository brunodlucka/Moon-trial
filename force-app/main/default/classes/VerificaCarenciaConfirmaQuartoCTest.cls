@isTest
public class VerificaCarenciaConfirmaQuartoCTest {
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
        }
        
        System.runAs(newUser){
            Contrato_Pai__c contratoPai = TestUtils.criarContratoPai(acc, false);
            contratoPai.Status__c = ContratoPaiPickListsValues.INATIVO;
            insert contratoPai;
        }
    }
    
    @isTest
    static void passandoUsuarioComContratoInativoDaComunidadeParaControllerDeveRetornarTrue() {
        User user = [SELECT id, AccountId FROM User WHERE Username = 'testsf2vjkf2@invalidtest.com'];
        String casoId = null;
        String dataCheckin = '2022-08-16';
        
        Test.startTest();
            VerificaCarenciaConfirmaQuartoController.Carencia resultadoVerificacao = VerificaCarenciaConfirmaQuartoController.emCarencia(dataCheckin, casoId);
        Test.stopTest();
        
        System.assert(resultadoVerificacao.emCarencia, 'Deveria retornar True(Está em carência)');
	}
    
    @isTest
    static void passandoUsuarioComContratoInativoDaOrgParaControllerDeveRetornarTrue() {
        User user = [SELECT id, AccountId FROM User WHERE Username = 'testsf2vjkf2@invalidtest.com'];
        Account acc = [SELECT id FROM Account WHERE id = :user.AccountId];
        Contact c = [SELECT id FROM Contact WHERE AccountId = :user.AccountId];
        
        Entitlement direito = TestUtils.criarDireito(true, acc);
        Administracao_de_Assuntos__c admAssunto = TestUtils.criarAssunto(true, direito);
        Case caso = TestUtils.criarCaso(true, acc, c, admAssunto);
        
        String casoId = [SELECT Id FROM Case].Id;
        String dataCheckin = '2022-08-16';
        
        Test.startTest();
            VerificaCarenciaConfirmaQuartoController.Carencia resultadoVerificacao = VerificaCarenciaConfirmaQuartoController.emCarencia(dataCheckin, casoId);
        Test.stopTest();
        
        System.assert(resultadoVerificacao.emCarencia, 'Deveria retornar True(Está em carência)');
	}
    
    @isTest
    static void passandoDataCheckinFormatoIncorretoNaControllerDeveRetornarErro() {
        String casoId = null;
        String dataCheckin = 'String Error';
        
        Test.startTest();
            VerificaCarenciaConfirmaQuartoController.Carencia resultadoVerificacao = VerificaCarenciaConfirmaQuartoController.emCarencia(dataCheckin, casoId);
        Test.stopTest();
        
        System.debug(resultadoVerificacao);
        System.assertEquals('ERRO', resultadoVerificacao.Status, 'Deveria retornar um erro(sem dados na Vindi)');
	}
}