/* ---------------------------------------------------------------------------
* Autor....: Guilherme Kaiser - Deloitte
* Data.....: 19/09/2022
* Objetivo.: Verificar permissão de acesso e chamar bath inicial (estados)
* OS 2397844 - Omnibees - Sincronização de Cidades e Hotéis Internacionais
*  ---------------------------------------------------------------------------
*/ 
@isTest
public class ExecutarBatchSincronizacaoAdmHotelTest {

    @testSetup
    static void setup(){
        // Permission
        String nomePermissao = 'Administracao_Hotelaria_Sincronizacao';
        List<String> lstPermission = new List<String>();
        lstPermission.add(nomePermissao);
        insert new PermissionSet(Label = nomePermissao, Name = nomePermissao);

        // Roles e Profiles
        Map<String, List<sObject>> mapProfile = montaUsuarioRoleProfiles('System Administrator', 'Admin', lstPermission);
        System.debug('Ver essa bagaça! > ' + JSON.serializePretty(mapProfile));

        List<sObject> ps = mapProfile.get('permissions');
        List<sObject> role1 = mapProfile.get('role');
        List<sObject> profile1 = mapProfile.get('profile');

        //current user
        User currentUser = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId()];

        System.runAs(currentUser) {
            User usuario = montaUsuario(role1[0].Id, profile1[0].Id, 'emailtestepermissao@canadamontreal.com.br');
            insert usuario;
            insert new PermissionSetAssignment(AssigneeId = usuario.id, PermissionSetId = ps[0].Id);
        }
    }

    @isTest
    static void verificarPermissaoTest() {
        User usuario = obterUsuario();
        inserirRegistros();

        Boolean temPermissao = false;

        Test.startTest();
        System.runAs(usuario) {
            temPermissao = new ExecutarBatchSincronizacaoAdmHotel(new ApexPages.StandardSetController(obterHoteis())).getTemPermissao();
        }
        Test.stopTest();

        System.assert(temPermissao, 'Deveria ter permissão para executar a sincronização');
    }

    @isTest 
    static void chamaBatchSincronizacaoAdmHotelTest() {
        inserirRegistros();

        User usuario = obterUsuario();

        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();

        StaticResourceCalloutMock estados = new StaticResourceCalloutMock();
        estados.setStaticResource('ObterEstadosOmnibeesSucesso');
        multiStaticMock.addRequestMock('callout:Omnibees/api/Pull/GetStateList', estados);

        Test.setMock(HttpCalloutMock.class, multiStaticMock); 

        Test.startTest();
        System.runAs(usuario) {
            ExecutarBatchSincronizacaoAdmHotel.executaBatchOmnibees();
        }
        Test.stopTest();

        AsyncApexJob[] jobs = [SELECT Id, Status FROM AsyncApexJob WHERE status IN ('Completed', 'Failed') AND ApexClass.Name IN ('BatchInternationalStates','BatchInternationalHotels') AND JobType='BatchApex'];        

        System.assert(!jobs.isEmpty(), 'Deveria existir ao menos um job');
    }

    @isTest
    static void chamarBatchSincronizacaoComOSapTest() {
        inserirRegistros();

        User usuario = obterUsuario();

        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();

        StaticResourceCalloutMock mockLogin = new StaticResourceCalloutMock();
        mockLogin.setStaticResource('LoginSapSucesso');
        multiStaticMock.addRequestMock('https://hana.clubemontreal.com.br:50000/b1s/v1/Login', mockLogin);

        StaticResourceCalloutMock mockCadastro = new StaticResourceCalloutMock();
        mockCadastro.setStaticResource('PostCadastroSapResource');
        multiStaticMock.addRequestMock('callout:SAP/BusinessPartners', mockCadastro);

        Test.setMock(HttpCalloutMock.class, multiStaticMock);

        Test.startTest();
        System.runAs(usuario) {
            ExecutarBatchSincronizacaoAdmHotel.executaBatchSAP();
        }
        Test.stopTest();

        AsyncApexJob[] jobs = [SELECT Id, Status FROM AsyncApexJob WHERE status IN ('Completed', 'Failed') AND ApexClass.Name = 'BatchSincronizacaoHoteisSAP' AND JobType='BatchApex'];        

        System.assert(!jobs.isEmpty(), 'Deveria existir ao menos um job');
    }

    public static User montaUsuario(String roleId, String profileId, String email){
        User user = new User();
        user.alias = 'GKAI';
        //user.email = 'emailtestepermissao@canadamontreal.com.br';
        user.email = email;
        user.ProfileId = profileId;
        user.UserRoleId = roleId;
        user.emailencodingkey='ISO-8859-1';
        user.firstName = 'Guilherme';
        user.lastname = 'Kaiser';
        user.languagelocalekey = 'pt_BR';
        user.localesidkey = 'pt_BR';
        user.timezonesidkey = 'America/Sao_Paulo';
        user.username = user.email;
        system.debug('@@montaUsuario-->'+user);
        return user;
    }

    public static Map<String,List<SObject>> montaUsuarioRoleProfiles(String assignedProfile, String assignedRole, List<String> assignedPermissionSets){
        Map<String,List<SObject>> returnMap = new Map<String,List<SObject>>();
        List<Profile> profile = new List<Profile>();
        if(assignedProfile.contains('Admin')){
            profile = [SELECT Id FROM Profile WHERE Name = 'System Administrator' OR Name = 'Administrador do sistema' LIMIT 1];
        }else{
            profile = [SELECT Id FROM Profile WHERE Name= :assignedProfile LIMIT 1];
        }
        List<UserRole> role = [SELECT Id FROM UserRole WHERE DeveloperName= :assignedRole LIMIT 1]; 
        List<PermissionSet> permissionSets = [SELECT Id FROM PermissionSet WHERE Name IN :assignedPermissionSets];
        returnMap.put('profile', profile);
        returnMap.put('role', role);
        returnMap.put('permissions', permissionSets);
        return returnMap;
    }

    private static void inserirRegistros() {
        // insere dados para teste
        // não foi inserido no método setup pois ele é de configuração. Não mover para lá!

        Administracao_Hotelaria__c pais = AdministracaoHotelariaRepositoryFixtures.criarPais('Brasil');
        System.assert(pais != null);
        System.assertEquals(pais.Ativo__c,true);
        System.assertEquals(pais.Id_do_pais_Omnibees__c, '810416');
        insert pais;

        Administracao_Hotelaria__c estado = AdministracaoHotelariaRepositoryFixtures.criarEstado('São Paulo', pais.Id);
        System.assert(estado != null);
        insert estado;

        Administracao_Hotelaria__c cidade = AdministracaoHotelariaRepositoryFixtures.criarCidade('Paraíso', estado.Id);
        System.assert(cidade != null);
        insert cidade;

        Administracao_Hotelaria__c hotel = AdministracaoHotelariaRepositoryFixtures.criarHotel('Ibis Budget', cidade.Id);
        System.assert(hotel != null);
        insert hotel;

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

        request = new Request_Parameters__c();
        request.Name = 'ObterEstadosOmnibees';
        request.Method__c = 'POST';
        request.Endpoint__c = '/api/Pull/GetStateList';
        request.Content_Type__c = 'application/json';
        request.Named_Credential__c = 'Omnibees';
        request.TimeOut__c = 120000;
        requests.add(request);

        insert requests;
    }

    private static List<Administracao_Hotelaria__c> obterHoteis() {
        return [SELECT Id FROM Administracao_Hotelaria__c WHERE RecordTypeId =: AdministracaoHotelariaTipoDeRegistro.HOTEIS];
    }

    private static User obterUsuario() {
        return [SELECT Id FROM User WHERE email = 'emailtestepermissao@canadamontreal.com.br'];
    }
}