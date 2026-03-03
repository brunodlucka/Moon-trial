@isTest
public class ConverterDiariasControllerTest {

    @TestSetup
    public static void criarDadosTest() {
        Account conta = TestUtils.criarConta(true);
        Contact contato = TestUtils.criarContato(conta, true);

        Opportunity opp = TestUtils.criarOportunidade(conta, OpportunityPickListsValues.CARTAO_CREDITO, true);
        SBQQ__Quote__c quote = TestUtils.criarCotacao(opp, OpportunityPickListsValues.CARTAO_CREDITO, true);

        Product2 basico = TestUtils.criarProdutoBasicoDuplo();
        basico.Valor_Maximo__c = 161.37;
        Product2 completo = TestUtils.criarProdutoCompletoDuplo();
        completo.Valor_Maximo__c = 271.26;
        Product2 produtoConversao = TestUtils.criarProdutoTaxaDeConversao();
        List<Product2> listaProdutos = new List<Product2>{basico, completo, produtoConversao};
        insert listaProdutos;

        List<PricebookEntry> entradasPadrao = new List<PricebookEntry>();
        Id catalogoPadraoId = Test.getStandardPricebookId();
        PricebookEntry bookBasico = TestUtils.criarPricebookEntry(catalogoPadraoId, basico, 300.90);
        entradasPadrao.add(bookBasico);
        PricebookEntry bookCompleto = TestUtils.criarPricebookEntry(catalogoPadraoId, completo, 500.90);
        entradasPadrao.add(bookCompleto);
        insert entradasPadrao;

        List<SBQQ__QuoteLine__c> linhas = new List<SBQQ__QuoteLine__c>();
        SBQQ__QuoteLine__c linhaBasico = TestUtils.criarLinhaDeCotacao(quote, basico, bookBasico, 7);
        SBQQ__QuoteLine__c linhaCompleto = TestUtils.criarLinhaDeCotacao(quote, completo, bookCompleto, 10);
        linhas.add(linhaBasico);
        linhas.add(linhaCompleto);
        insert linhas;

        Contrato_Pai__c contratoPai = TestUtils.criarContratoPai(conta, true);
        Contract contratoFilho = TestUtils.criarContratoFilho(true, conta, contratoPai, Test.getStandardPricebookId(), quote.Id, opp.Id);

        List<SBQQ__Subscription__c> assinaturas = new List<SBQQ__Subscription__c>();
        SBQQ__Subscription__c assBasico = TestUtils.criarAssinatura(false, conta, basico, contratoFilho, linhaBasico);
        SBQQ__Subscription__c assCompleto = TestUtils.criarAssinatura(false, conta, completo, contratoFilho, linhaCompleto);
        assinaturas.add(assBasico);
        assinaturas.add(assCompleto);
        insert assinaturas;

        List<Asset> ativos = new List<Asset>();
        ativos.add(TestUtils.criarAtivo(false, conta, basico, assBasico));
        ativos.add(TestUtils.criarAtivo(false, conta, basico, assBasico));
        ativos.add(TestUtils.criarAtivo(false, conta, basico, assBasico));
        ativos.add(TestUtils.criarAtivo(false, conta, basico, assBasico));
        ativos.add(TestUtils.criarAtivo(false, conta, basico, assBasico));
        ativos.add(TestUtils.criarAtivo(false, conta, basico, assBasico));
        ativos.add(TestUtils.criarAtivo(false, conta, basico, assBasico));
        ativos.add(TestUtils.criarAtivo(false, conta, completo, assCompleto));
        ativos.add(TestUtils.criarAtivo(false, conta, completo, assCompleto));
        ativos.add(TestUtils.criarAtivo(false, conta, completo, assCompleto));
        ativos.add(TestUtils.criarAtivo(false, conta, completo, assCompleto));
        ativos.add(TestUtils.criarAtivo(false, conta, completo, assCompleto));
        ativos.add(TestUtils.criarAtivo(false, conta, completo, assCompleto));
        ativos.add(TestUtils.criarAtivo(false, conta, completo, assCompleto));
        ativos.add(TestUtils.criarAtivo(false, conta, completo, assCompleto));
        ativos.add(TestUtils.criarAtivo(false, conta, completo, assCompleto));
        ativos.add(TestUtils.criarAtivo(false, conta, completo, assCompleto));
        insert ativos;

        Entitlement direito = TestUtils.criarDireito(true, conta);
        Administracao_de_Assuntos__c assunto = TestUtils.criarAssunto(true, direito);

        Case caso = TestUtils.criarCaso(true, conta, contato, assunto);
        Resgate__c resgate = TestUtils.criarResgate(true, conta, caso);
        Item_de_resgate__c itemResgate = TestUtils.criarItemDeResgate(true, resgate);

        Request_Parameters__c request = new Request_Parameters__c();
        request.Name = 'ConsultaFaturaVindi';
        request.Endpoint__c = '/bills';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'GET';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'Vindi';
        insert request;

        Request_Parameters__c request2 = new Request_Parameters__c();
        request2.Name = 'CriaFaturaVindi';
        request2.Endpoint__c = '/bills';
        request2.Content_Type__c = 'Application/json';
        request2.Method__c = 'POST';
        request2.TimeOut__c = 20000;
        request2.Named_Credential__c = 'Vindi';
        insert request2;

        Request_Parameters__c request3 = new Request_Parameters__c();
        request3.Name = 'CancelarCobrancaVindi';
        request3.Endpoint__c = '/charges/';
        request3.Content_Type__c = 'Application/json';
        request3.Method__c = 'DELETE';
        request3.TimeOut__c = 20000;
        request3.Named_Credential__c = 'Vindi';
        insert request3;

        Request_Parameters__c request4 = new Request_Parameters__c();
        request4.Name = 'CriaMovimentoFinanceiroVindi';
        request4.Endpoint__c = '/movements';
        request4.Content_Type__c = 'Application/json';
        request4.Method__c = 'POST';
        request4.TimeOut__c = 20000;
        request4.Named_Credential__c = 'Vindi';
        insert request4;

        insert FaturaVindiCalloutFixtures.criarParametroDeConsultaDeFatura();
    }

