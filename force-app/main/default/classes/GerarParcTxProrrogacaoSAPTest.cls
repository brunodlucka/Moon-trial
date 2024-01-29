@isTest
public class GerarParcTxProrrogacaoSAPTest {
    
    private static ItemDeManutencaoRepository repository = new ItemDeManutencaoRepository();
    
    private static Item_de_manutencao__c popularItemDeManutencaoTaxaDeProrrogacao(
        Id idCaso, 
        Id idConta,
        Id idAssinatura,
        Decimal valorTotal,
        string  idProductItemVindi ) {
        Item_de_manutencao__c itemDeManutencao = new Item_de_manutencao__c();

        itemDeManutencao.Caso__c = idCaso;
        itemDeManutencao.Conta__c = idConta;
        itemDeManutencao.Assinatura__c = idAssinatura;
        itemDeManutencao.Valor__c = valorTotal;
        itemDeManutencao.RecordTypeId = ItemDeManutencaoTipoDeRegistro.TAXA_DE_PRORROGACAO;
        itemDeManutencao.IdProductItemVindi__c = idProductItemVindi;

        repository.cadastrar(itemDeManutencao);
        return itemDeManutencao;
    }


    @TestSetup
    static void makeData() {
        Product2 produto = TestUtils.criarProdutoCompletoDuplo();
        insert produto;

        Account conta = TestUtils.criarConta(true);
        Contact contato = TestUtils.criarContato(conta, true);
        Contrato_Pai__c contratoPai = TestUtils.criarContratoPai(conta, true);
        Contract contratoFilho = TestUtils.criarContratoFilho(true, conta, contratoPai, Test.getStandardPricebookId());
        Opportunity oportunidade = TestUtils.criarOportunidade(conta, contato, 'Cartão de Crédito', true);
        SBQQ__Quote__c cotacao = TestUtils.criarCotacao(oportunidade, 'Cartão de Crédito', true);

        PricebookEntry entradaTabelaPreco = TestUtils.criarPricebookEntry(Test.getStandardPricebookId(), produto, 200);
        insert entradaTabelaPreco;

        SBQQ__QuoteLine__c linhaCotacao = TestUtils.criarLinhaDeCotacao(cotacao, produto, entradaTabelaPreco, 7);
        insert linhaCotacao;

        SBQQ__Subscription__c assinatura = TestUtils.criarAssinatura(true, conta, produto, contratoFilho, linhaCotacao);
        assinatura.Quant_total_de_meses_prorrogados__c = 2;
        assinatura.SBQQ__SubscriptionStartDate__c = Date.today().addDays(-365);
        assinatura.SBQQ__SubscriptionEndDate__c = Date.today();


        update assinatura;
        
        Entitlement direito = TestUtils.criarDireito(true, conta);
        Administracao_de_Assuntos__c assunto = TestUtils.criarAssunto(true, direito);
        Case caso = TestUtils.criarCaso(true, conta, contato, assunto);
        
        popularItemDeManutencaoTaxaDeProrrogacao(caso.Id, conta.Id, assinatura.Id, 259.9, '12346547');
        
        Item_de_manutencao__c itemComRelacionamentoSAP = popularItemDeManutencaoTaxaDeProrrogacao(caso.Id, conta.Id, assinatura.Id, 259.9, '12346548');

        itemComRelacionamentoSAP.DocEntry__c = '853423';
        itemComRelacionamentoSAP.DocNum__c = '653423';
        itemComRelacionamentoSAP.TransNum__c = '44234';

        repository.atualizar(itemComRelacionamentoSAP);

        List<Request_Parameters__c> requests = new List<Request_Parameters__c>();
        Request_Parameters__c request = new Request_Parameters__c();

        request = new Request_Parameters__c();
        request.Name = 'LoginSAP';
        request.Endpoint__c = 'https://hana.clubemontreal.com.br:50000/b1s/v1/Login';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'POST';
        request.TimeOut__c = 20000;
        request.UserName_Login_SAP__c = 'SBOMONTREAL';
        request.Password_Login_SAP__c = 'Jarvis';
        request.Company_DB_Login_SAP__c = 'J@rv15@GM';
        requests.add(request);

        request = new Request_Parameters__c();
        request.Name = 'CriarParcelaSAP';
        request.Endpoint__c = '/Invoices';
        request.Method__c = 'POST';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'SAP';
        request.Content_Type__c = 'application/json';
        requests.add(request);

        insert requests;
    }

