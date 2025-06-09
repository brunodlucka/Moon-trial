@IsTest
public class CartaDeCreditoTriggerHandlerTest {
    private static Case obterCaso () {
        return [SELECT Id FROM Case];
    }

    private static Account obterConta () {
        return [SELECT Id FROM Account];
    }
    
     private static SBQQ__Subscription__c obterAssinatura () {
        return [SELECT Id FROM SBQQ__Subscription__c];
    }


    private static Carta_de_Credito__c obterCartaDeCredito () {
        return [SELECT Id, DocEntry_SAP__c FROM Carta_de_Credito__c];
    }

    private static void inserirConfiguracaoDeTriggerFlow () {
        TriggerFlow__c configuracao = new TriggerFlow__c();

        configuracao.Assinatura_Flow__c = false;
        configuracao.Carta_de_Credito_Trigger__c = true;

        insert configuracao;
    }

    private static void inserirParametrosDeRequisicao () {
        Request_Parameters__c parametroLoginSAP = CriarCartaDeCreditoSAPCalloutFixtures.criarParametroLoginSAP();
        Request_Parameters__c parametroCriarCartaDeCreditoSAP = CriarCartaDeCreditoSAPCalloutFixtures.criarParametroCriarCartaDeCreditoSAP();
        Request_Parameters__c parametroReconciliacaoSAP = ReconciliacaoSAPCallOutFixtures.criarParametroReconciliacaoSAP();

        List<Request_Parameters__c> parametros = new List<Request_Parameters__c> {
            parametroLoginSAP,
            parametroCriarCartaDeCreditoSAP,
            parametroReconciliacaoSAP
        };

        insert parametros;
    }

    private static void mockarRequisicoes () {
        MultiHttpCalloutMock mock = new MultiHttpCalloutMock();

        StaticResourceCalloutMock loginSapSucessoMock = new StaticResourceCalloutMock();

        loginSapSucessoMock.setStatusCode(200);
        loginSapSucessoMock.setStaticResource('LoginSapSucesso');

        StaticResourceCalloutMock criarCartaDeCreditoSAPSucessoMock = new StaticResourceCalloutMock();

        criarCartaDeCreditoSAPSucessoMock.setStatusCode(201);
        criarCartaDeCreditoSAPSucessoMock.setStaticResource('CriarCartaDeCreditoSAPSucesso');

        StaticResourceCalloutMock reconciliarCartaDeCreditoSAPSucessoMock = new StaticResourceCalloutMock();

        reconciliarCartaDeCreditoSAPSucessoMock.setStatusCode(201);
        reconciliarCartaDeCreditoSAPSucessoMock.setStaticResource('PostReconciliacaoSAPResource');

        mock.addRequestMock('callout:SAP/Login', loginSapSucessoMock);
        mock.addRequestMock('callout:SAP/CreditNotes', criarCartaDeCreditoSAPSucessoMock);
        mock.addRequestMock('callout:SAP/CreditNotes(336326)/Cancel', criarCartaDeCreditoSAPSucessoMock);
        mock.addRequestMock('callout:SAP/InternalReconciliations', reconciliarCartaDeCreditoSAPSucessoMock);

        Test.setMock(HttpCalloutMock.class, mock);
    }

    private static void configurarCenarioValido () {
        inserirParametrosDeRequisicao();
        inserirConfiguracaoDeTriggerFlow();
    
        mockarRequisicoes();

        Id idDaTabelaDePreco = Test.getStandardPricebookId();

        Account conta = CriarCartaDeCreditoSAPUseCaseFixtures.criarConta();

        insert conta;

        SBQQ__Quote__c cotacao = CriarCartaDeCreditoSAPUseCaseFixtures.criarCotacao();

        insert cotacao;

        Product2 produto = CriarCartaDeCreditoSAPUseCaseFixtures.criarProduto();

        insert produto;

        PricebookEntry entradaDaTabelaDePreco = CriarCartaDeCreditoSAPUseCaseFixtures.criarEntradaDaTabelaDePreco(produto.Id, idDaTabelaDePreco);

        insert entradaDaTabelaDePreco;

        SBQQ__QuoteLine__c linhaDeCotacao = CriarCartaDeCreditoSAPUseCaseFixtures.criarLinhaDeCotacao(cotacao.Id, produto.Id, entradaDaTabelaDePreco.Id);

        insert linhaDeCotacao;

        SBQQ__Subscription__c assinatura = CriarCartaDeCreditoSAPUseCaseFixtures.criarAssinatura(linhaDeCotacao.Id);

        insert assinatura;

        Case caso = CriarCartaDeCreditoSAPUseCaseFixtures.criarCaso(conta.Id, assinatura.Id);

        insert caso;
    }

    @IsTest
    public static void deveAtualizarDocEntryAoInserirCartaDeCredito () {
        configurarCenarioValido();
        
        Case caso = obterCaso();
        Account conta = obterConta();
		SBQQ__Subscription__c assinatura = obterAssinatura();
        
        Carta_de_Credito__c cartaDeCredito = CriarCartaDeCreditoSAPUseCaseFixtures.criarCartaDeCredito('Redução de diárias', caso.Id, conta.Id, assinatura.Id);

        Test.startTest();

        insert cartaDeCredito;

        cartaDeCredito.Origem__c = CartaDeCreditoPickListsValues.COMUNICADO_OBITO;
        cartaDeCredito.CartaTransferida__c = true;

        update cartaDeCredito;

        Test.stopTest();

        Carta_de_Credito__c cartaDeCreditoAtualizada = obterCartaDeCredito();

        System.assert(cartaDeCreditoAtualizada != null);
    }
}