    @isTest
    public static void consultarAssinaturasTest() {
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        Resgate__c resgate = TestUtils.obterPrimeiroResgateEncontrado();

        ConverterDiariasUseCase.DetalhesAssinaturaDTO detalhesAssinaturaDTO =  ConverterDiariasController.consultarAssinaturas(resgate.Id);

        System.assert(detalhesAssinaturaDTO.assinaturasDTO[0].diariasAUtilizar == 0, 'Diarias a utilizar deveria ser 0');
        System.assert(detalhesAssinaturaDTO.assinaturasDTO[0].diariasDisponiveis == 7, 'Diarias disponíveis deveria ser 7');
        System.assert(detalhesAssinaturaDTO.assinaturasDTO[0].valorCredito == 0.00, 'Valor crédito deveria ser 0.00');
        System.assert(detalhesAssinaturaDTO.assinaturasDTO[0].valorUnitario == 161.37, 'Valor unitário deveria ser 161.37');

        ConverterDiariasUseCase.DetalhesAssinaturaDTO detalhesAssinaturaDTORenovadas =  ConverterDiariasController.consultarAssinaturasRenovadas(resgate.Id);
    }

    @isTest
    public static void realizarAbatimentoDeFaturasEmAbertoTest() {
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        Resgate__c resgate = TestUtils.obterPrimeiroResgateEncontrado();
        Case caso = TestUtils.obterPrimeiroCasoEncontrado();

        ConverterDiariasUseCase.DetalhesAssinaturaDTO detalhesAssinaturaDTO = ConverterDiariasController.consultarAssinaturas(resgate.Id);

        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('GetBillsResource');
        mock.setStatusCode(200);
        Test.setMock(HttpCalloutMock.class, mock);

        System.assert(detalhesAssinaturaDTO.assinaturasDTO[0].diariasAUtilizar == 0, 'Diarias a utilizar deveria ser 0');
        System.assert(detalhesAssinaturaDTO.assinaturasDTO[0].diariasDisponiveis == 7, 'Diarias disponíveis deveria ser 7');
        System.assert(detalhesAssinaturaDTO.assinaturasDTO[0].valorCredito == 0.00, 'Valor crédito deveria ser 0.00');
        System.assert(detalhesAssinaturaDTO.assinaturasDTO[0].valorUnitario == 161.37, 'Valor unitário deveria ser 161.37');

        Test.startTest();
            detalhesAssinaturaDTO.valorCreditoTotal = 777.77;
            ConverterDiariasController.realizarAbatimentoDeFaturasEmAberto(detalhesAssinaturaDTO, resgate.Id, caso.Id);
        Test.stopTest();
        
    }

