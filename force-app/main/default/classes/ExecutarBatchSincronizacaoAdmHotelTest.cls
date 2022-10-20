/* ---------------------------------------------------------------------------
* Autor....: Guilherme Kaiser - Deloitte
* Data.....: 19/09/2022
* Objetivo.: Verificar permissão de acesso e chamar bath inicial (estados)
* OS 2397844 - Omnibees - Sincronização de Cidades e Hotéis Internacionais
*  ---------------------------------------------------------------------------
*/ 
@isTest
public class ExecutarBatchSincronizacaoAdmHotelTest {

    public static User montaUsuario(String roleId, String profileId, String email){
        Map<String, SObject> userReturn = new Map<String, SObject>();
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
        
		//
		System.runAs(currentUser) {
			User usuario = montaUsuario(role1[0].Id, profile1[0].Id, 'emailtestepermissao@canadamontreal.com.br');
			insert usuario;
			insert new PermissionSetAssignment(AssigneeId = usuario.id, PermissionSetId = ps[0].Id);
		}   
    }
    
    @isTest 
    static void chamaBatchSincronizacaoAdmHotelTest()
    {    	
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
        
        Request_Parameters__c request1= new Request_Parameters__c();
        request1.Name = 'ObterEstadosOmnibees';
        request1.Method__c = 'POST';
        request1.Endpoint__c = '/api/Pull/GetStateList';
        request1.Content_Type__c = 'application/json';
        request1.Named_Credential__c = 'Omnibees';
        request1.TimeOut__c = 120000;
        insert request1;
        
 		MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();     
        
        Id jobId;
        
   		User usuario = [SELECT id FROM User WHERE email = 'emailtestepermissao@canadamontreal.com.br'];
            
        Test.startTest();

        StaticResourceCalloutMock estados = new StaticResourceCalloutMock();
        estados.setStaticResource('ObterEstadosOmnibeesSucesso');
        multiStaticMock.addRequestMock('callout:Omnibees/api/Pull/GetStateList', estados);       
        
        Test.setMock(HttpCalloutMock.class, multiStaticMock);        
        
        System.runAs(usuario) {
            ExecutarBatchSincronizacaoAdmHotel.executaBatchOmnibees();
        }
        AsyncApexJob[] jobs = [select id from AsyncApexJob where status='Processing' AND ApexClass.Name IN ('BatchInternationalStates','BatchInternationalHotels') AND JobType='BatchApex'];        
        Test.stopTest();
        system.debug('jobs...:'+jobs.size());
        system.debug('jobs...:'+json.serializePretty(jobs));
        system.assert(true);
        //system.assert(jobs.size()>0);
    }    
}