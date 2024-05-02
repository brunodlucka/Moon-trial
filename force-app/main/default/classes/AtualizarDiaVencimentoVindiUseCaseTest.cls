/**
 * @Author: David Ferreira
 * @Descrição: Trigger de Disparo do Contrato Pai
 * @Data: 06/12/2021
 */
@isTest
public class AtualizarDiaVencimentoVindiUseCaseTest {
 
    @TestSetup
    static void criarDados(){

        Account conta = TestUtils.criarConta(true);

        conta.Id_Assinatura_Vindi__c = '193234132';

        update conta;

        Contrato_Pai__c contratoPai = TestUtils.criarContratoPai(conta, false);
        contratoPai.Forma_Pagamento__c = 'Débito em Conta';
        contratoPai.Banco__c = 'itau';
        insert contratoPai;

        Request_Parameters__c atualizaVindiPeriodRequest = new Request_Parameters__c ();
        atualizaVindiPeriodRequest.Name = 'AtualizarPeriodoVindi';
        atualizaVindiPeriodRequest.Endpoint__c = '/periods/{id}';
        atualizaVindiPeriodRequest.Content_Type__c = 'Application/json';
        atualizaVindiPeriodRequest.Method__c = 'POST';
        atualizaVindiPeriodRequest.TimeOut__c = 20000;
        atualizaVindiPeriodRequest.Named_Credential__c = 'Vindi';
        
        Request_Parameters__c consultarPeriodosVindiRequest = new Request_Parameters__c ();
        consultarPeriodosVindiRequest.Name = 'ConsultarPeridosVindi';
        consultarPeriodosVindiRequest.Endpoint__c = '/periods';
        consultarPeriodosVindiRequest.Content_Type__c = 'Application/json';
        consultarPeriodosVindiRequest.Method__c = 'GET';
        consultarPeriodosVindiRequest.TimeOut__c = 20000;
        consultarPeriodosVindiRequest.Named_Credential__c = 'Vindi';

        insert new List<Request_Parameters__c> {atualizaVindiPeriodRequest , consultarPeriodosVindiRequest};

        TriggerFlow__c checkBoxTrigger = new TriggerFlow__c();
        checkBoxTrigger.Contrato_Pai_Trigger__c = true;
        insert checkBoxTrigger;
        
    }

    @isTest
    static void alterarDiaVencimentoParaUmDiaMenorQueCobrancaAtual(){

        Contrato_Pai__c conPai = TestUtils.obterPrimeiroContratoPaiEncontrado();
        MultiHttpCalloutMock mock = new MultiHttpCalloutMock();

        Date dateNow = Date.today().addMonths(-5);

        Integer diaAtual = 23;

        Integer diaEsperado = 10;

        Date diaInicio = Date.newInstance(dateNow.year(), dateNow.month(), diaAtual);
        
        PeriodoVindiCalloutTests.MockPeriodGetListRequest mockListPeriodos = new  PeriodoVindiCalloutTests.MockPeriodGetListRequest(diaInicio, 5, 200);

        mock.addRequestMock('callout:Vindi/periods?query=subscription_id=' + conPai.Id_Assinatura_Vindi__c + '&sort_by=cycle&sort_order=desc', mockListPeriodos);

        PeriodoVindiCallout.Period targetPeriod =  mockListPeriodos.periods.get(0);

        PeriodoVindiCalloutTests.MockPeriodUpdateRequest mockUpdateRequest = new PeriodoVindiCalloutTests.MockPeriodUpdateRequest(targetPeriod, 200);

        mock.addRequestMock('callout:Vindi/periods/' + targetPeriod.id, mockUpdateRequest);

        Test.setMock(HttpCalloutMock.class, mock);

        test.startTest();
        conPai.Dia_Vencimento__c = String.valueOf(diaEsperado);
        update conPai;
		test.stopTest();

        conPai = TestUtils.obterPrimeiroContratoPaiEncontrado();

        Assert.isTrue(mockListPeriodos.responses.size() == 1, 'Deveria ter requisitado a lista de períodos');
        Assert.isTrue(mockUpdateRequest.responses.size() == 1, 'Deveria ter requisitado a atualização do período');

        String response = mockUpdateRequest.responses.get(0).getBody();

        PeriodoVindiCallout.VindiPeriodResponse actual = (PeriodoVindiCallout.VindiPeriodResponse) JSON.deserialize(response, PeriodoVindiCallout.VindiPeriodResponse.class);

        Assert.areEqual(targetPeriod.id, actual?.period.id, 'Deveria ter o mesmo id');

        Assert.isTrue(actual.period.end_at.day() == (diaEsperado - 1), 'Dia deveria bater com 1 dia antes da cobrança');
        Assert.isTrue(actual.period.end_at > targetPeriod.end_at, 'Dia fim do período tem que ser sempre superior ao atual');

        System.assertEquals(Date.today(), conPai.Ultima_Atualizacao_Dia_Vencimento__c);
    }