    @isTest
    public static void idResgateInvalidoDeveGerarLogExcecaoTest() {
        String idVazio = '';

        ConverterDiariasUseCase.DetalhesAssinaturaDTO detalhesAssinaturaDTO = ConverterDiariasController.consultarAssinaturas(idVazio);

        Log__c log = [SELECT Id, Name, Tipo__c FROM Log__c WHERE Tipo__c =: LogTipo.EXCECAO];
        System.assert(log != null, 'Deveria ter gerado um log de exceção');
    }

    @isTest
    public static void vincularAssetsEscolhidosAoResgateTest() {
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        Resgate__c resgate = TestUtils.obterPrimeiroResgateEncontrado();

        SBQQ__Subscription__c assBasico = [SELECT Id, Name, SBQQ__Account__c, SBQQ__Contract__c, SBQQ__Product__c, SBQQ__Product__r.ProductCode, SBQQ__Product__r.Name, SBQQ__StartDate__c, SBQQ__EndDate__c, SBQQ__Quantity__c, Status__c, SBQQ__ListPrice__c, SBQQ__NetPrice__c
                                            FROM SBQQ__Subscription__c 
                                            WHERE SBQQ__Product__r.ProductCode = 'BASICODUPLO'];

        SBQQ__Subscription__c assCompleto = [SELECT Id, Name, SBQQ__Account__c, SBQQ__Contract__c, SBQQ__Product__c, SBQQ__Product__r.ProductCode, SBQQ__Product__r.Name, SBQQ__StartDate__c, SBQQ__EndDate__c, SBQQ__Quantity__c, Status__c, SBQQ__ListPrice__c, SBQQ__NetPrice__c
                                            FROM SBQQ__Subscription__c 
                                            WHERE SBQQ__Product__r.ProductCode = 'COMPLETODUPLO'];

        List<Asset> assetsBasico = [SELECT Id, Name, AccountId, Resgate__c, SBQQ__CurrentSubscription__c, Price, Status, SBQQ__SubscriptionStartDate__c, SBQQ__SubscriptionEndDate__c 
                                    FROM Asset
                                    WHERE SBQQ__CurrentSubscription__c =: assBasico.Id LIMIT 2];

        List<Asset> assetsCompleto = [SELECT Id, Name, AccountId, Resgate__c, SBQQ__CurrentSubscription__c, Price, Status, SBQQ__SubscriptionStartDate__c, SBQQ__SubscriptionEndDate__c 
                                    FROM Asset
                                    WHERE SBQQ__CurrentSubscription__c =: assCompleto.Id LIMIT 2];

        for(Asset assetBasico : assetsBasico) {
            assetBasico.Status = AssetPickListsValues.DISPONIVEL;
        }
        update assetsBasico;

        for(Asset assetCompleto : assetsCompleto) {
            assetCompleto.Status = AssetPickListsValues.DISPONIVEL;
        }
        update assetsCompleto;

        System.assert(assetsBasico[0].Resgate__c == null, 'Não deveria haver vínculo com o Resgate antes da chamada do método');
        System.assert(assetsBasico[1].Resgate__c == null, 'Não deveria haver vínculo com o Resgate antes da chamada do método');
        System.assert(assetsCompleto[0].Resgate__c == null, 'Não deveria haver vínculo com o Resgate antes da chamada do método');
        System.assert(assetsCompleto[1].Resgate__c == null, 'Não deveria haver vínculo com o Resgate antes da chamada do método');

        ConverterDiariasUseCase.AssinaturaDTO assinaturaDTO1 = new ConverterDiariasUseCase.AssinaturaDTO();
        assinaturaDTO1.id = assBasico.Id;
        assinaturaDTO1.dataInicial = String.valueOf(assBasico.SBQQ__StartDate__c);
        assinaturaDTO1.dataFinal = String.valueOf(assBasico.SBQQ__EndDate__c);
        assinaturaDTO1.diariasAUtilizar = 2;
        assinaturaDTO1.diariasDisponiveis = Integer.valueOf(assBasico.SBQQ__Quantity__c);
        assinaturaDTO1.nomeAssinatura = assBasico.Name;
        assinaturaDTO1.nomeProduto = assBasico.SBQQ__Product__r.Name;
        assinaturaDTO1.valorCredito = 542.52;
        assinaturaDTO1.valorUnitario = 271.26;

        ConverterDiariasUseCase.AssinaturaDTO assinaturaDTO2 = new ConverterDiariasUseCase.AssinaturaDTO();
        assinaturaDTO2.id = assCompleto.Id;
        assinaturaDTO2.dataInicial = String.valueOf(assCompleto.SBQQ__StartDate__c);
        assinaturaDTO2.dataFinal = String.valueOf(assCompleto.SBQQ__EndDate__c);
        assinaturaDTO2.diariasAUtilizar = 2;
        assinaturaDTO2.diariasDisponiveis = Integer.valueOf(assCompleto.SBQQ__Quantity__c);
        assinaturaDTO2.nomeAssinatura = assCompleto.Name;
        assinaturaDTO2.nomeProduto = assCompleto.SBQQ__Product__r.Name;
        assinaturaDTO2.valorCredito = 701.00;
        assinaturaDTO2.valorUnitario = 350.50;

        List<ConverterDiariasUseCase.AssinaturaDTO> assinaturasDTO = new List<ConverterDiariasUseCase.AssinaturaDTO>{assinaturaDTO1, assinaturaDTO2};
        ConverterDiariasUseCase.DetalhesAssinaturaDTO detalhesAssinaturaDTO = new ConverterDiariasUseCase.DetalhesAssinaturaDTO();
        detalhesAssinaturaDTO.assinaturasDTO = assinaturasDTO;

        ConverterDiariasController.vincularAssetsEscolhidosAoResgate(detalhesAssinaturaDTO, resgate.Id);

        List<Asset> assetsBasico2 = [SELECT Id, Name, AccountId, Resgate__c, SBQQ__CurrentSubscription__c, Price, Status, SBQQ__SubscriptionStartDate__c, SBQQ__SubscriptionEndDate__c 
                                    FROM Asset
                                    WHERE SBQQ__CurrentSubscription__c =: assBasico.Id LIMIT 2];

        List<Asset> assetsCompleto2 = [SELECT Id, Name, AccountId, Resgate__c, SBQQ__CurrentSubscription__c, Price, Status, SBQQ__SubscriptionStartDate__c, SBQQ__SubscriptionEndDate__c 
                                    FROM Asset
                                    WHERE SBQQ__CurrentSubscription__c =: assCompleto.Id LIMIT 2];

        System.assert(assetsBasico2[0].Resgate__c == resgate.Id, 'Após a chamada do método, foi criado o vínculo com o Resgate');
        System.assert(assetsBasico2[1].Resgate__c == resgate.Id, 'Após a chamada do método, foi criado o vínculo com o Resgate');
        System.assert(assetsCompleto2[0].Resgate__c == resgate.Id, 'Após a chamada do método, foi criado o vínculo com o Resgate');
        System.assert(assetsCompleto2[1].Resgate__c == resgate.Id, 'Após a chamada do método, foi criado o vínculo com o Resgate');

        System.assert(assetsBasico2[0].Status == AssetPickListsValues.EM_CONVERSAO, 'Após a chamada do método, o status foi alterado para Em Conversão');
        System.assert(assetsBasico2[1].Status == AssetPickListsValues.EM_CONVERSAO, 'Após a chamada do método, o status foi alterado para Em Conversão');
        System.assert(assetsCompleto2[0].Status == AssetPickListsValues.EM_CONVERSAO, 'Após a chamada do método, o status foi alterado para Em Conversão');
        System.assert(assetsCompleto2[1].Status == AssetPickListsValues.EM_CONVERSAO, 'Após a chamada do método, o status foi alterado para Em Conversão');
    }

