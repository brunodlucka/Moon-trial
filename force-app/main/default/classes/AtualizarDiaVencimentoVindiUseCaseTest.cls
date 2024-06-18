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
        consultarPeriodosVindiRequest.Name = 'ConsultarPeriodosVindi';
        consultarPeriodosVindiRequest.Endpoint__c = '/periods';
        consultarPeriodosVindiRequest.Content_Type__c = 'Application/json';
        consultarPeriodosVindiRequest.Method__c = 'GET';
        consultarPeriodosVindiRequest.TimeOut__c = 20000;
        consultarPeriodosVindiRequest.Named_Credential__c = 'Vindi';

        insertConfiguracaoSlaProcessamentoBancario();

        insert new List<Request_Parameters__c> {atualizaVindiPeriodRequest , consultarPeriodosVindiRequest};

        TriggerFlow__c checkBoxTrigger = new TriggerFlow__c();
        checkBoxTrigger.Contrato_Pai_Trigger__c = true;
        insert checkBoxTrigger;
        
    }

    public static void insertConfiguracaoSlaProcessamentoBancario() {

        DiasDebitoAdd__c slaProcessamentoBancario = new DiasDebitoAdd__c();

        slaProcessamentoBancario.Itau__c = 6;
        slaProcessamentoBancario.BancoDoBrasil__c = 4;
        slaProcessamentoBancario.Bradesco__c = 4;
        slaProcessamentoBancario.BancoDeBrasilia__c = 3;
        slaProcessamentoBancario.Santander__c = 3;
        slaProcessamentoBancario.Caixa__c = 3;

        insert slaProcessamentoBancario;
    }

    @isTest
    static void deveAtualizarCorretamenteADataDaProximaCobranca(){


        Contrato_Pai__c conPai = TestUtils.obterPrimeiroContratoPaiEncontrado();
        MultiHttpCalloutMock mock = new MultiHttpCalloutMock();

        CustomDateHandlerTest.setCurrentDate(Date.newInstance(CustomDate.today().year(), CustomDate.today().month(), 12));

        Date dateNow = CustomDate.today().addMonths(-5);

        Integer diaAtual = 10;

        Integer diaEsperado = 25;

        Date diaInicio = Date.newInstance(dateNow.year(), dateNow.month(), diaAtual);
        
        PeriodoVindiCalloutTest.MockPeriodGetListRequest mockListPeriodos = new  PeriodoVindiCalloutTest.MockPeriodGetListRequest(diaInicio, 200);

        mock.addRequestMock('callout:Vindi/periods?query=subscription_id=' + conPai.Id_Assinatura_Vindi__c + '&sort_by=cycle&sort_order=desc', mockListPeriodos);

        PeriodoVindiCallout.Period targetPeriod =  mockListPeriodos.periods.get(0);

        PeriodoVindiCalloutTest.MockPeriodUpdateRequest mockUpdateRequest = new PeriodoVindiCalloutTest.MockPeriodUpdateRequest(targetPeriod, 200);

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

        System.assertEquals(CustomDate.today(), conPai.Ultima_Atualizacao_Dia_Vencimento__c);
    }

    @isTest
    static void deveAtualizarCorretamenteADataDaProximaCobrancaQuandoforCartaodeCredito(){

        CustomDateHandlerTest.setCurrentDate(Date.newInstance(2024, 6, 18));

        Contrato_Pai__c conPai = TestUtils.obterPrimeiroContratoPaiEncontrado();

        conPai.Forma_Pagamento__c = 'Cartão de Crédito';
        conPai.Banco__c = null;

        update conPai;

        MultiHttpCalloutMock mock = new MultiHttpCalloutMock();

        Integer diaEsperado = 30;

        Date diaInicio = Date.newInstance(2024,6, 17);
        Date dataFimEspera = Date.newInstance(2024,7, 29);
        
        PeriodoVindiCalloutTest.MockPeriodGetListRequest mockListPeriodos = new  PeriodoVindiCalloutTest.MockPeriodGetListRequest(diaInicio, 200);

        mock.addRequestMock('callout:Vindi/periods?query=subscription_id=' + conPai.Id_Assinatura_Vindi__c + '&sort_by=cycle&sort_order=desc', mockListPeriodos);

        PeriodoVindiCallout.Period targetPeriod =  mockListPeriodos.periods.get(0);

        PeriodoVindiCalloutTest.MockPeriodUpdateRequest mockUpdateRequest = new PeriodoVindiCalloutTest.MockPeriodUpdateRequest(targetPeriod, 200);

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

        Assert.isTrue(actual.period.end_at.date() == dataFimEspera, 'A data fim atualizada deveria ser ' + dataFimEspera + ' e foi atualizada para ' + actual.period.end_at.date());

        System.assertEquals(CustomDate.today(), conPai.Ultima_Atualizacao_Dia_Vencimento__c);
    }

    @IsTest
    static void deveAtualizarPeriodoCorrenteQuandoDebitoAconteceuNoMesAnteriorEPermiteDebitoNoMesAtual(){
        
        CustomDateHandlerTest.setCurrentDate(Date.newInstance(2024, 6, 6));

        Contrato_Pai__c conPai = TestUtils.obterPrimeiroContratoPaiEncontrado();
        MultiHttpCalloutMock mock = new MultiHttpCalloutMock();


        Integer diaEsperado = 11;

        Date diaInicio = Date.newInstance(2024, 5, 23);

        Date dataFimEspera = Date.newInstance(2024, 6, 10);
        
        PeriodoVindiCalloutTest.MockPeriodGetListRequest mockListPeriodos = new  PeriodoVindiCalloutTest.MockPeriodGetListRequest(diaInicio, 200);

        mock.addRequestMock('callout:Vindi/periods?query=subscription_id=' + conPai.Id_Assinatura_Vindi__c + '&sort_by=cycle&sort_order=desc', mockListPeriodos);

        PeriodoVindiCallout.Period targetPeriod =  mockListPeriodos.periods.get(0);

        PeriodoVindiCalloutTest.MockPeriodUpdateRequest mockUpdateRequest = new PeriodoVindiCalloutTest.MockPeriodUpdateRequest(targetPeriod, 200);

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

        Assert.isTrue(actual.period.end_at.date() == dataFimEspera, 'A data fim atualizada deveria ser ' + dataFimEspera + ' e foi atualizada para ' + actual.period.end_at.date());

        System.assertEquals(CustomDate.today(), conPai.Ultima_Atualizacao_Dia_Vencimento__c);
        
    }

    
    @IsTest
    static void deveAtualizarPeriodoCorrenteQuandoDebitoAconteceuNoMesAtalEPermiteCobrancaNoMesAtual(){
        
        CustomDateHandlerTest.setCurrentDate(Date.newInstance(2024, 6, 13));

        Contrato_Pai__c conPai = TestUtils.obterPrimeiroContratoPaiEncontrado();

        conPai.Banco__c = 'banco_do_brasil';
        update conPai;

        MultiHttpCalloutMock mock = new MultiHttpCalloutMock();


        Integer diaEsperado = 29;

        Date diaInicio = Date.newInstance(2024, 6, 13);

        Date dataFimEspera = Date.newInstance(2024, 6, 28);
        
        PeriodoVindiCalloutTest.MockPeriodGetListRequest mockListPeriodos = new  PeriodoVindiCalloutTest.MockPeriodGetListRequest(diaInicio, 200);

        mock.addRequestMock('callout:Vindi/periods?query=subscription_id=' + conPai.Id_Assinatura_Vindi__c + '&sort_by=cycle&sort_order=desc', mockListPeriodos);

        PeriodoVindiCallout.Period targetPeriod =  mockListPeriodos.periods.get(0);

        PeriodoVindiCalloutTest.MockPeriodUpdateRequest mockUpdateRequest = new PeriodoVindiCalloutTest.MockPeriodUpdateRequest(targetPeriod, 200);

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

        Assert.isTrue(actual.period.end_at.date() == dataFimEspera, 'A data fim atualizada deveria ser ' + dataFimEspera + ' e foi atualizada para ' + actual.period.end_at.date());

        System.assertEquals(CustomDate.today(), conPai.Ultima_Atualizacao_Dia_Vencimento__c);
        
    }
    
    
    @isTest
    static void deveAtualizarCorretamenteADataDaProximaCobrancaNoProximoMesSeDiaMenorDiaAtual(){

        CustomDateHandlerTest.setCurrentDate(Date.newInstance(2024, 5, 24));

        Contrato_Pai__c conPai = TestUtils.obterPrimeiroContratoPaiEncontrado();
        MultiHttpCalloutMock mock = new MultiHttpCalloutMock();


        Integer diaEsperado = 15;

        Date diaInicio = Date.newInstance(2024, 5, 23);

        Date dataFimEspera = Date.newInstance(2024, 6, 14);
        
        PeriodoVindiCalloutTest.MockPeriodGetListRequest mockListPeriodos = new  PeriodoVindiCalloutTest.MockPeriodGetListRequest(diaInicio, 200);

        mock.addRequestMock('callout:Vindi/periods?query=subscription_id=' + conPai.Id_Assinatura_Vindi__c + '&sort_by=cycle&sort_order=desc', mockListPeriodos);

        PeriodoVindiCallout.Period targetPeriod =  mockListPeriodos.periods.get(0);

        PeriodoVindiCalloutTest.MockPeriodUpdateRequest mockUpdateRequest = new PeriodoVindiCalloutTest.MockPeriodUpdateRequest(targetPeriod, 200);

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

        Assert.isTrue(actual.period.end_at.date() == dataFimEspera, 'A data fim atualizada deveria ser ' + dataFimEspera + ' e foi atualizada para ' + actual.period.end_at.date());

        System.assertEquals(CustomDate.today(), conPai.Ultima_Atualizacao_Dia_Vencimento__c);
    }

    @IsTest
    static void deveAgendarAlteracaoQuandoNaoPossuirCobrancaNoMesCorrenteEDataDeDebitoPermiteNoMesSeguinte(){
        
        CustomDateHandlerTest.setCurrentDate(Date.newInstance(2024, 6, 14));
        Contrato_Pai__c conPai = TestUtils.obterPrimeiroContratoPaiEncontrado();
        conPai.Banco__c = 'banco_do_brasil';
        update conPai;
        MultiHttpCalloutMock mock = new MultiHttpCalloutMock();

        Date dataExecucao = CustomDate.today();

        Datetime dataFaturamentoEsperado = Datetime.newInstance(2024, 6, 17, 0, 0, 0);

        Date dataPrimeiroPeriodo = Date.newInstance(2024, 4, 17);

        Integer diaEsperado = 2;

        PeriodoVindiCalloutTest.MockPeriodGetListRequest mockListPeriodos = new  PeriodoVindiCalloutTest.MockPeriodGetListRequest(dataPrimeiroPeriodo, 200);

        mock.addRequestMock('callout:Vindi/periods?query=subscription_id=' + conPai.Id_Assinatura_Vindi__c + '&sort_by=cycle&sort_order=desc', mockListPeriodos);

        PeriodoVindiCallout.Period targetPeriod =  mockListPeriodos.periods.get(0);

        PeriodoVindiCalloutTest.MockPeriodUpdateRequest mockUpdateRequest = new PeriodoVindiCalloutTest.MockPeriodUpdateRequest(targetPeriod, 200);

        mock.addRequestMock('callout:Vindi/periods/' + targetPeriod.id, mockUpdateRequest);

        Test.setMock(HttpCalloutMock.class, mock);

        test.startTest();

        conPai.Dia_Vencimento__c = String.valueOf(diaEsperado);
        update conPai;

		test.stopTest();

        conPai = TestUtils.obterPrimeiroContratoPaiEncontrado();

        Assert.isTrue(mockListPeriodos.responses.size() == 1, 'Deveria ter requisitado a lista de períodos');
        Assert.isTrue(mockUpdateRequest.responses.size() == 0, 'Não deveria ter requisitado a atualização do período');

        System.assertNotEquals(Date.today(), conPai.Ultima_Atualizacao_Dia_Vencimento__c);
        System.assertEquals(dataFaturamentoEsperado.date(), conPai.Data_de_Agendamento_Dia_Vencimento__c, 'Deria estar agendado para a mesma data de faturamento');
        
        
    }


    @isTest
    static void naoDeveAlterarDiaCobrancaAtualCasoClienteAtualizeNoPeriodoDeAjusteVindi(){

        CustomDateHandlerTest.setCurrentDate(Date.newInstance(2024, 5, 8));
        
        Contrato_Pai__c conPai = TestUtils.obterPrimeiroContratoPaiEncontrado();
        MultiHttpCalloutMock mock = new MultiHttpCalloutMock();

        Date diaInicio = Date.newInstance(2023, 12, 10);

        Integer diaEsperado = 15;
        
        PeriodoVindiCalloutTest.MockPeriodGetListRequest mockListPeriodos = new  PeriodoVindiCalloutTest.MockPeriodGetListRequest(diaInicio, 200);

        mock.addRequestMock('callout:Vindi/periods?query=subscription_id=' + conPai.Id_Assinatura_Vindi__c + '&sort_by=cycle&sort_order=desc', mockListPeriodos);

        PeriodoVindiCallout.Period targetPeriod =  mockListPeriodos.periods.get(0);

        PeriodoVindiCalloutTest.MockPeriodUpdateRequest mockUpdateRequest = new PeriodoVindiCalloutTest.MockPeriodUpdateRequest(targetPeriod, 200);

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

        System.assertEquals(CustomDate.today(), conPai.Ultima_Atualizacao_Dia_Vencimento__c);
    }

    @isTest
    static void falhaDeIntegracaoVindiDeveRegistrarLogSeNaoConsultarListaDePeriodosTest(){

        CustomDateHandlerTest.setCurrentDate(Date.newInstance(2024, 5, 8));
        Contrato_Pai__c conPai = TestUtils.obterPrimeiroContratoPaiEncontrado();
        MultiHttpCalloutMock mock = new MultiHttpCalloutMock();

        Date diaInicio = Date.newInstance(2023, 12, 10);

        Integer diaEsperado = 15;
        
        PeriodoVindiCalloutTest.MockPeriodGetListRequest mockListPeriodos = new  PeriodoVindiCalloutTest.MockPeriodGetListRequest(diaInicio, 500);

        mock.addRequestMock('callout:Vindi/periods?query=subscription_id=' + conPai.Id_Assinatura_Vindi__c + '&sort_by=cycle&sort_order=desc', mockListPeriodos);

        PeriodoVindiCallout.Period targetPeriod =  mockListPeriodos.periods.get(0);

        PeriodoVindiCalloutTest.MockPeriodUpdateRequest mockUpdateRequest = new PeriodoVindiCalloutTest.MockPeriodUpdateRequest(targetPeriod, 200);

        mock.addRequestMock('callout:Vindi/periods/' + targetPeriod.id, mockUpdateRequest);

        Test.setMock(HttpCalloutMock.class, mock);

        test.startTest();
        conPai.Dia_Vencimento__c = '20';
        update conPai;
		test.stopTest();

        conPai = TestUtils.obterPrimeiroContratoPaiEncontrado();
        List<Log__c> testeLogs = [SELECT Id FROM Log__c];

        System.assertEquals(null, conPai.Ultima_Atualizacao_Dia_Vencimento__c);
        Assert.isTrue(testeLogs.size() > 0);

    }

    @IsTest
    static void deveAtualizarCampoDeAgendamentoParaClienteSemFaturamentoNoMesAtual(){
        
        CustomDateHandlerTest.setCurrentDate(Date.newInstance(2024, 5, 8));
        Contrato_Pai__c conPai = TestUtils.obterPrimeiroContratoPaiEncontrado();
        MultiHttpCalloutMock mock = new MultiHttpCalloutMock();

        Date dataExecucao = CustomDate.today();

        Datetime dataFaturamentoEsperado = Datetime.newInstance(dataExecucao.year(), dataExecucao.month(), 25, 0, 0, 0);

        Date dataPrimeiroPeriodo = Date.newInstance(2024, 1, 25);

        Integer diaEsperado = 2;

        PeriodoVindiCalloutTest.MockPeriodGetListRequest mockListPeriodos = new  PeriodoVindiCalloutTest.MockPeriodGetListRequest(dataPrimeiroPeriodo, 200);

        mock.addRequestMock('callout:Vindi/periods?query=subscription_id=' + conPai.Id_Assinatura_Vindi__c + '&sort_by=cycle&sort_order=desc', mockListPeriodos);

        PeriodoVindiCallout.Period targetPeriod =  mockListPeriodos.periods.get(0);

        PeriodoVindiCalloutTest.MockPeriodUpdateRequest mockUpdateRequest = new PeriodoVindiCalloutTest.MockPeriodUpdateRequest(targetPeriod, 200);

        mock.addRequestMock('callout:Vindi/periods/' + targetPeriod.id, mockUpdateRequest);

        Test.setMock(HttpCalloutMock.class, mock);

        test.startTest();

        conPai.Dia_Vencimento__c = String.valueOf(diaEsperado);
        update conPai;

		test.stopTest();

        conPai = TestUtils.obterPrimeiroContratoPaiEncontrado();

        Assert.isTrue(mockListPeriodos.responses.size() == 1, 'Deveria ter requisitado a lista de períodos');
        Assert.isTrue(mockUpdateRequest.responses.size() == 0, 'Não deveria ter requisitado a atualização do período');

        System.assertNotEquals(Date.today(), conPai.Ultima_Atualizacao_Dia_Vencimento__c);
        System.assertEquals(dataFaturamentoEsperado.date(), conPai.Data_de_Agendamento_Dia_Vencimento__c, 'Deria estar agendado para a mesma data de faturamento');
        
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