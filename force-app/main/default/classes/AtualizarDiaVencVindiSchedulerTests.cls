@IsTest
public class AtualizarDiaVencVindiSchedulerTests {
    
    @TestSetup
    static void makeData(){

        Integer diaVencimento = Date.today().addDays(5).month() == Date.today().month() ?  Date.today().day() - 5 :  Date.today().addDays(5).day();

        Account conta = TestUtils.criarConta(true);

        conta.Id_Assinatura_Vindi__c = '193234132';

        update conta;

        Contrato_Pai__c contratoPai = TestUtils.criarContratoPai(conta, false);
        contratoPai.Forma_Pagamento__c = 'Débito em Conta';
        contratoPai.Banco__c = 'itau';
        contratoPai.Dia_Vencimento__c = String.valueOf(diaVencimento);
        contratoPai.Data_de_Agendamento_Dia_Vencimento__c = Date.today();
        insert contratoPai;

        Request_Parameters__c atualizaVindiPeriodRequest = new Request_Parameters__c ();
        atualizaVindiPeriodRequest.Name = 'AtualizarPeriodoVindi';
        atualizaVindiPeriodRequest.Endpoint__c = '/periods/{id}';
        atualizaVindiPeriodRequest.Content_Type__c = 'Application/json';
        atualizaVindiPeriodRequest.Method__c = 'POST';
        atualizaVindiPeriodRequest.TimeOut__c = 20000;
        atualizaVindiPeriodRequest.Named_Credential__c = 'Vindi';
        
        Request_Parameters__c consultarPeriodosVindiRequest = new Request_Parameters__c ();
        consultarPeriodosVindiRequest.Name = 'ConsultarPeriodosVindi';
        consultarPeriodosVindiRequest.Endpoint__c = '/periods';
        consultarPeriodosVindiRequest.Content_Type__c = 'Application/json';
        consultarPeriodosVindiRequest.Method__c = 'GET';
        consultarPeriodosVindiRequest.TimeOut__c = 20000;
        consultarPeriodosVindiRequest.Named_Credential__c = 'Vindi';

        insert new List<Request_Parameters__c> {atualizaVindiPeriodRequest , consultarPeriodosVindiRequest};
    }

    @IsTest
    static void deveRequisitarAtualizacaoDiaVencimentoAgendadoParaHoje(){
        
        Contrato_Pai__c conPai = TestUtils.obterPrimeiroContratoPaiEncontrado();
        MultiHttpCalloutMock mock = new MultiHttpCalloutMock();
       
        
        PeriodoVindiCalloutTests.MockPeriodGetListRequest mockListPeriodos = new  PeriodoVindiCalloutTests.MockPeriodGetListRequest(Date.today().addMonths(-5), 200);

        mock.addRequestMock('callout:Vindi/periods?query=subscription_id=' + conPai.Id_Assinatura_Vindi__c + '&sort_by=cycle&sort_order=desc', mockListPeriodos);

        PeriodoVindiCallout.Period targetPeriod =  mockListPeriodos.periods.get(0);

        PeriodoVindiCalloutTests.MockPeriodUpdateRequest mockUpdateRequest = new PeriodoVindiCalloutTests.MockPeriodUpdateRequest(targetPeriod, 200);

        mock.addRequestMock('callout:Vindi/periods/' + targetPeriod.id, mockUpdateRequest);

        Test.setMock(HttpCalloutMock.class, mock);

        test.startTest();
       
        new AtualizarDiaVencimentoVindiScheduler().execute(null); // Teste garante que só tem um

		test.stopTest();

        conPai = TestUtils.obterPrimeiroContratoPaiEncontrado();

        Assert.isTrue(mockListPeriodos.responses.size() == 1, 'Deveria ter requisitado a lista de períodos');
        Assert.isTrue(mockUpdateRequest.responses.size() == 1, 'Deveria ter requisitado a atualização do período');

        String response = mockUpdateRequest.responses.get(0).getBody();

        PeriodoVindiCallout.VindiPeriodResponse actual = (PeriodoVindiCallout.VindiPeriodResponse) JSON.deserialize(response, PeriodoVindiCallout.VindiPeriodResponse.class);

        Assert.areEqual(targetPeriod.id, actual?.period.id, 'Deveria ter o mesmo id');

        Assert.isTrue(actual.period.end_at > targetPeriod.end_at, 'Dia fim do período tem que ser sempre superior ao atual');

        Assert.isTrue(actual.period.end_at.day() == Integer.valueOf(conPai.Dia_Vencimento__c) - 1, 'Dia fim do período deveria ser anterior ao dia do vencimento no contrato Pai');

        System.assertEquals(CustomDate.today(), conPai.Ultima_Atualizacao_Dia_Vencimento__c);
        
    }

