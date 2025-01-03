@IsTest
public class CriarCartaDeCreditoSAPUseCaseTest {

    @isTest
    public static void deveCriarCartaDeCreditoNoSAPComSucesso() {
        inserirParametrosDeRequisicao();
        mockarRequisicoes();

        Account conta = TestUtils.criarConta(true);
        Contact contato = TestUtils.criarContato(conta, true);
        Entitlement direito = TestUtils.criarDireito(true, conta);
        Administracao_de_Assuntos__c admAssunto = TestUtils.criarAssunto(true, direito);
        Case caso = TestUtils.criarCaso(true, conta, contato, admAssunto);

        Carta_de_Credito__c carta = new Carta_de_Credito__c();
        carta.Conta__c = conta.Id;
        carta.Caso__c = caso.Id;
        carta.Valor_inicial__c = 1000;
        carta.Data_de_emissao__c = Date.today();
        carta.Origem__c = CartaDeCreditoPickListsValues.REDUCAO_DIARIAS;
        insert carta;

        Test.startTest();
        new CriarCartaDeCreditoSAPUseCase.CriarCartaDeCreditoSAP(carta.Id).executar();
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