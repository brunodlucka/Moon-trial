@IsTest
public class RedefinirSenhaDeComunidadeControllerTest {
    private static String obterIdExternoDoAssunto () {
        return 'AS-0041';
    }
    
    private static Profile obterPerfilDeComunidade () {
        return [SELECT Id FROM Profile WHERE Name = 'Customer Community Login User'];
    }

    private static User obterUsuarioPeloId (Id idDoUsuario) {
        return [SELECT Id, LastPasswordChangeDate FROM User WHERE Id = :idDoUsuario];
    }

    private static Account criarConta () {
        Account conta = TestUtils.criarConta(false);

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

    private static User criarUsuarioDeComunidade (Id idDoContato, Id idDoPerfil) {
        User usuario = new User();

        usuario.FirstName = 'João';
        usuario.LastName = 'da Silva';
        usuario.Email = 'joaodasilva@empresa.com';
        usuario.Username = 'joaodasilva@empresa.com';
        usuario.Alias = 'jsilva';
        usuario.TimeZoneSidKey = 'America/Sao_Paulo';
        usuario.LocaleSidKey = 'pt_BR';
        usuario.EmailEncodingKey = 'ISO-8859-1';
        usuario.LanguageLocaleKey = 'pt_BR';
        
        usuario.ContactId = idDoContato;
        usuario.ProfileId = idDoPerfil;

        return usuario;
    }

    private static RestRequest criarRequisicao (String idDaConta, String idDoProtocolo) {
        RestRequest requisicao = new RestRequest();
        
        requisicao.params.put('conta', idDaConta);
        requisicao.params.put('protocolo', idDoProtocolo);
        
        return requisicao;
    }
    
    private static Integer obterCodigoDeStatusDaResposta () {
        return RestContext.response.statusCode;
    }

    private static RestResponse criarResposta () {
        RestResponse resposta = new RestResponse();

        resposta.statusCode = 200;

        return resposta;
    }
    
    private static void definirRequisicaoAtual (RestRequest requisicao) {
        RestContext.request = requisicao;
    }
    
    private static void definirRespostaAtual (RestResponse resposta) {
        RestContext.response = resposta;
    }

    private static void configurarCenarioDeDadosValido () {
        Profile perfil = obterPerfilDeComunidade();

        String idExternoDoAssunto = obterIdExternoDoAssunto();

        Administracao_de_Assuntos__c assunto = criarAssunto(idExternoDoAssunto);

        insert assunto;

        Account conta = criarConta();

        insert conta;

        Contact contato = criarContato(conta.Id);

        insert contato;

        Protocolo__c protocolo = criarProtocolo(conta.Id);

        insert protocolo;

        User usuario = criarUsuarioDeComunidade(contato.Id,  perfil.Id);

        insert usuario;
    }

    private static void configurarCenarioValido () {
        configurarCenarioDeDadosValido();

        Account conta = [SELECT Id FROM Account];
        Protocolo__c protocolo = [SELECT Id FROM Protocolo__c];

        definirRequisicaoAtual(criarRequisicao(conta.Id, protocolo.Id));
        definirRespostaAtual(criarResposta());
    }

    private static void configurarCenarioComParametroContaNulo () {
        configurarCenarioDeDadosValido();

        Protocolo__c protocolo = [SELECT Id FROM Protocolo__c];

        definirRequisicaoAtual(criarRequisicao(null, protocolo.Id));
        definirRespostaAtual(criarResposta());
    }
    
    private static void configurarCenarioComParametroContaVazio () {
        configurarCenarioDeDadosValido();

        Protocolo__c protocolo = [SELECT Id FROM Protocolo__c];

        definirRequisicaoAtual(criarRequisicao('', protocolo.Id));
        definirRespostaAtual(criarResposta());
    }

    private static void configurarCenarioComParametroContaInexistente () {
        configurarCenarioDeDadosValido();

        String idDeContaInexistente = '00104000013AaJOBB1';
        Protocolo__c protocolo = [SELECT Id FROM Protocolo__c];

        definirRequisicaoAtual(criarRequisicao(idDeContaInexistente, protocolo.Id));
        definirRespostaAtual(criarResposta());
    }

    private static void configurarCenarioComParametroProtocoloNulo () {
        configurarCenarioDeDadosValido();

        Account conta = [SELECT Id FROM Account];

        definirRequisicaoAtual(criarRequisicao(conta.Id, null));
        definirRespostaAtual(criarResposta());
    }
    
    private static void configurarCenarioComParametroProtocoloVazio () {
        configurarCenarioDeDadosValido();

        Account conta = [SELECT Id FROM Account];

        definirRequisicaoAtual(criarRequisicao(conta.Id, ''));
        definirRespostaAtual(criarResposta());
    }
    
    private static void configurarCenarioComParametroProtocoloInexistente () {
        configurarCenarioDeDadosValido();

        String idDeProtocoloInexistente = 'a1a040000014QfnBBF';
        Account conta = [SELECT Id FROM Account];

        definirRequisicaoAtual(criarRequisicao(conta.Id, idDeProtocoloInexistente));
        definirRespostaAtual(criarResposta());
    }

    @IsTest
    public static void deveObterSucesso () {
        configurarCenarioValido();

        Test.startTest();

        RedefinirSenhaDeComunidadeController.Resposta resposta = RedefinirSenhaDeComunidadeController.redefinir();

        Test.stopTest();

        System.assert(resposta instanceof RedefinirSenhaDeComunidadeController.Sucesso);
        System.assertEquals(200, obterCodigoDeStatusDaResposta());
    }

    @IsTest
    public static void deveObterFalhaQuandoParametroContaForNulo () {
        configurarCenarioComParametroContaNulo();

        Test.startTest();

        RedefinirSenhaDeComunidadeController.Resposta resposta = RedefinirSenhaDeComunidadeController.redefinir();

        Test.stopTest();

        System.assert(resposta instanceof RedefinirSenhaDeComunidadeController.Falha);
        System.assertEquals(400, obterCodigoDeStatusDaResposta());
    } 

    @IsTest
    public static void deveObterFalhaQuandoParametroContaForVazio () {
        configurarCenarioComParametroContaVazio();

        Test.startTest();

        RedefinirSenhaDeComunidadeController.Resposta resposta = RedefinirSenhaDeComunidadeController.redefinir();

        Test.stopTest();

        System.assert(resposta instanceof RedefinirSenhaDeComunidadeController.Falha);
        System.assertEquals(400, obterCodigoDeStatusDaResposta());
    }

    @IsTest
    public static void deveObterFalhaQuandoParametroContaForInexistente () {
        configurarCenarioComParametroContaInexistente();

        Test.startTest();

        RedefinirSenhaDeComunidadeController.Resposta resposta = RedefinirSenhaDeComunidadeController.redefinir();

        Test.stopTest();

        System.assert(resposta instanceof RedefinirSenhaDeComunidadeController.Falha);
        System.assertEquals(500, obterCodigoDeStatusDaResposta());
    }
    
    @IsTest
    public static void deveObterFalhaQuandoParametroProtocoloForNulo () {
        configurarCenarioComParametroProtocoloNulo();

        Test.startTest();

        RedefinirSenhaDeComunidadeController.Resposta resposta = RedefinirSenhaDeComunidadeController.redefinir();

        Test.stopTest();

        System.assert(resposta instanceof RedefinirSenhaDeComunidadeController.Falha);
        System.assertEquals(400, obterCodigoDeStatusDaResposta());
    } 

    @IsTest
    public static void deveObterFalhaQuandoParametroProtocoloForVazio () {
        configurarCenarioComParametroProtocoloVazio();

        Test.startTest();

        RedefinirSenhaDeComunidadeController.Resposta resposta = RedefinirSenhaDeComunidadeController.redefinir();

        Test.stopTest();

        System.assert(resposta instanceof RedefinirSenhaDeComunidadeController.Falha);
        System.assertEquals(400, obterCodigoDeStatusDaResposta());
    }

    @IsTest
    public static void deveObterFalhaQuandoParametroProtocoloForInexistente () {
        configurarCenarioComParametroProtocoloInexistente();

        Test.startTest();

        RedefinirSenhaDeComunidadeController.Resposta resposta = RedefinirSenhaDeComunidadeController.redefinir();

        Test.stopTest();

        System.assert(resposta instanceof RedefinirSenhaDeComunidadeController.Falha);
        System.assertEquals(500, obterCodigoDeStatusDaResposta());
    }
}