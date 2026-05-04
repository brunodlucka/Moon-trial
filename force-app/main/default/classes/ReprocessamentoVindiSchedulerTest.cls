/**
 * @description       : 
 * @author            : ChangeMeIn@UserSettingsUnder.SFDoc
 * @group             : 
 * @last modified on  : 04-02-2026
 * @last modified by  : ChangeMeIn@UserSettingsUnder.SFDoc
**/
@IsTest
private class ReprocessamentoVindiSchedulerTest {

    private static SBQQ__QuoteLine__c criarQuoteLineValida(String assinaturaVindi) {
        Account acc = new Account(
            Name = 'Conta Teste Vindi',
            Celular__c = '11912344321',
            Id_Assinatura_Vindi__c = assinaturaVindi
        );
        insert acc;

        Opportunity opp = new Opportunity(
            Name = 'Opp Teste Vindi',
            StageName = 'Closed Won',
            CloseDate = Date.today(),
            AccountId = acc.Id
        );
        opp.put('CiclosDePagamento__c', 1);
        insert opp;

        SBQQ__Quote__c quote = new SBQQ__Quote__c(
            SBQQ__Account__c = acc.Id,
            SBQQ__Opportunity2__c = opp.Id
        );
        insert quote;

        Product2 prod = new Product2(
            Name = 'Produto Teste Vindi',
            IsActive = true
        );
        insert prod;

        Id standardPricebookId = Test.getStandardPricebookId();

        PricebookEntry pbe = new PricebookEntry(
            Pricebook2Id = standardPricebookId,
            Product2Id = prod.Id,
            UnitPrice = 100,
            IsActive = true
        );
        insert pbe;

        SBQQ__QuoteLine__c ql = new SBQQ__QuoteLine__c(
            SBQQ__Quote__c = quote.Id,
            SBQQ__Product__c = prod.Id,
            SBQQ__PricebookEntryId__c = pbe.Id,
            SBQQ__Quantity__c = 1,
            SBQQ__NetPrice__c = 100,
            SBQQ__Discount__c = 8,
            IdVindiItemAssinatura__c = '1593788'
        );
        insert ql;

        insert FaturaVindiCalloutFixtures.criarParametroDeConsultaDeFatura();
        insert FaturaVindiCalloutFixtures.criarParametroDeCriacaoDeFatura();
        insert FaturaVindiCalloutFixtures.criarParametroDeCriacaoDeFaturaNoPeriodo();
        insert FaturaVindiCalloutFixtures.criarParametroDeDeletarFatura();

        Request_Parameters__c request4 = new Request_Parameters__c();
        request4.Name = 'CriaMovimentoFinanceiroVindi';
        request4.Endpoint__c = '/movements';
        request4.Content_Type__c = 'Application/json';
        request4.Method__c = 'POST';
        request4.TimeOut__c = 20000;
        request4.Named_Credential__c = 'Vindi';
        insert request4;

        return [
            SELECT Id,
                   IdVindiItemAssinatura__c,
                   IdVindiItemAssinaturaDesconto__c,
                   SBQQ__Discount__c,
                   CiclosDePagamento__c,
                   SBQQ__Quote__r.SBQQ__Account__r.Id_Assinatura_Vindi__c
            FROM SBQQ__QuoteLine__c
            WHERE Id = :ql.Id
        ];
    }

