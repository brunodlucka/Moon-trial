@IsTest
public class RedefinirSenhaDeComunidadeUseCaseTest {
    private static String obterNomeDeUsuario () {
        return 'joaodasilva@empresa.com';
    }

    private static String obterIdExternoDoAssunto () {
        return 'AS-0041';
    }

    private static Profile obterPerfilDeComunidade () {
        return [SELECT Id FROM Profile WHERE Name = 'Customer Community Login User'];
    }

    private static Case obterCaso () {
        return [
            SELECT
                Id,
                Origin,
                Status,
                Priority,
                AccountId,
                Assunto__c,
                Categoria__c,
                Protocolo__c,
                Tipo_de_atendimento__c
            FROM Case
        ];
    }

    private static Account criarConta () {
<<<<<<< HEAD
        Account conta = TestUtils.criarConta(false);
=======
        Account conta = new Account();
>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65

        conta.Name = 'João da Silva';
        conta.Celular__c = '11988776655';

        return conta;
    }

    private static Contact criarContato (Id idDaConta) {
        Contact contato = new Contact();

        contato.FirstName = 'João';
        contato.LastName = 'da Silva';
        contato.MobilePhone = '11988776655';
        contato.Principal__c = true;
        contato.CPF__c = '91239015437';
        contato.AccountId = idDaConta;

        return contato;
    }

    private static Protocolo__c criarProtocolo (Id idDaConta) {
        Protocolo__c protocolo = new Protocolo__c();

        protocolo.Origem__c = 'Telefonia';
        protocolo.Segmentacao_URA__c = 'Central de atendimento';

        protocolo.Conta__c = idDaConta;

        return protocolo;
    }

    private static Administracao_de_Assuntos__c criarAssunto (String idExterno) {
        Administracao_de_Assuntos__c assunto = new Administracao_de_Assuntos__c();

        assunto.Name = 'Redefinição de Senha';
        
        assunto.Segmentacao_URA__c = 'Ouvidoria';
        assunto.Status_inicial__c = 'Finalizado';

        assunto.Id_externo__c = idExterno;

        return assunto;
    }

    private static User criarUsuarioDeComunidade (Id idDoContato, Id idDoPerfilDeComunidade) {
        String nomeDeUsuario = obterNomeDeUsuario();

        User usuario = new User();

        usuario.FirstName = 'João';
        usuario.LastName = 'da Silva';
        usuario.Email = 'joaodasilva@empresa.com';
        usuario.Alias = 'jsilva';
        usuario.TimeZoneSidKey = 'America/Sao_Paulo';
        usuario.LocaleSidKey = 'pt_BR';
        usuario.EmailEncodingKey = 'ISO-8859-1';
        usuario.LanguageLocaleKey = 'pt_BR';
        
        usuario.Username = nomeDeUsuario;
        
        usuario.ContactId = idDoContato;
        usuario.ProfileId = idDoPerfilDeComunidade;

        return usuario;
    }

    private static void configurarCenarioValido () {
        String idExternoDoAssunto = obterIdExternoDoAssunto();

        Profile perfilDeComunidade = obterPerfilDeComunidade();

        Administracao_de_Assuntos__c assunto = criarAssunto(idExternoDoAssunto);

        insert assunto;
        
        Account conta = criarConta();

        insert conta;

        Contact contato = criarContato(conta.Id);

        insert contato;

        User usuario = criarUsuarioDeComunidade(contato.Id,  perfilDeComunidade.Id);

        insert usuario;

        Protocolo__c protocolo = criarProtocolo(conta.Id);

        insert protocolo;
    }
    
    private static void configurarCenarioSemUsuario () {
        String idExternoDoAssunto = obterIdExternoDoAssunto();

        Administracao_de_Assuntos__c assunto = criarAssunto(idExternoDoAssunto);

        insert assunto;
        
        Account conta = criarConta();

        insert conta;

        Contact contato = criarContato(conta.Id);

        insert contato;

        Protocolo__c protocolo = criarProtocolo(conta.Id);

        insert protocolo;
    }