    @isTest
    static void deveApontarLogSeAoAgendarTiverAlgumErroNaIntegracao(){

        Contrato_Pai__c conPai = TestUtils.obterPrimeiroContratoPaiEncontrado();
        MultiHttpCalloutMock mock = new MultiHttpCalloutMock();

        
        PeriodoVindiCalloutTests.MockPeriodGetListRequest mockListPeriodos = new  PeriodoVindiCalloutTests.MockPeriodGetListRequest(Date.today().addMonths(-5), 500);

        mock.addRequestMock('callout:Vindi/periods?query=subscription_id=' + conPai.Id_Assinatura_Vindi__c + '&sort_by=cycle&sort_order=desc', mockListPeriodos);

        PeriodoVindiCallout.Period targetPeriod =  mockListPeriodos.periods.get(0);

        PeriodoVindiCalloutTests.MockPeriodUpdateRequest mockUpdateRequest = new PeriodoVindiCalloutTests.MockPeriodUpdateRequest(targetPeriod, 200);

        mock.addRequestMock('callout:Vindi/periods/' + targetPeriod.id, mockUpdateRequest);

        Test.setMock(HttpCalloutMock.class, mock);

        test.startTest();
       
            Database.executeBatch(new AtualizarDiaVencimentoVindiScheduler(), 20); // Teste garante que só tem um

		test.stopTest();

        conPai = TestUtils.obterPrimeiroContratoPaiEncontrado();
        List<Log__c> testeLogs = [SELECT Id FROM Log__c];

        System.assertEquals(null, conPai.Ultima_Atualizacao_Dia_Vencimento__c);
        System.assertEquals(1, testeLogs.size());

    }

    @isTest
    static void naoDeveRequisitarNadaSeNaoTiveContratoParaExecutar(){

        Contrato_Pai__c conPai = TestUtils.obterPrimeiroContratoPaiEncontrado();

        conPai.Data_de_Agendamento_Dia_Vencimento__c = null;

        update conPai;

        MultiHttpCalloutMock mock = new MultiHttpCalloutMock();

        
        PeriodoVindiCalloutTests.MockPeriodGetListRequest mockListPeriodos = new  PeriodoVindiCalloutTests.MockPeriodGetListRequest(Date.today().addMonths(-5), 200);

        mock.addRequestMock('callout:Vindi/periods?query=subscription_id=' + conPai.Id_Assinatura_Vindi__c + '&sort_by=cycle&sort_order=desc', mockListPeriodos);

        PeriodoVindiCallout.Period targetPeriod =  mockListPeriodos.periods.get(0);

        PeriodoVindiCalloutTests.MockPeriodUpdateRequest mockUpdateRequest = new PeriodoVindiCalloutTests.MockPeriodUpdateRequest(targetPeriod, 200);

        mock.addRequestMock('callout:Vindi/periods/' + targetPeriod.id, mockUpdateRequest);

        Test.setMock(HttpCalloutMock.class, mock);

        test.startTest();
       
            Database.executeBatch(new AtualizarDiaVencimentoVindiScheduler(), 20); // Teste garante que só tem um

		test.stopTest();

       Assert.isTrue(mockListPeriodos.responses.size() == 0, 'Não deveria consultar periodos');

    }

    @isTest
    static void deveLogarErroSeIdAssinaturaNaoForIdentificada(){

        Account conta = TestUtils.obterPrimeiraContaEncontrada();

        conta.Id_Assinatura_Vindi__c = null;

        update conta;

        Contrato_Pai__c conPai = TestUtils.obterPrimeiroContratoPaiEncontrado();

        MultiHttpCalloutMock mock = new MultiHttpCalloutMock();

        
        PeriodoVindiCalloutTests.MockPeriodGetListRequest mockListPeriodos = new  PeriodoVindiCalloutTests.MockPeriodGetListRequest(Date.today().addMonths(-5), 200);

        mock.addRequestMock('callout:Vindi/periods?query=subscription_id=' + conPai.Id_Assinatura_Vindi__c + '&sort_by=cycle&sort_order=desc', mockListPeriodos);

        PeriodoVindiCallout.Period targetPeriod =  mockListPeriodos.periods.get(0);

        PeriodoVindiCalloutTests.MockPeriodUpdateRequest mockUpdateRequest = new PeriodoVindiCalloutTests.MockPeriodUpdateRequest(targetPeriod, 200);

        mock.addRequestMock('callout:Vindi/periods/' + targetPeriod.id, mockUpdateRequest);

        Test.setMock(HttpCalloutMock.class, mock);

        test.startTest();
       
            Database.executeBatch(new AtualizarDiaVencimentoVindiScheduler(), 20); // Teste garante que só tem um

		test.stopTest();

        conPai = TestUtils.obterPrimeiroContratoPaiEncontrado();
        List<Log__c> testeLogs = [SELECT Id FROM Log__c];

        System.assertEquals(null, conPai.Ultima_Atualizacao_Dia_Vencimento__c);
        System.assertEquals(1, testeLogs.size());

    }
}