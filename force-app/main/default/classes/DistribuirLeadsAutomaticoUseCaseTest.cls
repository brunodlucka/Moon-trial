@isTest
public class DistribuirLeadsAutomaticoUseCaseTest {

    @TestSetup
    static void makeData() {
        // retira todos os usuarios da divisao inside sales
        List<User> usuariosInsideSales = [SELECT Id, Division FROM User WHERE Division = 'Inside Sales'];
        for (User usuario : usuariosInsideSales) {
            usuario.Division = null;
        }
        update usuariosInsideSales;

        // adiciona os usuarios na divisao inside sales
        User usuario = new User(
            Id = UserInfo.getUserId(),
            Division = 'Inside Sales'
        );
        update usuario;
    }

    @isTest
    public static void deveDistribuirLeadParaUsuarioInsideSalesTest() {
        Test.startTest();
        Lead lead = LeadTestFactory.criar(false);
        lead.DistribuicaoAutomatica__c = true;
        insert lead;
        Test.stopTest();

        Lead leadCriado = LeadTestFactory.obterPrimeiro();

        Assert.areEqual(UserInfo.getUserId(), leadCriado.OwnerId, 'O proprietário do Lead deve ser o usuário do contexto');
    }

    @isTest
    public static void deveDistribuirLeadParaFilaDeLeadsDisponiveisTest() {
        Lead leadExistente = LeadTestFactory.criar(true);

        Test.startTest();
        Lead lead = LeadTestFactory.criar(false);
        lead.DistribuicaoAutomatica__c = true;
        insert lead;
        Test.stopTest();

        QueueSobject fila = [SELECT QueueId FROM QueueSobject WHERE Queue.Name = 'Fila Leads Disponíveis' LIMIT 1];
        Lead leadCriado = [SELECT Id, OwnerId FROM Lead WHERE DistribuicaoAutomatica__c = true LIMIT 1];

        Assert.areEqual(fila.QueueId, leadCriado.OwnerId, 'O proprietário do Lead deve ser a Fila de Leads Disponíveis');
    }


    @isTest
    public static void deveDistribuirLeadParaUsuarioInsideSalesComQuantidadeMenorTest() {
        User usuarioComMaisLeads = [SELECT Id, Division FROM User WHERE Name = 'Usuário Automação' LIMIT 1];
        usuarioComMaisLeads.Division = 'Inside Sales';
        update usuarioComMaisLeads;

        List<Lead> leadsCriadosPreviamente = new List<Lead>();
        
        for (Integer i = 0; i < 10; i++) {
            Lead lead = LeadTestFactory.criar(false);
            lead.OwnerId = usuarioComMaisLeads.Id;
            leadsCriadosPreviamente.add(lead);
        }

        insert leadsCriadosPreviamente;

        Test.startTest();
        Lead novoLead = LeadTestFactory.criar(false);
        novoLead.DistribuicaoAutomatica__c = true;
        insert novoLead;
        Test.stopTest();

        Lead leadCriado = [SELECT Id, OwnerId FROM Lead WHERE Id =: novoLead.Id];

        Assert.areEqual(UserInfo.getUserId(), leadCriado.OwnerId, 'O proprietário do Lead deve ser o usuário do contexto, pois ele possui menos leads que outro usuário Inside Sales');
    }
    
    @isTest
    public static void deveDistribuirLeadParaUsuarioInsideSalesComQuantidadeIgualEDesempatePorDataDeLeadMaisAntigoTest() {
        User usuarioComQtdIgual1 = [SELECT Id, Division FROM User WHERE Name = 'Usuário Automação' LIMIT 1];
        usuarioComQtdIgual1.Division = 'Inside Sales';
        update usuarioComQtdIgual1;

        User usuarioComQtdIgual2 = [SELECT Id, Division FROM User WHERE Name = 'Usuário Integração' LIMIT 1];
        usuarioComQtdIgual2.Division = 'Inside Sales';
        update usuarioComQtdIgual2;

        List<Lead> leadsCriadosPreviamenteOutrosUsuarios = new List<Lead>();
        List<Task> tarefasCriadasPreviamenteOutrosUsuarios = new List<Task>();
        
        for (Integer i = 0; i < 10; i++) {
            Lead lead = LeadTestFactory.criar(false);
            lead.OwnerId = usuarioComQtdIgual1.Id;
            leadsCriadosPreviamenteOutrosUsuarios.add(lead);
        }

        for (Integer i = 0; i < 10; i++) {
            Lead lead = LeadTestFactory.criar(false);
            lead.OwnerId = usuarioComQtdIgual2.Id;
            leadsCriadosPreviamenteOutrosUsuarios.add(lead);
        }

        insert leadsCriadosPreviamenteOutrosUsuarios;

        List<Lead> leadsCriadosPreviamente = new List<Lead>();
        
        for (Integer i = 0; i < 10; i++) {
            Lead lead = LeadTestFactory.criar(false);
            lead.OwnerId = UserInfo.getUserId();
            leadsCriadosPreviamente.add(lead);
        }

        insert leadsCriadosPreviamente;

        for (Lead leadPrevio : leadsCriadosPreviamente) {
            Test.setCreatedDate(leadPrevio.Id, Datetime.now().addDays(-1));
        }

        leadsCriadosPreviamenteOutrosUsuarios.addAll(leadsCriadosPreviamente);

        for (Lead leadPrev : leadsCriadosPreviamenteOutrosUsuarios) {
            Task tarefaOutroUsuario = TaskTestFactory.criar(false);
            tarefaOutroUsuario.WhoId = leadPrev.Id;
            tarefaOutroUsuario.DataVencimento__c = Date.today().addDays(5);
            tarefasCriadasPreviamenteOutrosUsuarios.add(tarefaOutroUsuario);
        }

        insert tarefasCriadasPreviamenteOutrosUsuarios;

        Test.startTest();
        Lead novoLead = LeadTestFactory.criar(false);
        novoLead.DistribuicaoAutomatica__c = true;
        insert novoLead;
        Test.stopTest();

        Lead leadCriado = [SELECT Id, OwnerId FROM Lead WHERE Id =: novoLead.Id];

        Assert.areEqual(UserInfo.getUserId(), leadCriado.OwnerId, 'O proprietário do Lead deve o usuário do contexto com quantidade igual, porém com Lead mais antigo');
    }
}