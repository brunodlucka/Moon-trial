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

        Contrato_Pai__c contratoPai = TestUtils.criarContratoPai(conta, false);
        contratoPai.Forma_Pagamento__c = 'Débito em Conta';
        contratoPai.Banco__c = 'itau';
        insert contratoPai;

        Request_Parameters__c request = new Request_Parameters__c ();
        request.Name = 'AtualizaAssinaturaVindi';
        request.Endpoint__c = '/subscriptions/';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'PUT';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'Vindi';
        insert request;

        TriggerFlow__c checkBoxTrigger = new TriggerFlow__c();
        checkBoxTrigger.Contrato_Pai_Trigger__c = true;
        insert checkBoxTrigger;
        
    }

    @isTest
    static void alterarDiaVencimentoNoContratoPaiDeveRealizarAlteracaoDiaVencimentoNaVindiTest(){
        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('PutAssinaturaResource');
        Test.setMock(HttpCalloutMock.class, mock);

        Contrato_Pai__c conPai = TestUtils.obterPrimeiroContratoPaiEncontrado();

        test.startTest();
        conPai.Dia_Vencimento__c = '20';
        update conPai;
		test.stopTest();

        conPai = TestUtils.obterPrimeiroContratoPaiEncontrado();
        List<Log__c> testeLogs = [SELECT Id, Excecao__c FROM Log__c];
		System.debug('LOG:' + testeLogs);
        System.assertEquals(Date.today(), conPai.Ultima_Atualizacao_Dia_Vencimento__c);
        System.assertEquals(1, testeLogs.size());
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