    @isTest
    public static void parametrosNulosDeveGerarLogExcecaoTest() {
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        Resgate__c resgate = TestUtils.obterPrimeiroResgateEncontrado();

        List<Asset> assets = [SELECT Id, Name, AccountId, Resgate__c, SBQQ__CurrentSubscription__c, Price, Status FROM Asset];
        for(Asset asset : assets) {
            asset.Status = AssetPickListsValues.INDISPONIVEL;
            asset.Resgate__c = null;
        }
        update assets;

        ConverterDiariasUseCase.DetalhesAssinaturaDTO detalhesAssinaturaDTO = new ConverterDiariasUseCase.DetalhesAssinaturaDTO();

        ConverterDiariasController.vincularAssetsEscolhidosAoResgate(null, null);

        Log__c log = [SELECT Id, Name, Tipo__c FROM Log__c WHERE Tipo__c =: LogTipo.EXCECAO];
        System.assert(log != null, 'Deveria ter gerado um log de exceção');
    }

    @isTest
    public static void consultarPagamentoTest() {
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        Resgate__c resgate = TestUtils.obterPrimeiroResgateEncontrado();

        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('GetBillResource');
        mock.setStatusCode(200);
        Test.setMock(HttpCalloutMock.class, mock);

        List<Asset> assets = [SELECT Id, Name, AccountId, Resgate__c, SBQQ__CurrentSubscription__c, Price, Status, SBQQ__SubscriptionStartDate__c, SBQQ__SubscriptionEndDate__c FROM Asset];

        for(Asset asset : assets) {
            asset.Resgate__c = resgate.Id;
            asset.Status = AssetPickListsValues.EM_CONVERSAO;
        }
        update assets;

        Test.startTest();
        ConverterDiariasUseCase.FaturaDTO faturaDTO =  ConverterDiariasController.consultarPagamento(resgate.Id);
        Test.stopTest();

        System.assertEquals('credit_card', faturaDTO.formaPagamento, 'Deveria ter retornado cartão de crédito como forma de pagamento');
        System.assertEquals('paid', faturaDTO.statusPagamento, 'Deveria ter retornado status igual a pago');
        System.assertEquals(true, faturaDTO.pagamentoRealizado, 'Deveria ter retornado verdadeiro para "pagamento realizado"');
        System.assertEquals('R$ 2070,42', faturaDTO.valor, 'Deveria ter retornado um valor de R$ 2070,42');
    }

    @isTest
    public static void consultarPagamentoComIdVIndiFaturaInvalidoDeveGerarLogExcecaoTest() {
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        Resgate__c resgate = TestUtils.obterPrimeiroResgateEncontrado();
        resgate.IdVindiFatura__c = '+';
        update resgate;

        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('GetBillFailResource');
        mock.setStatusCode(500);
        Test.setMock(HttpCalloutMock.class, mock);

        Test.startTest();
        ConverterDiariasUseCase.FaturaDTO faturaDTO =  ConverterDiariasController.consultarPagamento(resgate.Id);
        Test.stopTest();

        Log__c log = [SELECT Id, Name, Tipo__c FROM Log__c WHERE Tipo__c =: LogTipo.EXCECAO];
        System.assert(log != null, 'Deveria ter gerado um log de exceção'); 
    }
}