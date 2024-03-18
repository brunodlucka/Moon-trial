@isTest
public class ConsultaAssinaturasBotControllerTest {
    @TestSetup
    public static void criarDadosTesteConsulta() {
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
        SBQQ__Subscription__c assBasico = [SELECT Id, Name, SBQQ__Account__c, SBQQ__Product__c, SBQQ__ProductName__c, SBQQ__StartDate__c, SBQQ__EndDate__c, SBQQ__Quantity__c, Status__c, SBQQ__ListPrice__c, SBQQ__NetPrice__c, Valor_Total_Liquido_da_Assinatura__c, Valor_Mensal_da_Assinatura__c
                                                FROM SBQQ__Subscription__c 
                                                WHERE SBQQ__Product__r.ProductCode = 'BASICODUPLO'];

        SBQQ__Subscription__c assCompleto = [SELECT Id, Name, SBQQ__Account__c, SBQQ__Product__c, SBQQ__ProductName__c, SBQQ__StartDate__c, SBQQ__EndDate__c, SBQQ__Quantity__c, Status__c, SBQQ__ListPrice__c, SBQQ__NetPrice__c, Valor_Total_Liquido_da_Assinatura__c, Valor_Mensal_da_Assinatura__c
                                                FROM SBQQ__Subscription__c 
                                                WHERE SBQQ__Product__r.ProductCode = 'COMPLETODUPLO'];

        ConsultaAssinaturasBotController.BotInputs input = new ConsultaAssinaturasBotController.BotInputs();
        input.contaId = conta.Id;
        List<ConsultaAssinaturasBotController.BotOutputs> outputs = ConsultaAssinaturasBotController.iniciar(new List<ConsultaAssinaturasBotController.BotInputs> { input });

        System.assertEquals(2, outputs[0].assinaturas.size(), 'Deveria haver duas assinaturas');

        System.assertEquals(assBasico.Name, outputs[0].assinaturas[0].nome);
        System.assertEquals(assBasico.SBQQ__ProductName__c, outputs[0].assinaturas[0].nomeProduto);
        System.assertEquals('R$ 2.106,30', outputs[0].assinaturas[0].valorTotal);
        System.assertEquals('R$ ' + assBasico.Valor_Mensal_da_Assinatura__c.format(), outputs[0].assinaturas[0].valorMensal);
        System.assertEquals(Integer.valueOf(assBasico.SBQQ__Quantity__c), outputs[0].assinaturas[0].quantidade);
        System.assertEquals(assBasico.SBQQ__StartDate__c.format().substringBefore(' '), outputs[0].assinaturas[0].dataInicial);
        System.assertEquals(assBasico.SBQQ__EndDate__c.format().substringBefore(' '), outputs[0].assinaturas[0].dataFinal);

        System.assertEquals(assCompleto.Name, outputs[0].assinaturas[1].nome);
        System.assertEquals(assCompleto.SBQQ__ProductName__c, outputs[0].assinaturas[1].nomeProduto);
        System.assertEquals('R$ 5.009,00', outputs[0].assinaturas[1].valorTotal);
        System.assertEquals('R$ ' + assCompleto.Valor_Mensal_da_Assinatura__c.format(), outputs[0].assinaturas[1].valorMensal);
        System.assertEquals(Integer.valueOf(assCompleto.SBQQ__Quantity__c), outputs[0].assinaturas[1].quantidade);
        System.assertEquals(assCompleto.SBQQ__StartDate__c.format().substringBefore(' '), outputs[0].assinaturas[1].dataInicial);
        System.assertEquals(assCompleto.SBQQ__EndDate__c.format().substringBefore(' '), outputs[0].assinaturas[1].dataFinal);
    }

    @isTest
    public static void cenarioExcecaoTest() {
        List<ConsultaAssinaturasBotController.BotOutputs> outputs = ConsultaAssinaturasBotController.iniciar(new List<ConsultaAssinaturasBotController.BotInputs>());

        System.assert(outputs.isEmpty());

        Log__c log = [SELECT Id, Name, Tipo__c FROM Log__c WHERE Tipo__c =: LogTipo.EXCECAO LIMIT 1];
        System.assert(log != null, 'Deveria ter gerado um log de exceção');
    }
}