    @isTest
    static void naoDeveAlterarDiaCobrancaAtualCasoClienteAtualizeNoPeriodoDeAjusteVindi(){

        Contrato_Pai__c conPai = TestUtils.obterPrimeiroContratoPaiEncontrado();
        MultiHttpCalloutMock mock = new MultiHttpCalloutMock();

        Date dateNow = Date.today()
        .addDays(2) // adicionar dois dias, faz com que o mock crie um período fechando dois dias após hoje
        .addMonths(-5);

        Integer quantidadeCiclos = 6; // gerar 6 ciclos simula um ciclo gerado após hoje!

        Integer diaAtual = dateNow.addDays(2).day();

        Integer diaEsperado = 15;

        Date diaInicio = Date.newInstance(dateNow.year(), dateNow.month(), diaAtual);
        
        PeriodoVindiCalloutTests.MockPeriodGetListRequest mockListPeriodos = new  PeriodoVindiCalloutTests.MockPeriodGetListRequest(diaInicio, 10, 200);

        mock.addRequestMock('callout:Vindi/periods?query=subscription_id=' + conPai.Id_Assinatura_Vindi__c + '&sort_by=cycle&sort_order=desc', mockListPeriodos);

        PeriodoVindiCallout.Period targetPeriod =  mockListPeriodos.periods.get(0);

        PeriodoVindiCalloutTests.MockPeriodUpdateRequest mockUpdateRequest = new PeriodoVindiCalloutTests.MockPeriodUpdateRequest(targetPeriod, 200);

        mock.addRequestMock('callout:Vindi/periods/' + targetPeriod.id, mockUpdateRequest);

        Test.setMock(HttpCalloutMock.class, mock);

        test.startTest();
        conPai.Dia_Vencimento__c = String.valueOf(diaEsperado);
        update conPai;
		test.stopTest();

        conPai = TestUtils.obterPrimeiroContratoPaiEncontrado();

        Assert.isTrue(mockListPeriodos.responses.size() == 1, 'Deveria ter requisitado a lista de períodos');
        Assert.isTrue(mockUpdateRequest.responses.size() == 1, 'Deveria ter requisitado a atualização do período');

        String response = mockUpdateRequest.responses.get(0).getBody();

        PeriodoVindiCallout.VindiPeriodResponse actual = (PeriodoVindiCallout.VindiPeriodResponse) JSON.deserialize(response, PeriodoVindiCallout.VindiPeriodResponse.class);

        Assert.areEqual(targetPeriod.id, actual?.period.id, 'Deveria ter o mesmo id');

        Assert.isFalse(actual.period.isCurrent(), 'Não deveria ter atualizado o período corrente');
        Assert.areEqual(targetPeriod.billing_at, actual.period.billing_at, 'Deveria ter a mesma data de cobrança');

        Assert.isTrue(actual.period.end_at.day() == (diaEsperado - 1), 'Dia deveria bater com 1 dia antes da cobrança');
        Assert.isTrue(actual.period.end_at > targetPeriod.end_at, 'Dia fim do período tem que ser sempre superior ao atual');

        System.assertEquals(Date.today(), conPai.Ultima_Atualizacao_Dia_Vencimento__c);
    }

    @isTest
    static void falhaDeIntegracaoVindiDeveRegistrarLogTest(){

        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('PutAssinaturaFailResource');
        Test.setMock(HttpCalloutMock.class, mock);

        Contrato_Pai__c conPai = TestUtils.obterPrimeiroContratoPaiEncontrado();

        test.startTest();
        conPai.Dia_Vencimento__c = '20';
        update conPai;
		test.stopTest();

        conPai = TestUtils.obterPrimeiroContratoPaiEncontrado();
        List<Log__c> testeLogs = [SELECT Id FROM Log__c];

        System.assertEquals(null, conPai.Ultima_Atualizacao_Dia_Vencimento__c);
        System.assertEquals(1, testeLogs.size());

    }

    @isTest
    static void alterarCampoDiferenteDeDiaVencimentoNoContratoPaiNaoDeveRealizarAlteracaoDiaVencimentoNaVindiTest(){

        Contrato_Pai__c conPai = TestUtils.obterPrimeiroContratoPaiEncontrado();

        test.startTest();
        conPai.Forma_Pagamento__c = 'Boleto';
        update conPai;
		test.stopTest();

        conPai = TestUtils.obterPrimeiroContratoPaiEncontrado();
        List<Log__c> testeLogs = [SELECT Id FROM Log__c];

        System.assertEquals(null, conPai.Ultima_Atualizacao_Dia_Vencimento__c);
    }
}