    private static void configurarCenarioSemAssunto () {
        Profile perfilDeComunidade = obterPerfilDeComunidade();
        
        Account conta = criarConta();

        insert conta;

        Contact contato = criarContato(conta.Id);

        insert contato;

        User usuario = criarUsuarioDeComunidade(contato.Id,  perfilDeComunidade.Id);

        insert usuario;

        Protocolo__c protocolo = criarProtocolo(conta.Id);

        insert protocolo;
    }

    @IsTest
    public static void deveRedefinirSenha () {
        configurarCenarioValido();

        String nomeDeUsuario = obterNomeDeUsuario();

        Account conta = [SELECT Id FROM Account];
        Protocolo__c protocolo = [SELECT Id FROM Protocolo__c];

        RedefinirSenhaDeComunidadeUseCase casoDeUsoRedefinirSenhaDeComunidade = new RedefinirSenhaDeComunidadeUseCase();

        Test.startTest();
        
        casoDeUsoRedefinirSenhaDeComunidade.executar(conta.Id, protocolo.Id);

        Test.stopTest();

        User usuario = [SELECT Id, LastPasswordChangeDate FROM User WHERE Username = :nomeDeUsuario];

        System.assertNotEquals(null, usuario.LastPasswordChangeDate);
    }

    @IsTest
    public static void deveCriarCasoDeRedefinicaoDeSenha () {
        configurarCenarioValido();

        Account conta = [SELECT Id FROM Account];
        Protocolo__c protocolo = [SELECT Id FROM Protocolo__c];
        Administracao_de_Assuntos__c assunto = [SELECT Id FROM Administracao_de_Assuntos__c];

        RedefinirSenhaDeComunidadeUseCase casoDeUsoRedefinirSenhaDeComunidade = new RedefinirSenhaDeComunidadeUseCase();

        Test.startTest();
        
        casoDeUsoRedefinirSenhaDeComunidade.executar(conta.Id, protocolo.Id);

        Test.stopTest();

        Case caso = obterCaso();

        System.assertEquals(caso.Priority, 'Baixa');
        System.assertEquals(caso.Status, 'Finalizado');
        System.assertEquals(caso.Categoria__c, 'Solicitação');
        System.assertEquals(caso.Tipo_de_atendimento__c, 'Receptivo');
        System.assertEquals(caso.Origin, 'URA');

        System.assertEquals(caso.AccountId, conta.Id);
        System.assertEquals(caso.Protocolo__c, protocolo.Id);
        System.assertEquals(caso.Assunto__c, assunto.Id);
    }

    @IsTest
    public static void deveLancarExcecaoQuandoUsuarioNaoForEncontrado () {
        configurarCenarioSemUsuario();

        Account conta = [SELECT Id FROM Account];
        Protocolo__c protocolo = [SELECT Id FROM Protocolo__c];

        RedefinirSenhaDeComunidadeUseCase casoDeUsoRedefinirSenhaDeComunidade = new RedefinirSenhaDeComunidadeUseCase();

        Test.startTest();
        
        Boolean excecaoFoiLancada = false;

        try {
            casoDeUsoRedefinirSenhaDeComunidade.executar(conta.Id, protocolo.Id);
        } catch (RedefinirSenhaDeComunidadeUseCase.UsuarioNaoEncontradoException e) {
            excecaoFoiLancada = true;
        }

        Test.stopTest();

        System.assert(excecaoFoiLancada);
    }

    @IsTest
    public static void deveLancarExcecaoQuandoAssuntoNaoForEncontrado () {
        configurarCenarioSemAssunto();

        Account conta = [SELECT Id FROM Account];
        Protocolo__c protocolo = [SELECT Id FROM Protocolo__c];

        RedefinirSenhaDeComunidadeUseCase casoDeUsoRedefinirSenhaDeComunidade = new RedefinirSenhaDeComunidadeUseCase();

        Test.startTest();
        
        Boolean excecaoFoiLancada = false;

        try {
            casoDeUsoRedefinirSenhaDeComunidade.executar(conta.Id, protocolo.Id);
        } catch (RedefinirSenhaDeComunidadeUseCase.AssuntoNaoEncontradoException e) {
            excecaoFoiLancada = true;
        }

        Test.stopTest();

        System.assert(excecaoFoiLancada);
    }
}