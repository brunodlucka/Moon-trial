@isTest
public class CancelarComplementoSAPUseCaseTest {

    @TestSetup
    static void makeData() {
        
        List<Request_Parameters__c> requests = new List<Request_Parameters__c>();

        Request_Parameters__c request = new Request_Parameters__c();
        request.Name = 'ConsultaFaturaVindi';
        request.Endpoint__c = '/bills';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'GET';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'Vindi';
        requests.add(request);

        request = new Request_Parameters__c();
        request.name = 'ConsultarParcelinhasSAP';
        request.Endpoint__c = '/SQLQueries(\'sqlParcelas\')/List';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'GET';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'SAP';
        requests.add(request);

        request = new Request_Parameters__c();
        request.Name = 'CriarReconciliacaoSAP';
        request.Method__c = 'POST';
        request.Endpoint__c = '/InternalReconciliations';
        request.Named_Credential__c = 'SAP';
        request.Content_Type__c = 'application/json';
        request.TimeOut__c = 20000;
        requests.add(request);

        insert requests;
    }
    
    @isTest
    public static void deveCriarCreditNotesNoSAPComSucessoTest() {

        inserirParametrosDeRequisicao();
        mockarRequisicoes();

        Account conta = TestUtils.criarConta(false);
        conta.Id_Assinatura_Vindi__c = '159753';
        insert conta;

        Contrato_Pai__c contratoPai = TestUtils.criarContratoPai(conta, true);

        Pricebook2 priceBook = TestUtils.criarPriceBookVazio();

        Contract contratoFilho = TestUtils.criarContratoFilho(true, conta, contratoPai, priceBook.Id);

        Product2 produtoAssinatura = TestUtils.criarProdutoBasicoDuplo();

        SBQQ__Subscription__c assinatura = TestUtils.criarAssinatura(true, conta, produtoAssinatura, contratoFilho);

        Resgate__c resgate = new Resgate__c();
        resgate.Conta__c = conta.Id;
        resgate.ValorComplemento__c = 2000;
        resgate.QuantidadeParcelasComplemento__c = 1;
        resgate.DocEntryParcelaoComplemento__c = '852456';
        resgate.IdVindiComplemento__c = '1581595';
        insert resgate;

        Asset ativo = TestUtils.criarAtivo(false, conta, produtoAssinatura, assinatura);
        ativo.Resgate__c = resgate.Id;
        insert ativo;

        Carta_de_Credito__c carta = new Carta_de_Credito__c();
        carta.Conta__c = conta.Id;
        carta.Valor_inicial__c = 1000;
        carta.Data_de_emissao__c = Date.today();
        insert carta;

        Product2 produtoComplemento = TestUtils.criarProdutoComplemento();
        insert produtoComplemento;        

        Test.startTest();
        new CancelarComplementoSAPUseCase.CancelarComplementoSAP(resgate.Id, carta.Id).executar();
        Test.stopTest();

        Carta_de_Credito__c cartaAtualizada = [SELECT Id, DocEntry_SAP__c FROM Carta_de_Credito__c LIMIT 1];
        resgate = [SELECT ReconNum__c FROM Resgate__c WHERE Id =: resgate.Id];
        Assert.areNotEqual(null, cartaAtualizada.DocEntry_SAP__c);
        Assert.areNotEqual(null, resgate.ReconNum__c);
    }

    private static void inserirParametrosDeRequisicao() {
        Request_Parameters__c parametroLoginSAP = CriarCartaDeCreditoSAPCalloutFixtures.criarParametroLoginSAP();
        Request_Parameters__c parametroCriarCartaDeCreditoSAP = CriarCartaDeCreditoSAPCalloutFixtures.criarParametroCriarCartaDeCreditoSAP();

        insert parametroLoginSAP;
        insert parametroCriarCartaDeCreditoSAP;
    }

    private static void mockarRequisicoes() {
        MultiHttpCalloutMock mock = new MultiHttpCalloutMock();

        StaticResourceCalloutMock loginSapSucessoMock = new StaticResourceCalloutMock();

        loginSapSucessoMock.setStatusCode(200);
        loginSapSucessoMock.setStaticResource('LoginSapSucesso');

        StaticResourceCalloutMock criarCartaDeCreditoSAPSucessoMock = new StaticResourceCalloutMock();

        criarCartaDeCreditoSAPSucessoMock.setStatusCode(201);
        criarCartaDeCreditoSAPSucessoMock.setStaticResource('CriarCartaDeCreditoSAPSucesso');

        StaticResourceCalloutMock mockConsultarTodasAsFaturasPorAssinatura = new StaticResourceCalloutMock();
        mockConsultarTodasAsFaturasPorAssinatura.setStaticResource('GetConsultarTodasAsFaturasPorAssinaturaResource');

        StaticResourceCalloutMock mockParcelinhas = new StaticResourceCalloutMock();
        mockParcelinhas.setStaticResource('GetParcelinhasSAPResource');

        StaticResourceCalloutMock mockReconciliacaoSAP = new StaticResourceCalloutMock();
        mockReconciliacaoSAP.setStaticResource('PostReconciliacaoSAPResource');

        mock.addRequestMock('callout:SAP/Login', loginSapSucessoMock);
        mock.addRequestMock('callout:SAP/CreditNotes', criarCartaDeCreditoSAPSucessoMock);
        mock.addRequestMock('callout:Vindi/bills?sort_by=created_at&sort_order=desc&query=subscription_id=159753+AND+status!=canceled&per_page=50', mockConsultarTodasAsFaturasPorAssinatura);
        mock.addRequestMock('callout:SAP/SQLQueries(\'sqlParcelas\')/List?docEntry=852456', mockParcelinhas);
        mock.addRequestMock('callout:SAP/InternalReconciliations', mockReconciliacaoSAP);

        Test.setMock(HttpCalloutMock.class, mock);
    }
}