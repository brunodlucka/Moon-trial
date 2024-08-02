@IsTest
public class UserRepositoryTest {
    @TestSetup
    public static void setUp () {
        User UserWithRole = [SELECT id, Name, UserRole.Name FROM User WHERE UserRole.PortalType = 'None' AND Profile.Name = 'Administrador do Sistema' AND isActive = true LIMIT 1];
        System.runAs(UserWithRole){
            Account acc = TestUtils.criarConta(true);
            Contact c = TestUtils.criarContato(acc, true);
            User u = new User(
                FirstName = 'TestFN',
                LastName = 'TestLN',
                Email = 'testsf@invalid.com',
                ProfileId = [SELECT id FROM Profile WHERE UserLicense.Name LIKE '%Community%' LIMIT 1].Id,
                Username = 'testsf@invalid.com',
                Title = 'TestTitle',
                Alias = 'TestA',
                TimeZoneSidKey = 'America/Sao_Paulo',
                LanguageLocaleKey = 'pt_BR',
                LocaleSidKey = 'pt_BR',
                EmailEncodingKey = 'UTF-8',
                ContactId = c.Id,
                isActive = true,
                CPF__c = '22265356670'
            );
            insert u;
        }
    }
    
    @IsTest
    public static void obterUsuarioLogado(){
        User usuario = [SELECT id, Username FROM User WHERE Username = 'testsf@invalid.com'];
        User u;
        Test.startTest();
        System.runAs(usuario){
            u = new UserRepository().obterUsuarioLogado();
        }
        Test.stopTest();
        
        System.assert([SELECT id, Username FROM User WHERE Id = :u.Id].Username == 'testsf@invalid.com');
    }
    
    @IsTest
    public static void obterUsuarioLogado_Fail(){
        Test.startTest();
        User u = new UserRepository().obterUsuarioLogado();
        Test.stopTest();
        
        System.assert([SELECT id, Username FROM User WHERE Id = :u.Id].Username != 'testsf@invalid.com');
    }
    
    @IsTest
    public static void obterUsuarioUsuarioIntegracao() {
        User usuario = new UserRepository().obterUsuarioParaFinalizarCaso();
        System.assertEquals('Usuário Integração SF', usuario.Name);
    }

    @IsTest
    public static void obterUsuarioPeloIdDaConta() {
        Account conta = [SELECT Id FROM Account];

        UserRepository repositorioDeUsuario = new UserRepository();

        User usuario = repositorioDeUsuario.obterUsuarioPeloIdDaConta(conta.Id);

        System.assertNotEquals(null, usuario);
    }

    @IsTest
    public static void deveObterUsuarioComConta () {
        Account conta = [SELECT Id FROM Account];
        User usuario = [SELECT Id FROM User WHERE Username = 'testsf@invalid.com'];

        UserRepository repositorioDeUsuario = new UserRepository();

        User usuarioObtido = repositorioDeUsuario.obterUsuarioComConta(usuario.Id);

        System.assertEquals(conta.Id, usuarioObtido.Account.Id);
    }

    @IsTest
    public static void obterUsuarioPeloCpf() {
        Account conta = [SELECT Id FROM Account];

        UserRepository repositorioDeUsuario = new UserRepository();

        User usuario = repositorioDeUsuario.obterPor('22265356670');

        System.assertNotEquals(null, usuario);
    }

    @isTest
    public static void deveObterUsuarioDeProcessoAutomaticoTest() {
        User userAutoProc = new UserRepository().obterUsuarioProcessoAutomatico();

        Assert.isNotNull(userAutoProc, 'Deve retornar um usuário de processo automático');
    }

    @isTest
    public static void deveObterUsuariosAtivosPorDivisaoInvalidaTest() {
        Test.startTest();
        List<User> users = new UserRepository().obterUsuariosAtivosPorDivisao('Invalid');
        Test.stopTest();

        Assert.isTrue(users.isEmpty());
    }
}