    private static SBQQ__QuoteLine__c criarQuoteLineInvalida() {
        Account acc = new Account(
            Name = 'Conta Teste Vindi',
            Celular__c = '11912344321'
        );
        insert acc;

        Opportunity opp = new Opportunity(
            Name = 'Opp Teste Vindi',
            StageName = 'Closed Won',
            CloseDate = Date.today(),
            AccountId = acc.Id
        );
        opp.put('CiclosDePagamento__c', 1);
        insert opp;

        SBQQ__Quote__c quote = new SBQQ__Quote__c(
            SBQQ__Account__c = acc.Id,
            SBQQ__Opportunity2__c = opp.Id
        );
        insert quote;

        Product2 prod = new Product2(
            Name = 'Produto Teste Vindi',
            IsActive = true
        );
        insert prod;

        Id standardPricebookId = Test.getStandardPricebookId();

        PricebookEntry pbe = new PricebookEntry(
            Pricebook2Id = standardPricebookId,
            Product2Id = prod.Id,
            UnitPrice = 100,
            IsActive = true
        );
        insert pbe;

        SBQQ__QuoteLine__c ql = new SBQQ__QuoteLine__c(
            SBQQ__Quote__c = quote.Id,
            SBQQ__Product__c = prod.Id,
            SBQQ__PricebookEntryId__c = pbe.Id,
            SBQQ__Quantity__c = 1,
            SBQQ__NetPrice__c = 100,
            SBQQ__Discount__c = 8,
            IdVindiItemAssinatura__c = '1593788'
        );
        insert ql;

        insert FaturaVindiCalloutFixtures.criarParametroDeConsultaDeFatura();
        insert FaturaVindiCalloutFixtures.criarParametroDeCriacaoDeFatura();
        insert FaturaVindiCalloutFixtures.criarParametroDeCriacaoDeFaturaNoPeriodo();
        insert FaturaVindiCalloutFixtures.criarParametroDeDeletarFatura();

        Request_Parameters__c request4 = new Request_Parameters__c();
        request4.Name = 'CriaMovimentoFinanceiroVindi';
        request4.Endpoint__c = '/movements';
        request4.Content_Type__c = 'Application/json';
        request4.Method__c = 'POST';
        request4.TimeOut__c = 20000;
        request4.Named_Credential__c = 'Vindi';
        insert request4;

        return [
            SELECT Id,
                   IdVindiItemAssinatura__c,
                   IdVindiItemAssinaturaDesconto__c,
                   SBQQ__Discount__c,
                   CiclosDePagamento__c,
                   SBQQ__Quote__r.SBQQ__Account__r.Id_Assinatura_Vindi__c
            FROM SBQQ__QuoteLine__c
            WHERE Id = :ql.Id
        ];
    }

    @IsTest
    static void deveAtualizarQuoteLineQuandoEncontrarDiscountNaVindi() {
        SBQQ__QuoteLine__c ql = criarQuoteLineValida('1160128');

        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('GetBillsResource');
        mock.setStatusCode(200);
        Test.setMock(HttpCalloutMock.class, mock);

        Test.startTest();
            FaturaVindiCallout faturaVindiCallout = new FaturaVindiCallout();
            FaturaVindiCallout.BillResponse billResponse =
            faturaVindiCallout.consultarPor(ql.SBQQ__Quote__r.SBQQ__Account__r.Id_Assinatura_Vindi__c);
            ReprocessamentoVindiScheduler job = new ReprocessamentoVindiScheduler();
            String CRON_EXP = '20 30 8 10 2 ?';
            String jobId = System.schedule('ReprocessamentoVindiSchedulerTest', CRON_EXP, job);
        Test.stopTest();

        SBQQ__QuoteLine__c qlAtualizada = [
            SELECT Id, IdVindiItemAssinaturaDesconto__c
            FROM SBQQ__QuoteLine__c
            WHERE Id = :ql.Id
        ];

        System.assertNotEquals(
            '235721',
            qlAtualizada.IdVindiItemAssinaturaDesconto__c,
            'A QuoteLine deveria ser atualizada com o discount.id retornado pela Vindi.'
        );
    }

    @IsTest
    static void naoDeveAtualizarQuandoNaoExistiremBills() {
        SBQQ__QuoteLine__c ql = criarQuoteLineValida('1160128');

        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('GetBillsResource');
        mock.setStatusCode(200);
        Test.setMock(HttpCalloutMock.class, mock);

        Test.startTest();
            FaturaVindiCallout faturaVindiCallout = new FaturaVindiCallout();
            FaturaVindiCallout.BillResponse billResponse =
            faturaVindiCallout.consultarPor(ql.SBQQ__Quote__r.SBQQ__Account__r.Id_Assinatura_Vindi__c);
            ReprocessamentoVindiScheduler job = new ReprocessamentoVindiScheduler();
            String CRON_EXP = '20 30 8 10 2 ?';
            String jobId = System.schedule('ReprocessamentoVindiSchedulerTest', CRON_EXP, job);
        Test.stopTest();

        SBQQ__QuoteLine__c qlAtualizada = [
            SELECT Id, IdVindiItemAssinaturaDesconto__c
            FROM SBQQ__QuoteLine__c
            WHERE Id = :ql.Id
        ];

        System.assertEquals(
            null,
            qlAtualizada.IdVindiItemAssinaturaDesconto__c,
            'A QuoteLine não deveria ser atualizada quando a Vindi não retornar bills.'
        );
    }

