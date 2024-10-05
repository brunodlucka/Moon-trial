@isTest
public class ExecutarMigracaoPlanoTest {

    @TestSetup
    static void makeData() {
        TriggerFlow__c tf = new TriggerFlow__c();
        tf.Assinatura_Flow__c = true;
        tf.Contrato_Flow__c = false;
        insert tf;

        Account conta = TestUtils.criarConta(true);
        Contact contato = TestUtils.criarContato(conta, true);

        Product2 basico = TestUtils.criarProdutoBasicoDuplo();
        insert basico;

        PricebookEntry entradaPadrao = TestUtils.criarPricebookEntry(Test.getStandardPricebookId(), basico, 150);
        insert entradaPadrao;

        Product2 completo = TestUtils.criarProdutoCompletoDuplo();
        insert completo;

        PricebookEntry entradaPadrao2 = TestUtils.criarPricebookEntry(Test.getStandardPricebookId(), completo, 300);
        insert entradaPadrao2;

        Opportunity opp = TestUtils.criarOportunidade(conta, OpportunityPickListsValues.CARTAO_CREDITO, false);
        opp.StageName = OpportunityPickListsValues.FECHADOGANHO;
        insert opp;
        
        SBQQ__Quote__c quote = TestUtils.criarCotacao(opp, OpportunityPickListsValues.CARTAO_CREDITO, false);
        insert quote;

        SBQQ__QuoteLine__c linhaBasico = TestUtils.criarLinhaDeCotacao(quote, basico, entradaPadrao, 7);
        insert linhaBasico;

        Contrato_Pai__c contratoPai = TestUtils.criarContratoPai(conta, true);

        Contract contratoFilho = TestUtils.criarContratoFilho(false, conta, contratoPai, Test.getStandardPricebookId(), quote.Id, opp.Id);
        contratoFilho.StartDate = Date.today().addMonths(-10);
        insert contratoFilho;

        SBQQ__Subscription__c assBasico = TestUtils.criarAssinatura(false, conta, basico, contratoFilho, linhaBasico);
        assBasico.DiariasNaoUtilizadas__c = 7;
        insert assBasico;

        List<Asset> ativos = new List<Asset>();
        ativos.add(TestUtils.criarAtivo(false, conta, basico, assBasico));
        ativos.add(TestUtils.criarAtivo(false, conta, basico, assBasico));
        ativos.add(TestUtils.criarAtivo(false, conta, basico, assBasico));
        ativos.add(TestUtils.criarAtivo(false, conta, basico, assBasico));
        ativos.add(TestUtils.criarAtivo(false, conta, basico, assBasico));
        ativos.add(TestUtils.criarAtivo(false, conta, basico, assBasico));
        ativos.add(TestUtils.criarAtivo(false, conta, basico, assBasico));
        insert ativos;

        Entitlement direito = TestUtils.criarDireito(true, conta);
        Administracao_de_Assuntos__c assunto = TestUtils.criarAssunto(false, direito);
        assunto.Id_externo__c = 'AS-0101';
        insert assunto;
    }

    @isTest
    public static void deveExecutarMigracaoPlanoVigenteComSucessoTest() {
        Resgate__c resgateConversao = new Resgate__c();
        resgateConversao.RecordTypeId = ResgateTipoDeRegistro.CONVERSAO;
        insert resgateConversao;

        Resgate__c resgateReserva = new Resgate__c();
        resgateConversao.RecordTypeId = ResgateTipoDeRegistro.RESERVA;
        insert resgateReserva;

        SBQQ__Subscription__c sub = TestUtils.obterPrimeiraAssinaturaEncontrada();

        List<Asset> ativos = [SELECT Id FROM Asset LIMIT 2];
        ativos[0].Resgate__c = resgateReserva.Id;
        ativos[0].Status = 'Reservado';
        ativos[0].Valor_de_resgate__c = 100;

        ativos[1].Resgate__c = resgateConversao.Id;
        ativos[1].Status = 'Em conversão';
        ativos[1].Valor_de_resgate__c = 100;
        update ativos;

        Product2 prodCompleto = [SELECT Id FROM Product2 WHERE ProductCode = 'COMPLETODUPLO' LIMIT 1];

        MigracaoPlano__b itemMigracao = new MigracaoPlano__b(
            AssinaturaAtual__c = sub.Id,
            QuantidadeTotal__c = 7,
            QuantidadeDisponivel__c = 4,
            QuantidadeReservada__c = 2,
            ProdutoNovo__c = prodCompleto.Id,
            NovaQuantidadeTotal__c = 5,
            NovaQuantidadeRenovacao__c = 5,
            NovaQuantidadeDisponivel__c = 2,
            NovaQuantidadeReservada__c = 2
        );

        MigracaoPlanoVindi__b itemPreviewVindi = new MigracaoPlanoVindi__b(
            Assinatura__c = sub.Id, 
            CiclosUtilizados__c = 1, 
            Ciclos__c = 12, 
            ValorDescontoRestante__c = 50
        );

        MigracaoPlanoAssinaturasReservadas__b itemPreviewReservada = new MigracaoPlanoAssinaturasReservadas__b(
            AssinaturaAtual__c = sub.Id,
            Resgate__c = resgateReserva.Id,
            NovaQuantidadeConversao__c = 0,
            NovaQuantidadeReservada__c = 1
        );

        MigracaoPlanoAssinaturasReservadas__b itemPreviewReservadaConversao = new MigracaoPlanoAssinaturasReservadas__b(
            AssinaturaAtual__c = sub.Id,
            Resgate__c = resgateConversao.Id,
            NovaQuantidadeConversao__c = 1,
            NovaQuantidadeReservada__c = 0
        );

        ExecutarMigracaoPlano execMigracao = new ExecutarMigracaoPlano(itemMigracao);
        execMigracao.itensMigracaoReservado = new List<MigracaoPlanoAssinaturasReservadas__b> { itemPreviewReservada, itemPreviewReservadaConversao };
        execMigracao.itensMigracaoVindi = new List<MigracaoPlanoVindi__b> { itemPreviewVindi };

        Test.startTest();
        execMigracao.executar();
        Test.stopTest();

        Case casoCriado = [SELECT Id FROM Case LIMIT 1];

        Assert.isNotNull(casoCriado, 'deve ter criado um caso de migração no final da execução.');
    }

    @isTest
    public static void deveExecutarMigracaoPlanoRenovadaComSucessoTest() {
        SBQQ__Subscription__c sub = TestUtils.obterPrimeiraAssinaturaEncontrada();
        sub.SBQQ__RenewedDate__c = Date.today();
        update sub;

        Product2 prodCompleto = [SELECT Id FROM Product2 WHERE ProductCode = 'COMPLETODUPLO' LIMIT 1];

        MigracaoPlano__b itemMigracao = new MigracaoPlano__b(
            AssinaturaAtual__c = sub.Id,
            QuantidadeTotal__c = 7,
            QuantidadeDisponivel__c = 7,
            QuantidadeReservada__c = 0,
            ProdutoNovo__c = prodCompleto.Id,
            NovaQuantidadeTotal__c = 5,
            NovaQuantidadeRenovacao__c = 5,
            NovaQuantidadeDisponivel__c = 5,
            NovaQuantidadeReservada__c = 0
        );

        ExecutarMigracaoPlano execMigracao = new ExecutarMigracaoPlano(itemMigracao);

        Test.startTest();
        execMigracao.executar();
        Test.stopTest();

        Case casoCriado = [SELECT Id FROM Case LIMIT 1];

        Assert.isNotNull(casoCriado, 'deve ter criado um caso de migração no final da execução.');
    }
}