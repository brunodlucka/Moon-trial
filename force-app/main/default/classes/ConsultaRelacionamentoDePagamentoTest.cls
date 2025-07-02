@isTest
public class ConsultaRelacionamentoDePagamentoTest {
    @TestSetup
    static void makeData(){

        String FORMA_DE_PAGAMENTO = 'Cartão de Crédito';
        Integer DIARIAS = 7;
        Decimal PRECO = 30.0;
        String idVindi = '12345';
        String idFaturaVindi = '678910';
        Product2 produto = TestUtils.criarProdutoCompletoDuplo();
        insert produto;

        Account conta = TestUtils.criarConta(true);
        conta.Id_Vindi__c = idVindi;
        update conta;

        Contact contato = TestUtils.criarContato(conta, true);
        Contrato_Pai__c contratoPai = TestUtils.criarContratoPai(conta, true);
        Contract contratoFilho = TestUtils.criarContratoFilho(true, conta, contratoPai, Test.getStandardPricebookId());
        SBQQ__Subscription__c assinatura = TestUtils.criarAssinatura(true, conta, produto, contratoFilho);
        Entitlement direito = TestUtils.criarDireito(true, conta);
        Administracao_de_Assuntos__c assunto = TestUtils.criarAssunto(true, direito);
        Case caso = TestUtils.criarCaso(true, conta, contato, assunto);

        Opportunity op = TestUtils.criarOportunidade(conta, FORMA_DE_PAGAMENTO, true);
        SBQQ__Quote__c cotacao = TestUtils.criarCotacao(op, FORMA_DE_PAGAMENTO, true);

        PricebookEntry pbe = TestUtils.criarPricebookEntry(Test.getStandardPricebookId(), produto, PRECO);
        insert pbe;
        SBQQ__QuoteLine__c quoteLine = TestUtils.criarLinhaDeCotacao(cotacao, produto, pbe, DIARIAS);
        quoteLine.IdVindiItemAssinatura__c = idVindi;
        quoteLine.DocEntry__c = '123123';
        quoteLine.TransNum__c = '234234';
        insert quoteLine;

        assinatura.SBQQ__QuoteLine__c = quoteLine.Id;
        assinatura.SBQQ__OriginalQuoteLine__c = quoteLine.Id;
        update assinatura;

        List<Item_de_manutencao__c> listItensDeManutencao = new List<Item_de_manutencao__c>();
        
        Item_de_manutencao__c itemDeManutMulta = new Item_de_manutencao__c();
        itemDeManutMulta.Assinatura__c = assinatura.Id;
        itemDeManutMulta.Conta__c = conta.Id;
        itemDeManutMulta.Caso__c = caso.Id;
        itemDeManutMulta.RecordTypeId = ItemDeManutencaoTipoDeRegistro.MULTA;
        itemDeManutMulta.Valor__c = 200;
        itemDeManutMulta.IdFaturaVindi__c = idFaturaVindi;
        itemDeManutMulta.ValorLiquido__c = 222;
        itemDeManutMulta.DocEntry__c = '123123';
        listItensDeManutencao.add(itemDeManutMulta);

        Item_de_manutencao__c itemDeManutDiariasUtilizadas = new Item_de_manutencao__c();
        itemDeManutDiariasUtilizadas.Assinatura__c = assinatura.Id;
        itemDeManutDiariasUtilizadas.Conta__c = conta.Id;
        itemDeManutDiariasUtilizadas.Caso__c = caso.Id;
        itemDeManutDiariasUtilizadas.RecordTypeId = ItemDeManutencaoTipoDeRegistro.DIARIAS_UTILIZADAS;
        itemDeManutDiariasUtilizadas.Valor__c = 500;
        itemDeManutDiariasUtilizadas.DocEntry__c = '123123';
        listItensDeManutencao.add(itemDeManutDiariasUtilizadas);

        Item_de_manutencao__c itemDeManutencaoSemRelacionamentoSap = new Item_de_manutencao__c();
        itemDeManutencaoSemRelacionamentoSap.Assinatura__c = assinatura.Id;
        itemDeManutencaoSemRelacionamentoSap.Conta__c = conta.Id;
        itemDeManutencaoSemRelacionamentoSap.Caso__c = caso.Id;
        itemDeManutencaoSemRelacionamentoSap.RecordTypeId = ItemDeManutencaoTipoDeRegistro.TAXA_DE_PRORROGACAO;
        itemDeManutencaoSemRelacionamentoSap.Valor__c = 500;
        itemDeManutencaoSemRelacionamentoSap.IdVindi__c = '12345678';
        listItensDeManutencao.add(itemDeManutencaoSemRelacionamentoSap);

        Item_de_manutencao__c itemDeManutencaoMultaNaoCompensatoria = new Item_de_manutencao__c();
        itemDeManutencaoMultaNaoCompensatoria.Assinatura__c = assinatura.Id;
        itemDeManutencaoMultaNaoCompensatoria.Conta__c = conta.Id;
        itemDeManutencaoMultaNaoCompensatoria.Caso__c = caso.Id;
        itemDeManutencaoMultaNaoCompensatoria.RecordTypeId = ItemDeManutencaoTipoDeRegistro.MULTA_NAO_COMPENSATORIA;
        itemDeManutencaoMultaNaoCompensatoria.Valor__c = 500;
        itemDeManutencaoMultaNaoCompensatoria.IdVindi__c = '12345677';
        itemDeManutencaoMultaNaoCompensatoria.DocEntry__c = '123123';
        listItensDeManutencao.add(itemDeManutencaoMultaNaoCompensatoria);

        insert listItensDeManutencao;
    }