    @IsTest
    static void deveGerarParcelaTaxaProrrogacaoDeItemDeManutencaoSemDocEntry(){
        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();

            StaticResourceCalloutMock mockLogin = new StaticResourceCalloutMock();
            mockLogin.setStaticResource('LoginSapSucesso');
            multiStaticMock.addRequestMock('https://hana.clubemontreal.com.br:50000/b1s/v1/Login', mockLogin);

            StaticResourceCalloutMock mockParcela = new StaticResourceCalloutMock();
            mockParcela.setStaticResource('PostParcelaSAPResource');
            multiStaticMock.addRequestMock('callout:SAP/Invoices', mockParcela);

            Integer quantidadeEncontradas = repository.obterTaxasDeProrrogacaoSemParcelaSap().size();

            Test.setMock(HttpCalloutMock.class, multiStaticMock);

            Test.startTest();
                GerarParcelaTaxaProrrogacaoSAPScheduler schedule = new GerarParcelaTaxaProrrogacaoSAPScheduler();
                schedule.execute(null);
            Test.stopTest();

            Integer quantidadeEncontradasPosExecucao = repository.obterTaxasDeProrrogacaoSemParcelaSap().size();

            Assert.isTrue(quantidadeEncontradas > 0, 'Deveria ter mais de uma taxa de prorrogação sem relacionamento com SAP');
            Assert.isTrue(quantidadeEncontradasPosExecucao == 0, 'Não deveria existir mais taxas sem prorrogacao');


    }
//   public static final String FORMA_DE_PAGAMENTO = 'Débito em Conta';
//   public static final Decimal PRECO = 30.0;
//   public static final Integer DIARIAS = 7;

//   @TestSetup
//   static void criarDados() {
//     //deixei isso pois não tenho a ideia do que se trata
//     TriggerFlow__c checkBoxTrigger = new TriggerFlow__c();
//     checkBoxTrigger.Contrato_Trigger__c = true;
//     checkBoxTrigger.Contrato_Flow__c = false;
//     checkBoxTrigger.Oportunidade_Trigger__c = true;
//     checkBoxTrigger.Assinatura_Flow__c = false;
//     insert checkBoxTrigger;

//     List<Request_Parameters__c> requests = new List<Request_Parameters__c>();

//     Request_Parameters__c request = new Request_Parameters__c();
//     request.Name = 'LoginSAP';
//     request.Endpoint__c = 'https://hana.clubemontreal.com.br:50000/b1s/v1/Login';
//     request.Content_Type__c = 'Application/json';
//     request.Method__c = 'POST';
//     request.TimeOut__c = 20000;
//     request.UserName_Login_SAP__c = 'SBOMONTREAL';
//     request.Password_Login_SAP__c = 'Jarvis';
//     request.Company_DB_Login_SAP__c = 'J@rv15@GM';
//     requests.add(request);

//     request = new Request_Parameters__c();
//     request.Name = 'CriarParcelaSAP';
//     request.Endpoint__c = '/Invoices';
//     request.Method__c = 'POST';
//     request.TimeOut__c = 20000;
//     request.Named_Credential__c = 'SAP';
//     request.Content_Type__c = 'application/json';
//     requests.add(request);

//     insert requests;

//     Empresa__c empresa = new Empresa__c();
//     empresa.Name = 'PlanId';
//     empresa.Valor__c = '63984';
//     insert empresa;

//     Account conta = TestUtils.criarConta(true);
//     Id priceBookId = Test.getStandardPricebookId();
//     Product2 produto = TestUtils.criarProdutoBasicoDuplo();
//     PriceBookEntry entradaProduto = TestUtils.criarPricebookEntry(
//       priceBookId,
//       produto,
//       200
//     );
//     insert produto;

//     Product2 taxaAdesao = TestUtils.criarProdutoTaxaDeAdesao();

//     SBQQ__Quote__c cotacao = TestUtils.criarCotacaoSemOpp(
//       conta,
//       OpportunityPickListsValues.DEBITO_CONTA,
//       true
//     );
//     SBQQ__QuoteLine__c linha = TestUtils.criarLinhaDeCotacao(
//       cotacao,
//       produto,
//       entradaProduto,
//       7
//     );
//     insert linha;

//     Contrato_Pai__c contratoPai = TestUtils.criarContratoPai(conta, true);
//     Contract contratoFilho = TestUtils.criarContratoFilho(
//       true,
//       conta,
//       contratoPai,
//       priceBookId
//     );
//     TestUtils.criarAssinatura(true, conta, produto, contratoFilho, linha);
//   }

//   @isTest
//   public static void deveGerarParcelaNoSAPCorretamenteTest() {
//     MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();

//     StaticResourceCalloutMock mockLogin = new StaticResourceCalloutMock();
//     mockLogin.setStaticResource('LoginSapSucesso');
//     multiStaticMock.addRequestMock(
//       'https://hana.clubemontreal.com.br:50000/b1s/v1/Login',
//       mockLogin
//     );

//     StaticResourceCalloutMock mockParcela = new StaticResourceCalloutMock();
//     mockParcela.setStaticResource('PostParcelaSAPResource');
//     multiStaticMock.addRequestMock('callout:SAP/Invoices', mockParcela);

//     Test.setMock(HttpCalloutMock.class, multiStaticMock);

//     SBQQ__QuoteLine__c linha = obterLinhaDeCotacao();

//     Assert.isNull(linha.DocEntry__c);
//     Assert.isNull(linha.DocNum__c);
//     Assert.isNull(linha.TransNum__c);

//     Test.startTest();
//     GerarParcelaSAPScheduler.autoExecute();
//     Test.stopTest();

//     linha = obterLinhaDeCotacao();

//     Assert.isNotNull(linha.DocEntry__c);
//     Assert.isNotNull(linha.DocNum__c);
//     Assert.isNotNull(linha.TransNum__c);
//   }

//   private static SBQQ__QuoteLine__c obterLinhaDeCotacao() {
//     return [
//       SELECT Id, DocEntry__c, DocNum__c, TransNum__c
//       FROM SBQQ__QuoteLine__c
//       LIMIT 1
//     ];
//   }
}