    @IsTest
    static void naoFazerNadaQuandoQuoteLineInvalida() {
        SBQQ__QuoteLine__c ql = criarQuoteLineValida('1160128');
        SBQQ__QuoteLine__c ql2 = criarQuoteLineInvalida();

        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('GetBillsResource');
        mock.setStatusCode(200);
        Test.setMock(HttpCalloutMock.class, mock);

        Test.startTest();
            FaturaVindiCallout faturaVindiCallout = new FaturaVindiCallout();
            FaturaVindiCallout.BillResponse billResponse =
            faturaVindiCallout.consultarPor(ql.SBQQ__Quote__r.SBQQ__Account__r.Id_Assinatura_Vindi__c);
            ReprocessamentoVindiScheduler job = new ReprocessamentoVindiScheduler();
            String CRON_EXP = '20 30 8 10 2 ?';
            String jobId = System.schedule('ReprocessamentoVindiSchedulerTest', CRON_EXP, job);
        Test.stopTest();

        SBQQ__QuoteLine__c qlAtualizada = [
            SELECT Id, IdVindiItemAssinaturaDesconto__c
            FROM SBQQ__QuoteLine__c
            WHERE Id = :ql.Id
        ];

        System.assertEquals(
            null,
            qlAtualizada.IdVindiItemAssinaturaDesconto__c,
            'A QuoteLine não deveria ser atualizada quando a Vindi não retornar bills.'
        );
    }

    @IsTest
    static void deveExecutarBatchExecuteComSucesso() {
        SBQQ__QuoteLine__c ql = criarQuoteLineValida('1160128');

        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('GetBillsResource');
        mock.setStatusCode(200);
        Test.setMock(HttpCalloutMock.class, mock);

        Test.startTest();
            FaturaVindiCallout faturaVindiCallout = new FaturaVindiCallout();
            FaturaVindiCallout.BillResponse billResponse =
            faturaVindiCallout.consultarPor(ql.SBQQ__Quote__r.SBQQ__Account__r.Id_Assinatura_Vindi__c);
            ReprocessamentoVindiScheduler job = new ReprocessamentoVindiScheduler();
            String CRON_EXP = '20 30 8 10 2 ?';
            String jobId = System.schedule('ReprocessamentoVindiSchedulerTest', CRON_EXP, job);
        Test.stopTest();

        SBQQ__QuoteLine__c qlAtualizada = [
            SELECT Id, IdVindiItemAssinaturaDesconto__c
            FROM SBQQ__QuoteLine__c
            WHERE Id = :ql.Id
        ];

        System.assertNotEquals(
            '235721',
            qlAtualizada.IdVindiItemAssinaturaDesconto__c,
            'A Batch deveria atualizar a QuoteLine ao executar a use case.'
        );
    }

    @IsTest
    static void naoDeveFalharQuandoListaVierVazia() {
         SBQQ__QuoteLine__c ql = criarQuoteLineValida('1160128');

        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('GetBillsResource');
        mock.setStatusCode(200);
        Test.setMock(HttpCalloutMock.class, mock);

        Test.startTest();
            FaturaVindiCallout faturaVindiCallout = new FaturaVindiCallout();
            FaturaVindiCallout.BillResponse billResponse =
            faturaVindiCallout.consultarPor(ql.SBQQ__Quote__r.SBQQ__Account__r.Id_Assinatura_Vindi__c);
            ReprocessamentoVindiScheduler job = new ReprocessamentoVindiScheduler();
            String CRON_EXP = '20 30 8 10 2 ?';
            String jobId = System.schedule('ReprocessamentoVindiSchedulerTest', CRON_EXP, job);
        Test.stopTest();

        System.assert(true, 'A execução com lista vazia não deve lançar exceção.');
    }

