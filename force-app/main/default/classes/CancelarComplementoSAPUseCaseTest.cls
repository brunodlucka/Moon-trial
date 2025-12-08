@isTest
public class CancelarComplementoSAPUseCaseTest {
    
    @isTest
    public static void deveCriarCreditNotesNoSAPComSucessoTest() {
        inserirParametrosDeRequisicao();
        mockarRequisicoes();

        Account conta = TestUtils.criarConta(true);

        Contrato_Pai__c contratoPai = TestUtils.criarContratoPai(conta, true);

        Pricebook2 priceBook = TestUtils.criarPriceBookVazio();

        Contract contratoFilho = TestUtils.criarContratoFilho(true, conta, contratoPai, priceBook.Id);

        Product2 produtoAssinatura = TestUtils.criarProdutoBasicoDuplo();

        SBQQ__Subscription__c assinatura = TestUtils.criarAssinatura(true, conta, produtoAssinatura, contratoFilho);

        Resgate__c resgate = new Resgate__c();
        resgate.ValorComplemento__c = 2000;
        resgate.QuantidadeParcelasComplemento__c = 1;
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
        System.assertNotEquals(null, cartaAtualizada.DocEntry_SAP__c);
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

        mock.addRequestMock('callout:SAP/Login', loginSapSucessoMock);
        mock.addRequestMock('callout:SAP/CreditNotes', criarCartaDeCreditoSAPSucessoMock);

        Test.setMock(HttpCalloutMock.class, mock);
    }
}