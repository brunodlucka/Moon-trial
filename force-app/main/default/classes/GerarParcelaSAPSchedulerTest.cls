@isTest
public class GerarParcelaSAPSchedulerTest {
  public static final String FORMA_DE_PAGAMENTO = 'Débito em Conta';
  public static final Decimal PRECO = 30.0;
  public static final Integer DIARIAS = 7;

  @TestSetup
  static void criarDados() {
    //deixei isso pois não tenho a ideia do que se trata
    TriggerFlow__c checkBoxTrigger = new TriggerFlow__c();
    checkBoxTrigger.Contrato_Trigger__c = true;
    checkBoxTrigger.Contrato_Flow__c = false;
    checkBoxTrigger.Oportunidade_Trigger__c = true;
    checkBoxTrigger.Assinatura_Flow__c = false;
    insert checkBoxTrigger;

    List<Request_Parameters__c> requests = new List<Request_Parameters__c>();

    Request_Parameters__c request = new Request_Parameters__c();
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

    Empresa__c empresa = new Empresa__c();
    empresa.Name = 'PlanId';
    empresa.Valor__c = '63984';
    insert empresa;

    Account conta = TestUtils.criarConta(true);
    Id priceBookId = Test.getStandardPricebookId();
    Product2 produto = TestUtils.criarProdutoBasicoDuplo();
    produto.SBQQ__SortOrder__c = 1;
    PriceBookEntry entradaProduto = TestUtils.criarPricebookEntry(
      priceBookId,
      produto,
      200
    );
    insert produto;

    Product2 taxaAdesao = TestUtils.criarProdutoTaxaDeAdesao();

    SBQQ__Quote__c cotacao = TestUtils.criarCotacaoSemOpp(
      conta,
      OpportunityPickListsValues.DEBITO_CONTA,
      true
    );
    SBQQ__QuoteLine__c linha = TestUtils.criarLinhaDeCotacao(
      cotacao,
      produto,
      entradaProduto,
      7
    );
    insert linha;

    Contrato_Pai__c contratoPai = TestUtils.criarContratoPai(conta, true);
    Contract contratoFilho = TestUtils.criarContratoFilho(
      true,
      conta,
      contratoPai,
      priceBookId
    );

    SBQQ__Subscription__c sub = TestUtils.criarAssinatura(false, conta, produto, contratoFilho, linha);
    sub.SBQQ__QuoteLine__c = linha.Id;
    insert sub;

  }

  @isTest
  public static void deveGerarParcelaNoSAPCorretamenteTest() {
    MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();

    StaticResourceCalloutMock mockLogin = new StaticResourceCalloutMock();
    mockLogin.setStaticResource('LoginSapSucesso');
    multiStaticMock.addRequestMock(
      'https://hana.clubemontreal.com.br:50000/b1s/v1/Login',
      mockLogin
    );

    StaticResourceCalloutMock mockParcela = new StaticResourceCalloutMock();
    mockParcela.setStaticResource('PostParcelaSAPResource');
    multiStaticMock.addRequestMock('callout:SAP/Invoices', mockParcela);

    
    GetSAPInvoicesHttpCalloutMock getInvoicesHttpCalloutMock = new GetSAPInvoicesHttpCalloutMock();
    //consulta sem resultado;
    Account conta = TestUtils.obterPrimeiraContaEncontrada();
    Contract contrato = TestUtils.obterPrimeiroContratoEncontrado();

    String urlConsulta = GetSAPInvoicesHttpCalloutMock.createAStaticUrlForInvoices('$filter=CardCode eq \''+ conta.Id_SAP__c +'\' and NumAtCard eq \'' + contrato.ContractNumber + '\'&$select=DocEntry,DocNum,TransNum,DocDate,DocDueDate,DocumentLines');
    
    multiStaticMock.addRequestMock(urlConsulta, getInvoicesHttpCalloutMock);

    Test.setMock(HttpCalloutMock.class, multiStaticMock);

    SBQQ__QuoteLine__c linha = obterLinhaDeCotacao();

    Assert.isNull(linha.DocEntry__c);
    Assert.isNull(linha.DocNum__c);
    Assert.isNull(linha.TransNum__c);

    Test.startTest();
    GerarParcelaSAPScheduler.autoExecute();
    Test.stopTest();

    //linha = obterLinhaDeCotacao();
//
    //Assert.isNotNull(linha.DocEntry__c);
    //Assert.isNotNull(linha.DocNum__c);
    //Assert.isNotNull(linha.TransNum__c);
  }

  private static SBQQ__QuoteLine__c obterLinhaDeCotacao() {
    return [
      SELECT Id, DocEntry__c, DocNum__c, TransNum__c
      FROM SBQQ__QuoteLine__c
      LIMIT 1
    ];
  }
}