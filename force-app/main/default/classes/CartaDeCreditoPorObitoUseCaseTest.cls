@isTest
public class CartaDeCreditoPorObitoUseCaseTest {
    @TestSetup
    static void makeData(){
        Account conta = TestUtils.criarConta(true);
        Contact contato = TestUtils.criarContato(conta, true);

        Product2 produto = TestUtils.criarProdutoBasicoDuplo();
        produto.Valor_Maximo__c = 9999;
        produto.Valor_Minimo__c = 0;
        insert produto;

        Pricebook2 pricebook = TestUtils.criarPriceBookVazio();
        insert pricebook;
        
        SBQQ__Quote__c quote = TestUtils.criarCotacaoSemOpp(conta, OpportunityPickListsValues.CARTAO_CREDITO, true);
        
        PricebookEntry entradaTabelaPreco2 = TestUtils.criarPricebookEntry(Test.getStandardPricebookId(), produto, 200);
        insert entradaTabelaPreco2;

        SBQQ__QuoteLine__c linha = TestUtils.criarLinhaDeCotacao(quote, produto, entradaTabelaPreco2, 7);
        insert linha;

        Contrato_Pai__c contratoPai = TestUtils.criarContratoPai(conta, true);
        Contract contratoFilho = TestUtils.criarContratoFilho(true, conta, contratoPai, pricebook.Id);
        
        SBQQ__Subscription__c assinatura = TestUtils.criarAssinatura(true, conta, produto, contratoFilho, linha);

        Entitlement direito = TestUtils.criarDireito(true, conta);

        Administracao_de_Assuntos__c assunto = TestUtils.criarAssunto(false, direito);

        Case caso = TestUtils.criarCaso(true, conta, contato, assunto);
        
        Carta_de_Credito__c carta = CriarCartaDeCreditoSAPUseCaseFixtures.criarCartaDeCredito(CartaDeCreditoPickListsValues.COMUNICADO_OBITO, caso.Id, conta.Id, assinatura.Id);
        insert carta;
    }

    @isTest 
    public static void criarCartaDeCreditoSAPTest(){

        inserirParametrosDeRequisicao();
        mockarRequisicoes();

        String cartaId = [SELECT Id FROM Carta_de_Credito__c LIMIT 1].Id;
        List<String> idsList = new List<String>{cartaId};

        Test.startTest();
            new CartaDeCreditoPorObitoUseCase(idsList, null).criarCartaDeCreditoSAP();
        Test.stopTest();

        Carta_de_Credito__c cartaAtualizada = [SELECT Id, DocEntry_SAP__c FROM Carta_de_Credito__c LIMIT 1];

        System.assertNotEquals(null, cartaAtualizada.DocEntry_SAP__c);

    }

    @isTest 
    public static void cancelarCartaDeCreditoSAPTest(){

        inserirParametrosDeRequisicao();
        mockarRequisicoes();

        List<Carta_de_Credito__c> cartasList =  [SELECT Id, DocEntry_SAP__c FROM Carta_de_Credito__c LIMIT 1];
        cartasList[0].DocEntry_SAP__c = '336326';

        Test.startTest();
            new CartaDeCreditoPorObitoUseCase(null, cartasList).cancelarCartaDeCreditoSAP();
        Test.stopTest();

        Carta_de_Credito__c cartaAtualizada = [SELECT Id, CanceladoNoSAP__c FROM Carta_de_Credito__c LIMIT 1];

        System.assertEquals(true, cartaAtualizada.CanceladoNoSAP__c);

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
        mock.addRequestMock('callout:SAP/CreditNotes(336326)/Cancel', criarCartaDeCreditoSAPSucessoMock);

        Test.setMock(HttpCalloutMock.class, mock);
    }
}