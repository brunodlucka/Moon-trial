@isTest
public class ConsultaDiariasBotControllerTest {

    @TestSetup
    public static void criarDadosTesteConsulta() {
        TriggerFlow__c triggerFlow = new TriggerFlow__c();
        triggerFlow.Assinatura_Flow__c = true;
        triggerFlow.Contrato_Flow__c = false;
        insert triggerFlow;
        
        Account conta = TestUtils.criarConta(true);
        Contact contato = TestUtils.criarContato(conta, true);

        Opportunity opp = TestUtils.criarOportunidade(conta, OpportunityPickListsValues.CARTAO_CREDITO, true);
        SBQQ__Quote__c quote = TestUtils.criarCotacao(opp, OpportunityPickListsValues.CARTAO_CREDITO, QuotePickListsValues.ADESAO, true);

        Product2 basico = TestUtils.criarProdutoBasicoDuplo();
        Product2 completo = TestUtils.criarProdutoCompletoDuplo();
        List<Product2> listaProdutos = new List<Product2>{basico, completo};
        insert listaProdutos;

        Id catalogoPadraoId = Test.getStandardPricebookId();
        PricebookEntry bookBasico = TestUtils.criarPricebookEntry(catalogoPadraoId, basico, 300.90);
        PricebookEntry bookCompleto = TestUtils.criarPricebookEntry(catalogoPadraoId, completo, 500.90);
        List<PricebookEntry> entradasPadrao = new List<PricebookEntry>{bookBasico, bookCompleto};
        insert entradasPadrao;

        SBQQ__QuoteLine__c linhaBasico = TestUtils.criarLinhaDeCotacao(quote, basico, bookBasico, 7);
        SBQQ__QuoteLine__c linhaCompleto = TestUtils.criarLinhaDeCotacao(quote, completo, bookCompleto, 10);
        List<SBQQ__QuoteLine__c> linhas = new List<SBQQ__QuoteLine__c>{linhaBasico, linhaCompleto};
        insert linhas;

        Contrato_Pai__c contratoPai = TestUtils.criarContratoPai(conta, false);
        contratoPai.Isento_Taxa_Adesao__c = true;
        insert contratoPai;

        Contract contratoFilho = TestUtils.criarContratoFilho(true, conta, contratoPai, catalogoPadraoId, quote.Id, opp.Id);

        SBQQ__Subscription__c assBasico = TestUtils.criarAssinatura(false, conta, basico, contratoFilho, linhaBasico);
        SBQQ__Subscription__c assCompleto = TestUtils.criarAssinatura(false, conta, completo, contratoFilho, linhaCompleto);
        List<SBQQ__Subscription__c> assinaturas = new List<SBQQ__Subscription__c>{assBasico, assCompleto};
        insert assinaturas;
    }

    @isTest
    public static void consultarDaContaTest() {
        Account conta = TestUtils.obterPrimeiraContaEncontrada();

        // os ativos já estão sendo criados por um flow quando uma assinatura é criada, por isso não precisei criá-los no TestSetup
        List<Asset> ativos = [SELECT Id, Name, Status, Product2Id, AccountId, SBQQ__CurrentSubscription__c FROM Asset];
        for(Asset asset : ativos) {
            asset.Status = AssetPickListsValues.DISPONIVEL;
        }
        update ativos;

        ConsultaDiariasBotController.BotInputs input = new ConsultaDiariasBotController.BotInputs();
        input.contaId = conta.Id;
        input.tipoOperacao = 'CONTA';

        List<ConsultaDiariasBotController.BotOutputs> outputs = ConsultaDiariasBotController.iniciar(new List<ConsultaDiariasBotController.BotInputs>{input});

        System.assertEquals(17, outputs[0].ativos.size(), 'Deveria ter um total de 17 ativos');
        System.assertEquals(17, outputs[0].numAtivosDisponiveis, 'Deveria ter 17 ativos disponíveis');
        System.assertEquals(0, outputs[0].numAtivosUtilizados, 'Não deveria ter nenhum ativo utilizado');
    }

    @isTest
    public static void consultarDaContaComAtivosUtilizadosTest() {
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        List<Asset> ativos = [SELECT Id, Name, Status FROM Asset LIMIT 8];
        for(Asset asset : ativos) {
            asset.Status = AssetPickListsValues.UTILIZADO;
        }
        update ativos;

        ativos = [SELECT Id, Name, Status FROM Asset WHERE Status =: AssetPickListsValues.INDISPONIVEL];
        for(Asset asset : ativos) {
            asset.Status = AssetPickListsValues.DISPONIVEL;
        }
        update ativos;

        ConsultaDiariasBotController.BotInputs input = new ConsultaDiariasBotController.BotInputs();
        input.contaId = conta.Id;
        input.tipoOperacao = 'CONTA';

        List<ConsultaDiariasBotController.BotOutputs> outputs = ConsultaDiariasBotController.iniciar(new List<ConsultaDiariasBotController.BotInputs>{input});

        System.assertEquals(17, outputs[0].ativos.size(), 'Deveria ter um total de 17 ativos');
        System.assertEquals(9, outputs[0].numAtivosDisponiveis, 'Deveria ter 9 ativos disponíveis');
        System.assertEquals(8, outputs[0].numAtivosUtilizados, 'Deveria ter 8 ativos utilizados');
    }

