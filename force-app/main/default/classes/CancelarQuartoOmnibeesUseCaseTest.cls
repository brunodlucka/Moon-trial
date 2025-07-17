@isTest
public class CancelarQuartoOmnibeesUseCaseTest {
    
    @TestSetup
    static void makeData() {
        Account conta = TestUtils.criarConta(true);
        Contact contato = TestUtils.criarContato(conta, true);
        Entitlement direito = TestUtils.criarDireito(true, conta);
        Administracao_de_Assuntos__c assunto = TestUtils.criarAssunto(true, direito);
        Case caso = TestUtils.criarCaso(true, conta, contato, assunto);

        Opportunity opp = TestUtils.criarOportunidade(conta, OpportunityPickListsValues.CARTAO_CREDITO, true);
        opp.StageName =OpportunityPickListsValues.FECHADOGANHO;
        update opp;
        
        SBQQ__Quote__c quote = TestUtils.criarCotacao(opp, OpportunityPickListsValues.CARTAO_CREDITO, true);

        Product2 basico = TestUtils.criarProdutoBasicoDuplo();
        basico.Valor_Maximo__c = 161.37;
        basico.IdVindi__c = '172758';
        insert basico;

        Pricebook2 catalogoRenovacao = new Pricebook2();
        catalogoRenovacao.Name = 'Renovação';
        catalogoRenovacao.IsActive = true;
        insert catalogoRenovacao;

        PricebookEntry entradaPadrao = TestUtils.criarPricebookEntry(Test.getStandardPricebookId(), basico, 300.90);
        PricebookEntry entradaRenovacao = TestUtils.criarPricebookEntry(catalogoRenovacao.Id, basico, 310.90);
        insert new List<PricebookEntry>{entradaPadrao, entradaRenovacao};

        SBQQ__QuoteLine__c linhaBasico = TestUtils.criarLinhaDeCotacao(quote, basico, entradaRenovacao, 7);
        linhaBasico.IdVindiItemAssinatura__c = '799523';
        insert linhaBasico;

        Contrato_Pai__c contratoPai = TestUtils.criarContratoPai(conta, true);
        Contract contratoFilho = TestUtils.criarContratoFilho(false, conta, contratoPai, catalogoRenovacao.Id, quote.Id, opp.Id);
        contratoFilho.StartDate = Date.today().addMonths(-10);
        insert contratoFilho;

        SBQQ__Subscription__c assBasico = TestUtils.criarAssinatura(false, conta, basico, contratoFilho, linhaBasico);
        assBasico.DiariasNaoUtilizadas__c = 7;
        insert assBasico;

        Administracao_Hotelaria__c localizacao = TestUtils.criarAdministracaoDeHotelaria(true);
        Administracao_Hotelaria__c hotel = TestUtils.criarHotel(true, localizacao);

        Resgate__c resgate = TestUtils.criarResgate(false, conta, caso);
        resgate.Valor__c = 1000;
        resgate.Administracao_Hotelaria__c = hotel.Id;
        resgate.Numero_da_reserva__c = 'RES000001';
        resgate.Check_in__c = Datetime.now().addDays(30);
        resgate.Check_out__c = Datetime.now().addDays(31);
        resgate.ValorComplemento__c = 150;
        insert resgate;

        Item_de_resgate__c item = TestUtils.criarQuartoDaReserva(false, resgate);
        item.IndexNumber__c = 'RES000001/1';
        item.Valor__c = 1000;
        item.Status__c = ItemDeResgatePickListsValues.STATUS_CONFIRMADO;
        insert item;

        Item_de_resgate__c item2 = TestUtils.criarQuartoDaReserva(false, resgate);
        item2.IndexNumber__c = 'RES000001/2';
        item2.Valor__c = 1000;
        item2.Status__c = ItemDeResgatePickListsValues.STATUS_CONFIRMADO;
        insert item2;
        
        List<Asset> ativos = new List<Asset>();
            ativos.add(TestUtils.criarAtivo(false, conta, basico, assBasico));
            ativos.add(TestUtils.criarAtivo(false, conta, basico, assBasico));
            ativos.add(TestUtils.criarAtivo(false, conta, basico, assBasico));
            ativos.add(TestUtils.criarAtivo(false, conta, basico, assBasico));
            ativos.add(TestUtils.criarAtivo(false, conta, basico, assBasico));
            ativos.add(TestUtils.criarAtivo(false, conta, basico, assBasico));
            ativos.add(TestUtils.criarAtivo(false, conta, basico, assBasico));

        for (Asset ativo : ativos) {
            ativo.Resgate__c = resgate.Id;
            ativo.Status = AssetPickListsValues.RESERVADO;
        }
        insert ativos;

        Request_Parameters__c request = new Request_Parameters__c();
        request.Name = 'CancelarReservaDeHotelOmnibees';
        request.Endpoint__c = '/api/Pull/SendHotelResCancel';
        request.Content_Type__c = 'application/json';
        request.Method__c = 'POST';
        request.TimeOut__c = 120000;
        request.Named_Credential__c = 'Omnibees';
        insert request;
    }

    @isTest
    public static void deveCancelarQuartoOmnibeesSucessoTest() {
        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();

        StaticResourceCalloutMock mockCancelar = new StaticResourceCalloutMock();
        mockCancelar.setStaticResource('PostCancelarReservaOmnibeesResource');
        multiStaticMock.addRequestMock('callout:Omnibees/api/Pull/SendHotelResCancel', mockCancelar);

        Test.setMock(HttpCalloutMock.class, multiStaticMock);

        Item_de_resgate__c itemDeResgate = obterItemDeResgate();
        List<String> itensDeResgateIds = new List<String> { itemDeResgate.Id };

        Test.startTest();
        Boolean retorno = new CancelarQuartoOmnibeesUseCase(itensDeResgateIds).executar();
        Test.stopTest();

        Item_de_resgate__c itemDeResgateAtualizado = obterItemDeResgateCancelado();
        Resgate__c resgateAtualizado = obterResgate();

        Assert.isTrue(retorno);
        Assert.areEqual(0, resgateAtualizado.Valor__c);
        Assert.areEqual(ItemDeResgatePickListsValues.STATUS_CANCELADO, itemDeResgateAtualizado.Status__c);
    }

    private static Item_de_resgate__c obterItemDeResgate() {
        return [SELECT Id, Status__c FROM Item_de_resgate__c LIMIT 1];
    }

    private static Item_de_resgate__c obterItemDeResgateCancelado() {
        return [SELECT Id, Status__c FROM Item_de_resgate__c WHERE Status__c = :ItemDeResgatePickListsValues.STATUS_CANCELADO LIMIT 1];
    }

    private static Resgate__c obterResgate() {
        return [SELECT Id, Status__c, Valor__c FROM Resgate__c LIMIT 1];
    }
}