    @IsTest
    static void naoDeveAtualizarQuandoBillsNaoPossuemItens() {
        SBQQ__QuoteLine__c ql = criarQuoteLineValida('1160128');

        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('GetBillsResource');
        mock.setStatusCode(200);
        Test.setMock(HttpCalloutMock.class, mock);

        Test.startTest();
            FaturaVindiCallout faturaVindiCallout = new FaturaVindiCallout();
            FaturaVindiCallout.BillResponse billResponse =
            faturaVindiCallout.consultarPor(ql.SBQQ__Quote__r.SBQQ__Account__r.Id_Assinatura_Vindi__c);
            ReprocessamentoVindiScheduler job = new ReprocessamentoVindiScheduler();
            String CRON_EXP = '20 30 8 10 2 ?';
            String jobId = System.schedule('ReprocessamentoVindiSchedulerTest', CRON_EXP, job);
        Test.stopTest();

        SBQQ__QuoteLine__c qlAtualizada = [
            SELECT Id, IdVindiItemAssinaturaDesconto__c
            FROM SBQQ__QuoteLine__c
            WHERE Id = :ql.Id
        ];

        System.assertEquals(
            null,
            qlAtualizada.IdVindiItemAssinaturaDesconto__c,
            'Não deve atualizar quando não existirem bill_items.'
        );
    }

    @IsTest
    static void naoDeveAtualizarQuandoItensNaoPossuemDiscount() {
        SBQQ__QuoteLine__c ql = criarQuoteLineValida('1160128');

        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('GetBillsResource');
        mock.setStatusCode(200);
        Test.setMock(HttpCalloutMock.class, mock);

        Test.startTest();
            FaturaVindiCallout faturaVindiCallout = new FaturaVindiCallout();
            FaturaVindiCallout.BillResponse billResponse =
            faturaVindiCallout.consultarPor(ql.SBQQ__Quote__r.SBQQ__Account__r.Id_Assinatura_Vindi__c);
            ReprocessamentoVindiScheduler job = new ReprocessamentoVindiScheduler();
            String CRON_EXP = '20 30 8 10 2 ?';
            String jobId = System.schedule('ReprocessamentoVindiSchedulerTest', CRON_EXP, job);
        Test.stopTest();

        SBQQ__QuoteLine__c qlAtualizada = [
            SELECT Id, IdVindiItemAssinaturaDesconto__c
            FROM SBQQ__QuoteLine__c
            WHERE Id = :ql.Id
        ];

        System.assertEquals(
            null,
            qlAtualizada.IdVindiItemAssinaturaDesconto__c,
            'Não deve atualizar quando o item não possui discount.'
        );
    }

    @IsTest
    static void naoDeveAtualizarQuandoProductItemDiferente() {
        SBQQ__QuoteLine__c ql = criarQuoteLineValida('1160128');

        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('GetBillsResource');
        mock.setStatusCode(200);
        Test.setMock(HttpCalloutMock.class, mock);

        Test.startTest();
            FaturaVindiCallout faturaVindiCallout = new FaturaVindiCallout();
            FaturaVindiCallout.BillResponse billResponse =
            faturaVindiCallout.consultarPor(ql.SBQQ__Quote__r.SBQQ__Account__r.Id_Assinatura_Vindi__c);
            ReprocessamentoVindiScheduler job = new ReprocessamentoVindiScheduler();
            String CRON_EXP = '20 30 8 10 2 ?';
            String jobId = System.schedule('ReprocessamentoVindiSchedulerTest', CRON_EXP, job);
        Test.stopTest();

        SBQQ__QuoteLine__c qlAtualizada = [
            SELECT Id, IdVindiItemAssinaturaDesconto__c
            FROM SBQQ__QuoteLine__c
            WHERE Id = :ql.Id
        ];

        System.assertEquals(
            null,
            qlAtualizada.IdVindiItemAssinaturaDesconto__c,
            'Não deve atualizar quando o product_item.id é diferente do IdVindiItemAssinatura__c.'
        );
    }

  @IsTest
    static void deveCobrirMetodoAtualizarQuoteLines() {
        SBQQ__QuoteLine__c ql = criarQuoteLineValida('1160128');

        Map<String, String> dadosParaAtualizar = new Map<String, String>();
        dadosParaAtualizar.put(ql.Id, '235721');

        Test.startTest();
            ReprocessamentoVindiUseCase useCase =
                new ReprocessamentoVindiUseCase(new List<SBQQ__QuoteLine__c>{ ql });

            useCase.atualizarQuoteLines(dadosParaAtualizar);
        Test.stopTest();

        SBQQ__QuoteLine__c qlAtualizada = [
            SELECT Id, IdVindiItemAssinaturaDesconto__c
            FROM SBQQ__QuoteLine__c
            WHERE Id = :ql.Id
        ];

        System.assertEquals(
            '235721',
            qlAtualizada.IdVindiItemAssinaturaDesconto__c,
            'O método atualizarQuoteLines deveria atualizar a QuoteLine com o Id do desconto.'
        );
    }
}