    @isTest
    public static void consultarDaAssinaturaTest() {
        SBQQ__Subscription__c assBasico = [SELECT Id, Name, SBQQ__Account__c, SBQQ__ProductName__c, Valor_Total_Liquido_da_Assinatura__c, Valor_Mensal_da_Assinatura__c, SBQQ__StartDate__c, SBQQ__EndDate__c, SBQQ__Quantity__c, Status__c
                                                FROM SBQQ__Subscription__c 
                                                WHERE SBQQ__Product__r.ProductCode = 'BASICODUPLO'];

        ConsultaAssinaturasBotUseCase.Assinatura assinatura = new ConsultaAssinaturasBotUseCase.Assinatura();
        assinatura.id = assBasico.Id;
        assinatura.nome = assBasico.Name;
        assinatura.nomeProduto = assBasico.SBQQ__ProductName__c;
        assinatura.valorTotal = 'R$ ' + assBasico.Valor_Total_Liquido_da_Assinatura__c.format();
        assinatura.valorMensal = 'R$ ' + assBasico.Valor_Mensal_da_Assinatura__c.format();
        assinatura.quantidade = Integer.valueOf(assBasico.SBQQ__Quantity__c);
        assinatura.dataInicial = assBasico.SBQQ__StartDate__c.format().substringBefore(' ');
        assinatura.dataFinal = assBasico.SBQQ__EndDate__c.format().substringBefore(' ');

        List<Asset> ativos = [SELECT Id, Name, Status, SBQQ__CurrentSubscription__c FROM Asset WHERE SBQQ__CurrentSubscription__c =: assinatura.id];

        for(Asset asset : ativos) {
            asset.Status = AssetPickListsValues.DISPONIVEL;
        }
        update ativos;

        ConsultaDiariasBotController.BotInputs input = new ConsultaDiariasBotController.BotInputs();
        input.assinatura = assinatura;
        input.tipoOperacao = 'ASSINATURA';

        List<ConsultaDiariasBotController.BotOutputs> outputs = ConsultaDiariasBotController.iniciar(new List<ConsultaDiariasBotController.BotInputs>{input});

        System.assertEquals(7, outputs[0].ativos.size(), 'Deveria ter um total de 7 ativos');
        System.assertEquals(7, outputs[0].numAtivosDisponiveis, 'Deveria ter 7 ativos disponíveis');
        System.assertEquals(0, outputs[0].numAtivosUtilizados, 'Não deveria ter nenhum ativo utilizado');
    }

    @isTest
    public static void consultarDaAssinaturaComAtivosUtilizadosTest() {
        SBQQ__Subscription__c assBasico = [SELECT Id, Name, SBQQ__Account__c, SBQQ__ProductName__c, Valor_Total_Liquido_da_Assinatura__c, Valor_Mensal_da_Assinatura__c, SBQQ__StartDate__c, SBQQ__EndDate__c, SBQQ__Quantity__c, Status__c
                                                FROM SBQQ__Subscription__c 
                                                WHERE SBQQ__Product__r.ProductCode = 'BASICODUPLO'];

        ConsultaAssinaturasBotUseCase.Assinatura assinatura = new ConsultaAssinaturasBotUseCase.Assinatura();
        assinatura.id = assBasico.Id;
        assinatura.nome = assBasico.Name;
        assinatura.nomeProduto = assBasico.SBQQ__ProductName__c;
        assinatura.valorTotal = 'R$ ' + assBasico.Valor_Total_Liquido_da_Assinatura__c.format();
        assinatura.valorMensal = 'R$ ' + assBasico.Valor_Mensal_da_Assinatura__c.format();
        assinatura.quantidade = Integer.valueOf(assBasico.SBQQ__Quantity__c);
        assinatura.dataInicial = assBasico.SBQQ__StartDate__c.format().substringBefore(' ');
        assinatura.dataFinal = assBasico.SBQQ__EndDate__c.format().substringBefore(' ');

        List<Asset> ativos = [SELECT Id, Name, Status, SBQQ__CurrentSubscription__c FROM Asset WHERE SBQQ__CurrentSubscription__c =: assinatura.id LIMIT 3];
        for(Asset asset : ativos) {
            asset.Status = AssetPickListsValues.UTILIZADO;
        }
        update ativos;

        ativos = [SELECT Id, Name, Status FROM Asset WHERE Status =: AssetPickListsValues.INDISPONIVEL];
        for(Asset asset : ativos) {
            asset.Status = AssetPickListsValues.DISPONIVEL;
        }
        update ativos;

        ConsultaDiariasBotController.BotInputs input = new ConsultaDiariasBotController.BotInputs();
        input.assinatura = assinatura;
        input.tipoOperacao = 'ASSINATURA';

        List<ConsultaDiariasBotController.BotOutputs> outputs = ConsultaDiariasBotController.iniciar(new List<ConsultaDiariasBotController.BotInputs>{input});

        System.assertEquals(7, outputs[0].ativos.size(), 'Deveria ter um total de 7 ativos');
        System.assertEquals(4, outputs[0].numAtivosDisponiveis, 'Deveria ter 4 ativos disponíveis');
        System.assertEquals(3, outputs[0].numAtivosUtilizados, 'Deveria ter 3 ativos utilizados');
    }

    @isTest
    public static void cenarioExcecaoTest() {
        List<ConsultaDiariasBotController.BotOutputs> outputs = ConsultaDiariasBotController.iniciar(new List<ConsultaDiariasBotController.BotInputs>());

        System.assert(outputs.isEmpty());

        Log__c log = [SELECT Id, Name, Tipo__c FROM Log__c WHERE Tipo__c =: LogTipo.EXCECAO LIMIT 1];
        System.assert(log != null, 'Deveria ter gerado um log de exceção');
    }
}