    @isTest 
    public static void webhookComResultadoTest(){

        RestRequest request = new RestRequest();
        RestResponse response = new RestResponse();
        request.httpMethod = 'POST';
        request.addHeader('Content-Type', 'application/json');
        request.requestUri = '/services/apexrest/ConsultaRelacionamentoPagamento';
        request.params.put('idVindi', '12345');
        request.params.put('idFatura', '678910');
        RestContext.request = request;
        RestContext.response = response;

        List<SBQQ__QuoteLine__c> linhas = [SELECT Id,
                       IdVindiItemAssinatura__c,
                       DocEntry__c,  
                       SBQQ__Quote__r.SBQQ__Account__r.Id_SAP_txt__c, 
                       SBQQ__Quote__r.SBQQ__Account__r.Id_SAP__c, 
                       SBQQ__Quote__r.SBQQ__Account__r.Id_Vindi__c, 
                       SBQQ__Quote__r.SBQQ__Account__r.Numero_do_Documento_1__c,
                       (SELECT ID, Name FROM SBQQ__Subscriptions__r)
            FROM SBQQ__QuoteLine__c];

        Resgate__c resgate = new Resgate__c();
        resgate.IdVindiComplemento__c = '12345';
        resgate.DocEntryParcelaoComplemento__c = '34567';
        List<Resgate__c> resgates = new List<Resgate__c>{resgate};

        Test.startTest();
            WebhookConsultaRelacionamentoDePagamento.obterRelacionamentosDePagamento();

            RetornoRelacionamentoDePagamentoUseCase useCase = new RetornoRelacionamentoDePagamentoUseCase(linhas, new List<Item_de_manutencao__c>(), resgates);
            String bodyRetorno = useCase.construirResultado();
        Test.stopTest();

        System.AssertEquals(response.statusCode, 200);

    }

    @isTest 
    public static void webhookSemResultadoTest(){

        RestRequest request = new RestRequest();
        RestResponse response = new RestResponse();
        request.httpMethod = 'POST';
        request.addHeader('Content-Type', 'application/json');
        request.requestUri = '/services/apexrest/ConsultaRelacionamentoPagamento';
        request.params.put('idVindi', null);
        request.params.put('idFatura', '');
        RestContext.request = request;
        RestContext.response = response;

        Test.startTest();
            WebhookConsultaRelacionamentoDePagamento.obterRelacionamentosDePagamento();
        Test.stopTest();

        System.AssertEquals(response.statusCode, 400);

    }
}