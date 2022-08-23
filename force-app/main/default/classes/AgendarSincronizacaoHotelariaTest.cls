@IsTest
public class AgendarSincronizacaoHotelariaTest {
    public static AsyncApexJob obterTrabalhoAgendado () {
        return [SELECT Id, ApexClass.Name, CronTrigger.CronExpression FROM AsyncApexJob WHERE JobType = 'ScheduledApex'];
    }

    private static List<Administracao_Hotelaria__c> obterHoteis () {
        return [SELECT Id FROM Administracao_Hotelaria__c WHERE RecordType.DeveloperName = 'Hoteis'];
    }

    private static List<Administracao_Hotelaria__c> obterCidades () {
        return [SELECT Id FROM Administracao_Hotelaria__c WHERE RecordType.DeveloperName = 'Cidades'];
    }

    @TestSetup
    private static void configurar () {       
        insert ObterEstadosCalloutOmnibeesFixtures.criarConfiguracaoObterEstadosOmnibees();
        insert PesquisarHoteisCalloutOmnibeesFixtures.criarConfiguracaoPesquisarHoteisOmnibees();
    }

    private static MultiHttpCalloutMock criarMocksDeSucesso () {
        MultiHttpCalloutMock mock = new MultiHttpCalloutMock();

        mock.addRequestMock('callout:Omnibees/api/Pull/GetStateList', ObterEstadosCalloutOmnibeesFixtures.criarMockDeSucesso());
        mock.addRequestMock('callout:Omnibees/api/Pull/HotelSearch', PesquisarHoteisCalloutOmnibeesFixtures.criarMockDeSucesso());

        return mock;
    }

    @IsTest
    public static void deveAgendarUmTrabalhoComDadosValidos () {
        Test.setMock(HttpCalloutMock.class, criarMocksDeSucesso());

        AgendarSincronizacaoHotelaria agendador = new AgendarSincronizacaoHotelaria();

        Test.startTest();

        agendador.agendar('AgendarSincronizacaoHotelariaTest');

        Test.stopTest();

        AsyncApexJob trabalho = obterTrabalhoAgendado();

        System.assertEquals('SincronizacaoHotelariaAgendada', trabalho.ApexClass.Name);
        System.assertEquals('0 0 0 1 * ? *', trabalho.CronTrigger.CronExpression);
    }
}